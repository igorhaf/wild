# Checkpoint 0082 — núcleo determinístico do RPG por turnos

- Goal único Anima Wilds continua ativo, sem promover gate global.
- `rpg.turn_engine_core_v1` completa: motor headless de turnos 1×1 a 4×4 com iniciativa, ações single-target de ataque/guarda/cura/passagem, validação de alvo/turno, nocaute, vitória e hash por estado.
- Smoke focal e `make test` integral passaram; validadores passaram; `git diff --check` passou.
- Evidência `.agent/evidence/rpg-turn-engine-core-v1.md`; log `.agent/logs/rpg-battle-smoke.log`.
- GATE-10 permanece parcial: posicionamento, trocas, proteção aliada, status, sinergias, ambiente, habilidades conjuntas, UI e persistência ainda faltam. Próxima unidade: adicionar ações táticas e formação sem quebrar replay determinístico.
