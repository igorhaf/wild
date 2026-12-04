# Evidência — sobrevivência por ondas

Data: 2026-12-04
Escopo: subunidade `arena.survival_waves`, parte de `arena.multifighter_modes`.

## Implementação

- O ciclo de modo segue 1v1 → 2v2 → 3v3 → 4v4 → FFA → sobrevivência → 1v1.
- A primeira onda contém o combatente principal e um aliado inimigo (dois inimigos); cada onda adiciona um até o limite de quatro inimigos.
- HP inimigo aumenta em 10 por onda até +120; dano de suporte cresce em 0,75 por onda até 20 e o dano do rival principal escala 8% por onda.
- O HP do jogador persiste entre ondas. A próxima equipe nasce no limite do tick seguinte após a eliminação de todos os inimigos, evitando alterar a lista durante sua iteração.
- Derrota apresenta a quantidade de ondas concluídas; revanche mantém o modo e volta à onda 1.

## Verificação reproduzível

- `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/team-arena-smoke.log --headless --path . --script res://tests/team_arena_smoke.gd`: PASS; verificou início, composição, carry-over de HP, escala de inimigos, progressão até quatro, derrota, revanche e troca de volta para 1v1.
- `combat_determinism_smoke`: PASS; duas execuções idênticas de 90 ticks no modo sobrevivência produziram logs/hash final iguais.
- `make test`: PASS; import Godot, todos os smokes, validação de assets e catálogos.
- Logs: `.agent/logs/team-arena-smoke.log`, `.agent/logs/combat-determinism-smoke.log` e logs da suíte em `.agent/logs/`.

## Inspeção visual

- Captura OpenGL via `xvfb-run -a godot --path . --script res://tools/capture_team_arena.gd` em 1280×720: `arena-survival-wave-1-1280x720.png`.
- SHA-256: `1d7a20dad396938634ff9e824740882cea8f71f595d7ce42a6902369e18eef0b`.
- Inspecionada a contagem da onda, vida do jogador, vida total inimiga, animais adversários e posicionamento do HUD.

## Limites

Não há chefe final, duração máxima, recompensas exclusivas, ajuste de dificuldade, pausa entre ondas ou balanceamento de progressão. Os sprites dos aliados inimigos podem repetir. `arena.multifighter_modes`, o gate de arena e o Goal integral permanecem em progresso; nenhum gate foi aprovado.
