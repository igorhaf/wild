# Evidência — equipes locais mistas 3v3/4v4

Executado com Godot 4.6.1 em modo headless no projeto atual.

- `GODOT_BIN=/home/meada/.local/bin/godot tools/run-godot-check.sh .agent/evidence/local-mixed-player-bot-teams-3v3-4v4-smoke-v2.txt --headless --path . --script res://tests/team_arena_smoke.gd` — PASS. Cobre 1v1–4v4 existente, transição local, slots IA, P1/P2 independentes em 4v4 e saída.
- `GODOT_BIN=/home/meada/.local/bin/godot tools/run-godot-check.sh .agent/evidence/local-mixed-player-bot-teams-3v3-4v4-determinism-v3.txt --headless --path . --script res://tests/combat_determinism_smoke.gd` — PASS. Dois replays por tamanho 3v3 e 4v4 com logs por tick e hash final idênticos.
- `git diff --check` — PASS.

Uma tentativa inicial do smoke focado encontrou um rótulo de modo desatualizado; foi corrigido antes da execução final. Um primeiro ensaio do replay também foi corrigido para percorrer cada estado intermediário do seletor. Os logs finais acima correspondem aos arquivos finais.

Não executado: suíte integral `make test`, pois o processo preexistente PID 273373 continua ativo. Não verificados: controle físico de teclado, slots humanos arbitrários, P3/P4 ou arena online. Este resultado não aprova GATE-08/GATE-09.
