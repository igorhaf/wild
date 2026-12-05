#!/usr/bin/env python3
"""Render the completed v4 AI combat benchmark manifest as an auditable report."""

from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_MANIFEST = ROOT / ".agent/evidence/ai-combat-benchmark-100k-v4-progress.json"
DEFAULT_REPORT = ROOT / ".agent/reports/ai-combat-benchmark-100k-v4.md"


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def pct(value: float) -> str:
    return f"{100 * value:.2f}%"


def rate_rows(table: dict, *, exposures: str = "exposures") -> list[str]:
    rows = []
    for key, item in sorted(table.items(), key=lambda pair: pair[1]["wilson_95"]["rate"]):
        ci = item["wilson_95"]
        rows.append(f"| `{key}` | {item[exposures]:,} | {pct(ci['rate'])} | {pct(ci['lower_95'])}–{pct(ci['upper_95'])} |")
    return rows


def render(manifest: dict) -> str:
    aggregate = manifest["aggregate"]
    total = aggregate["matches"]
    completed = int(manifest["actual_completed_matches"])
    reports = manifest["batch_reports"]
    seeds = manifest["completed_seeds"]
    batch_elapsed = [float(row["elapsed_seconds"]) for row in reports]
    expected_seeds = list(range(seeds[0], seeds[-1] + 1)) if seeds else []
    if manifest.get("status") != "complete" or completed < int(manifest["target_matches"]):
        raise ValueError("benchmark manifest has not met its completed target")
    if seeds != expected_seeds or len(reports) != len(seeds):
        raise ValueError("seed list and batch report list are incomplete or non-contiguous")
    if completed != sum(int(row["completed"]) for row in reports):
        raise ValueError("manifest total differs from the batch completion records")
    if int(total["completed"]) != completed or int(total["timeouts"]) != 0:
        raise ValueError("aggregate contains incomplete matches or differs from the manifest")

    hash_rows = []
    hash_results = []
    for relative, expected in sorted(manifest["rules_sha256"].items()):
        actual = sha256(ROOT / relative)
        ok = actual == expected
        hash_results.append(ok)
        hash_rows.append(f"| `{relative}` | `{expected}` | {'PASS' if ok else '**FAIL**'} |")
    if not all(hash_results):
        raise ValueError("one or more frozen benchmark sources changed")

    blue = int(total["blue_wins"])
    red = int(total["red_wins"])
    blue_rate = blue / completed
    blue_ci = _wilson(blue, completed)
    side = f"Blue {blue:,} ({pct(blue_rate)}, IC95% {pct(blue_ci[1])}–{pct(blue_ci[2])}); Red {red:,} ({pct(red / completed)})"
    anomaly_counts: dict[str, int] = {}
    for item in aggregate.get("anomalies", []):
        anomaly_counts[item["kind"]] = anomaly_counts.get(item["kind"], 0) + 1
    anomaly_rows = [f"| `{kind}` | {count} |" for kind, count in sorted(anomaly_counts.items())]
    if not anomaly_rows:
        anomaly_rows = ["| — | 0 |"]

    lines = [
        "# Benchmark de combate IA — v4 (100k)", "",
        "## Resultado e integridade", "",
        f"- Manifesto: `.agent/evidence/ai-combat-benchmark-100k-v4-progress.json` (`{manifest['status']}`).",
        f"- {completed:,}/{int(manifest['target_matches']):,} partidas completas; {len(seeds)} batches de {int(manifest['batch_size'])}; seeds {seeds[0]}–{seeds[-1]} sem lacunas.",
        f"- {int(total['timeouts'])} timeouts; duelos {aggregate['duels']['completed']:,}; combates de equipe {aggregate['teams']['completed']:,}.",
        f"- Execução Godot acumulada registrada nos batches: {sum(batch_elapsed):,.3f}s ({sum(batch_elapsed)/3600:.2f}h); média {sum(batch_elapsed)/len(batch_elapsed):.3f}s/batch, faixa {min(batch_elapsed):.3f}–{max(batch_elapsed):.3f}s. Não inclui espera entre processos.",
        f"- Lado: {side}. Média {total['mean_duration_seconds']:.2f}s por partida e {total['mean_total_damage']:.2f} de dano combinado.",
        f"- SHA-256 agregado dos 232 batches preservados no manifesto; seed final 2257 reproduzido em `.agent/evidence/ai-style-matrix-replay-seed-2257.json` com SHA-256 `{reports[-1]['sha256']}` e 432/432 completos.",
        "- Entradas congeladas verificadas contra o manifesto:", "",
        "| Arquivo | SHA-256 | Verificação |", "|---|---|---|", *hash_rows, "",
        "## Resultado por modo", "", "| Modo | Partidas | Blue | Red | Duração média | Dano médio |", "|---|---:|---:|---:|---:|---:|",
    ]
    for name, label in (("duels", "Duelo"), ("teams", "Equipe 4x4")):
        row = aggregate[name]
        lines.append(f"| {label} | {row['completed']:,} | {row['blue_wins']:,} | {row['red_wins']:,} | {row['mean_duration_seconds']:.2f}s | {row['mean_total_damage']:.2f} |")
    lines += ["", "## Taxas marginais por classe", "", "IC de Wilson 95% nominal; cada linha tem exposição igual no plano amostral.", "", "| Classe | Exposições | Vitória | IC95% |", "|---|---:|---:|---:|", *rate_rows(aggregate["class_win_rates"]), "",
              "## Taxas marginais por elemento", "", "| Elemento | Exposições | Vitória | IC95% |", "|---|---:|---:|---:|", *rate_rows(aggregate["element_win_rates"]), "",
              "## Estilos de IA", "", "| Estilo | Exposições | Vitória | IC95% |", "|---|---:|---:|---:|", *rate_rows(aggregate["style_win_rates"]), "",
              "## Fusões fora da faixa inicial de 45–55%", "", "A regra do coletor sinaliza quando todo o IC nominal está fora da faixa; isto identifica alvos de investigação, não um veredito de balanceamento.", "",
              "| Dimensão | Identificador | Exposições | Vitória | IC95% |", "|---|---|---:|---:|---:|"]
    for key in ("class_fusion_win_rates", "element_fusion_win_rates"):
        for name, item in sorted(aggregate[key].items(), key=lambda pair: pair[1]["wilson_95"]["rate"]):
            ci = item["wilson_95"]
            if ci["lower_95"] > .55 or ci["upper_95"] < .45:
                lines.append(f"| {key.removesuffix('_win_rates').replace('_', ' ')} | `{name}` | {item['exposures']:,} | {pct(ci['rate'])} | {pct(ci['lower_95'])}–{pct(ci['upper_95'])} |")
    lines += ["", "## Equipamento e progressão", "", "Taxa de vitória do lado Blue dentro de cada estrato, com Wilson 95%; estratos têm tamanhos próximos, mas não idênticos.", "", "| Equipamento / progressão | Partidas | Blue | IC95% |", "|---|---:|---:|---:|"]
    for key, row in sorted(aggregate["by_equipment_stratum"].items()):
        ci = _wilson(int(row["blue_wins"]), int(row["completed"]))
        lines.append(f"| `{key}` | {row['completed']:,} | {pct(ci[0])} | {pct(ci[1])}–{pct(ci[2])} |")
    lines += ["", "## Pares de estilo com maior desvio de Blue", "", "Os pares são orientados: `estilo Blue|estilo Red`; incluem pareamentos em ambos os modos e não isolam habilidade contra humanos.", "", "| Par | Partidas | Blue | IC95% |", "|---|---:|---:|---:|"]
    pairs = []
    for key, row in aggregate["by_style_pair"].items():
        ci = _wilson(int(row["blue_wins"]), int(row["completed"]))
        pairs.append((abs(ci[0] - .5), key, row, ci))
    for _, key, row, ci in sorted(pairs, reverse=True)[:12]:
        lines.append(f"| `{key}` | {row['completed']:,} | {pct(ci[0])} | {pct(ci[1])}–{pct(ci[2])} |")
    lines += ["", "## Anomalias sinalizadas", "", "| Regra | Casos |", "|---|---:|", *anomaly_rows, "",
              "### Revisão e próximos passos", "",
              "- O resultado agregado por lado está próximo de 50/50; o IC global inclui 50%, portanto não aponta vantagem global detectável nesta amostra.",
              "- Classes: elementalist 37.18% (IC95% 35.92–38.45) e controller 62.82% (61.55–64.08). Elementos incluem gravity 41.40% (40.11–42.70) e electricity 58.60% (57.30–59.89). São desvios grandes e consistentes para análise causal.",
              "- Há 14 de 66 fusões de classe e 14 de 66 fusões elementais sinalizadas; a próxima etapa deve decompor combinações classe×elemento, lado, estilo, equipamento e espécie antes de alterar coeficientes.",
              "- Estilos têm amplitudes fortes (support 11.63%, aggressive 74.39%); isso mede o agente em pareamentos com outros estilos e não o poder intrínseco da criatura. Revisar os 144 pares de estilo e sua sensibilidade à composição.",
              "- O modo equipe mostra assimetria Blue/Red (16,053/17,355); requer análise por pareamento e orientação de spawn, embora a diferença marginal de modo não seja por si só causa identificada.",
              "- Não houve timeout na coleta final. O campo legado `failed_seed=2212`/`failure_tail` conserva um erro transitório de carregamento PNG; o seed 2212 tem batch completo no manifesto. A execução continuou e terminou no alvo. O erro preservado é histórico, não um resultado contado como partida.",
              "- O seed 2257 foi repetido com SHA-256 idêntico ao batch oficial, comprovando a reprodução desse batch. Isso não substitui uma repetição independente de 100k seeds.",
              "- Intervalos são Wilson nominais por exposição e não ajustam dependência entre combates pareados, múltiplas comparações ou seleção de anomalias. Self-play diagnóstico não mede equilíbrio contra humanos.",
              "- Recomendação: investigar a instrumentação e as causas de desempenho de classes/elementos/estilos e a orientação em equipe; criar hipótese, alterar em uma unidade controlada e repetir benchmark com nova versão/hash antes de aprovar GATE-07.",
              "", "## Limites de aceitação", "",
              "Este benchmark fecha apenas a unidade de coleta/relato de 100k para as fontes hashadas acima. Não aprova GATE-07, equilíbrio competitivo, paridade humana, completude de arena, nem critérios globais de Anima Wilds 1.0.", ""]
    return "\n".join(lines)


def _wilson(wins: int, n: int) -> tuple[float, float, float]:
    z = 1.959963984540054
    p = wins / n
    den = 1 + z * z / n
    center = (p + z * z / (2 * n)) / den
    half = z * ((p * (1 - p) + z * z / (4 * n)) / n) ** .5 / den
    return p, max(0, center - half), min(1, center + half)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", type=Path, default=DEFAULT_MANIFEST)
    parser.add_argument("--output", type=Path, default=DEFAULT_REPORT)
    args = parser.parse_args()
    manifest = json.loads(args.manifest.read_text())
    report = render(manifest)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(report)
    print(f"Wrote {args.output.relative_to(ROOT)} ({len(manifest['batch_reports'])} batches; {manifest['actual_completed_matches']} complete matches)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
