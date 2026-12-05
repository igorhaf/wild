#!/usr/bin/env python3
"""Summarize paired, unnormalized Casual/Free AI arena balance samples."""

from __future__ import annotations

import argparse
import hashlib
import json
import math
from collections import defaultdict
from pathlib import Path
from statistics import mean, stdev


ROOT = Path(__file__).resolve().parents[1]


def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def interval(values: list[float]) -> tuple[float, float]:
    if len(values) < 2:
        return (float("nan"), float("nan"))
    margin = 1.96 * stdev(values) / math.sqrt(len(values))
    center = mean(values)
    return (max(0.0, center - margin), min(1.0, center + margin))


def wilson(successes: int, total: int) -> tuple[float, float]:
    if total == 0:
        return (float("nan"), float("nan"))
    z = 1.959963984540054
    p = successes / total
    z2 = z * z
    denominator = 1.0 + z2 / total
    center = (p + z2 / (2.0 * total)) / denominator
    radius = z * math.sqrt((p * (1.0 - p) + z2 / (4.0 * total)) / total) / denominator
    return (max(0.0, center - radius), min(1.0, center + radius))


def paired_scores(records: list[dict]) -> dict[tuple, list[float]]:
    samples: dict[tuple, list[float]] = defaultdict(list)
    for record in records:
        blue_item = str(record["blue_equipment"])
        red_item = str(record["red_equipment"])
        if (blue_item == "none") == (red_item == "none"):
            continue
        item = red_item if blue_item == "none" else blue_item
        if record["winner"] == "timeout":
            continue
        equipped_winner = record["winner"] == ("blue" if blue_item != "none" else "red")
        species = "|".join(sorted([str(record["blue_creature"]), str(record["red_creature"])]))
        styles = "|".join(sorted([str(record["blue_style"]), str(record["red_style"])]))
        key = (str(record["ruleset"]), item, int(record["blue_level"]), species, styles)
        samples[key].append(1.0 if equipped_winner else 0.0)
    pairs: dict[tuple, list[float]] = defaultdict(list)
    for key, outcomes in samples.items():
        if len(outcomes) == 2:
            pairs[(key[0], key[1], key[2])].append(mean(outcomes))
    return pairs


def mirror_summary(records: list[dict]) -> dict[str, tuple[int, int]]:
    groups: dict[tuple, list[dict]] = defaultdict(list)
    for record in records:
        species = "|".join(sorted([str(record["blue_creature"]), str(record["red_creature"])]))
        styles = "|".join(sorted([str(record["blue_style"]), str(record["red_style"])]))
        equipment = "|".join(sorted([str(record["blue_equipment"]), str(record["red_equipment"])]))
        key = (str(record["ruleset"]), species, int(record["blue_level"]), styles, equipment)
        groups[key].append(record)
    summary: dict[str, list[int]] = defaultdict(lambda: [0, 0])
    for key, outcomes in groups.items():
        if len(outcomes) != 2 or any(record["winner"] == "timeout" for record in outcomes):
            continue
        summary[key[3]][0] += 1
        summary[key[3]][1] += int(outcomes[0]["winner"] == outcomes[1]["winner"])
    return {key: (value[0], value[1]) for key, value in summary.items()}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("input", nargs="?", type=Path, default=ROOT / ".agent/evidence/arena-pve-balance-matrix-v1.json")
    parser.add_argument("--output", type=Path, default=ROOT / ".agent/evidence/arena-pve-balance-analysis-v1.md")
    args = parser.parse_args()
    report = json.loads(args.input.read_text())
    records = report["records"]
    pairs = paired_scores(records)
    mirrors = mirror_summary(records)
    lines = [
        "# Arena Casual/Free equipment and progression balance diagnostic",
        "",
        f"- Runner SHA-256 at collection: `{report.get('input_sha256', {}).get('res://tools/run_arena_pve_balance_matrix.gd', 'unavailable')}`",
        f"- Input SHA-256: `{digest(args.input)}`",
        f"- Reproducibility SHA-256: `{report['reproducibility_sha256']}`",
        f"- Matches: {report['match_count']} ({report['completed_count']} completed, {report['timeout_count']} timeouts)",
        f"- Runtime: {report.get('runtime_seconds', 'unavailable')} seconds (single Godot process; pre-existing background RPG process also active)",
        f"- Raw side outcomes: blue {report['blue_wins']}, red {report['red_wins']}",
        "- Design: paired AI exhibitions across mirrored sides; both rulesets use unnormalized growth and equipment.",
        "- Intervals below are approximate 95% normal intervals over paired orientation scores; repeated species/style conditions mean these are diagnostic, not a population estimate.",
        "- AI-style results are not evidence of human-versus-human balance and do not close the arena gate.",
        "",
        "## Equipped creature versus no-equipment rival",
        "",
        "| Ruleset | Level | Charm | Complete orientation pairs | Equipped-side win score | Approx. 95% interval |",
        "|---|---:|---|---:|---:|---:|",
    ]
    for (ruleset, item, level), scores in sorted(pairs.items()):
        lo, hi = interval(scores)
        lines.append(f"| {ruleset} | {level} | {item} | {len(scores)} | {mean(scores):.3f} | {lo:.3f}–{hi:.3f} |")
    lines += ["", "## Mirrored-orientation audit", ""]
    lines += [
        "A side-preserving winner in a mirrored pair means the winning side stayed blue or red after swapping the creatures, styles and loadouts; it is a useful asymmetry signal, not proof of its cause.",
        "",
        "| Style pair | Complete mirrored pairs | Same side won both | Rate |",
        "|---|---:|---:|---:|",
    ]
    for style_pair, (total, same_side) in sorted(mirrors.items()):
        lines.append(f"| {style_pair} | {total} | {same_side} | {same_side / max(1, total):.1%} |")
    lines += ["", "## Interpretation", ""]
    red_lower, red_upper = wilson(int(report["red_wins"]), int(report["completed_count"]))
    red_share = int(report["red_wins"]) / max(1, int(report["completed_count"]))
    side_summary = "the interval is below 50%, indicating a blue-side advantage in this sample" if red_upper < 0.5 else "the interval is above 50%, indicating a red-side advantage in this sample" if red_lower > 0.5 else "the interval includes 50%, so this sample does not show a clear aggregate side advantage"
    lines.append(f"Raw red-side share is {red_share:.1%} (95% Wilson interval {red_lower:.1%}–{red_upper:.1%}); {side_summary}. The mirrored-orientation table remains a separate asymmetry signal and neither measure establishes human/global balance.")
    lines.append("")
    outliers = []
    for (ruleset, item, level), scores in sorted(pairs.items()):
        lo, hi = interval(scores)
        if hi < 0.45 or lo > 0.55:
            outliers.append(f"`{ruleset}/{level}/{item}` ({mean(scores):.3f}, {lo:.3f}–{hi:.3f})")
    if outliers:
        lines.append("Paired AI diagnostic flags these samples outside the 45–55% screening band: " + ", ".join(outliers) + ". Treat them as candidates for gameplay review, not as automatic tuning instructions.")
    else:
        lines.append("No equipped-versus-empty paired AI sample fell wholly outside the 45–55% screening band. This is limited diagnostic evidence only; it does not establish global or human balance.")
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text("\n".join(lines) + "\n")
    print(f"arena_pve_balance_analysis: wrote {args.output} paired_groups={len(pairs)} input_sha256={digest(args.input)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
