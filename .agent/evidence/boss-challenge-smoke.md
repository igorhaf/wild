# Evidência — primeiro desafio contra chefe

Data: 2026-12-04
Escopo: `arena.crowned_rootback_boss_slice`, subunidade de `arena.multifighter_modes`.

## Implementação

- O ciclo inclui desafio contra chefe depois da sobrevivência; o modo seguinte volta para 1v1.
- Crowned Rootback é uma criatura quadrúpede original, com sprite RGBA 1536×1024, casco de casca/pedra, raízes, musgo e anatomia própria. A fonte e o prompt de geração estão em `assets/bosses/provenance.json`.
- Três fases ativam a 68% e 35% de vida. `ROOT SWEEP` ameaça uma faixa horizontal; `MOSS QUAKE` ameaça a área próxima. Um aviso visual e sonoro precede o impacto.
- Desviar ou interromper a preparação abre recuperação vulnerável por 1,15 s; o chefe recebe dano aumentado nessa janela e reduzido fora dela.
- Vitória concede os XP normais de partida mais 250 XP de chefe. Revanche restaura a fase 1 e a luta padrão restaura o texugo.
- Sons de aviso e impacto são sintetizados deterministicamente em `tools/generate_audio.py` e registrados em `assets/audio/manifest.json`.

## Verificação reproduzível

- `team_arena_smoke`: PASS; montagem/transição, espécie e HUD, Root Sweep, telegraph, interrupção, janela vulnerável, fases 1–3, bônus de XP, revanche e retorno ao duelo.
- `combat_determinism_smoke`: PASS; duas execuções idênticas de 90 ticks resultaram em logs/hash final iguais no modo chefe.
- `make test`: PASS; import Godot, todos os smokes, validador de ativos/proveniência (inclui sprite e quatro WAVs) e validador de conteúdo.
- Logs: `.agent/logs/team-arena-smoke.log`, `.agent/logs/combat-determinism-smoke.log` e saída de `make test` nos logs da suíte em `.agent/logs/`.

## Inspeção visual

- Captura OpenGL via `xvfb-run -a godot --path . --script res://tools/capture_team_arena.gd`, 1280×720: `arena-boss-crowned-rootback-phase-1-1280x720.png`.
- SHA-256 da captura: `debc911454abc362eba497bcacb2466738db91747028b31a2ba100dfc4a25c97`.
- Sprite: SHA-256 `a4bc7af0c3bf9845c94eab3c5df5589792fb83ef0ca2402ba0b22518610a990a`.
- Áudios: warning `ede6da4785cf7e3954eabfbb131f5bea26cae5417b09d135dd823c7b79818ddc`; impact `91aa1eb2a62bb093f2a795db965e2d6dee7a0a2614177c55f122b7a07d1ddba1`.
- Revisados identidade animal, escala maior que o elenco comum, legibilidade do Root Sweep, nome do ataque e HUD de vida/fase.

## Limites

A especificação exige ao menos 16 chefes; este é somente o primeiro. Não há chefes de exploração, cooperação humana/IA, seleção de dificuldade, estratégias específicas de elenco, balanceamento competitivo ou integração de recompensa com missões/coleção. `arena.multifighter_modes`, o gate e o Goal completo permanecem abertos.
