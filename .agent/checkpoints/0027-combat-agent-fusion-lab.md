# Checkpoint 0027 — matriz de combate com fusões

Data: 2026-12-04

## Unidade

`arena.combat_fusion_matrix_v1`: simular fusões de classe e elemento de forma simétrica nos agentes azul e vermelho, verificar identidade de loadout no hash/telemetria e amostrar os catálogos no laboratório.

## Implementação e evidência

- Commit: `a9a4577` (`feat(arena): benchmark both sides with fusions`).
- 12 estilos × seis pares de criaturas × lado trocado × loadout base/fundido: 288/288 partidas completas, zero timeouts; limite de 7.200 ticks.
- Carga base: 12 classes e 12 elementos com n=24 cada; 48 pares classe-elemento com n=6.
- Carga fundida amostrada: 66/66 fusões de classe e 66/66 fusões elementais, n=4 ou n=6 por fusão; não enumerou o produto cartesiano.
- Espelho lateral: 113/144 invariantes e 31 divergentes. Detector: zero partidas não resolvidas; 28 intervalos de Wilson não ajustados fora de 50%, só como alerta exploratório.
- Duas execuções de `make benchmark-styles` produziram JSON byte-idêntico, SHA-256 `ab4cf9845741569372f4b2273d01b671ded618e5262a46470df531e079d94257`.
- `make test`: PASS (import Godot, onze smokes, validadores de ativos/proveniência/conteúdo); smoke testa replay determinístico da mesma fusão nos dois lados.

## Evidências

- `.agent/evidence/ai-style-matrix-v1.md`
- `.agent/evidence/ai-style-matrix-v1.json`
- `.agent/logs/ai-style-matrix.log`
- `.agent/logs/ai-only-smoke.log`

## Limites obrigatórios

`arena.combat_lab` segue `in_progress`. Não há progressão/níveis estratificados, equipes no laboratório, comportamento aliado para `support`, projétil dedicado para `long_range` ou 100.000 partidas. Os intervalos em loadouts fundidos usam n=4–6 e não foram corrigidos para múltiplas comparações; não calibrar nem aprovar gate de equilíbrio com estes dados.

Próxima ação: integrar progressão e cenários de equipe, tornar suporte aliado e projétil comportamentos reais, investigar anomalias e executar ao menos 100.000 combates completos.

O Goal Anima Wilds 1.0 permanece ativo. Sem publicação ou distribuição externa.
