# Evidência — faixas Casual/Free com equipamento persistente

Implementação local da unidade 0130, Godot 4.6.1. Não aprova GATE-08, GATE-09, equilíbrio global ou matchmaking remoto.

- Ruleset + persistência + bands + efeitos sem normalização + hash reproduzível + aviso/saída Free + XP/histórico + movimento da IA rival pelo perfil real: `GODOT_BIN=/home/meada/.local/bin/godot tools/run-godot-check.sh .agent/evidence/arena-rulesets-equipment-smoke-v8.txt --headless --path . --script res://tests/arena_ruleset_smoke.gd` — PASS. Machine report: `.agent/evidence/arena-rulesets-equipment-v1.json`; regras hash `1e7209ea9dd255cb1a64827e019ddee9b10e975e28d3798a2fb03fb8d6daac34`.
- Replay determinístico e regressões de combate: `combat_determinism_smoke` PASS em `.agent/evidence/arena-rulesets-equipment-determinism-v3.txt`; `arena_smoke` PASS em `.agent/evidence/arena-rulesets-equipment-arena-regression-v2.txt`; `ai_only_smoke` PASS em `.agent/evidence/arena-rulesets-equipment-ai-only-regression-v1.txt`.
- Isolamento Competitivo e persistência de inventário: `competitive_borrowed_loadout_smoke` PASS em `.agent/evidence/arena-rulesets-equipment-competitive-regression-v3.txt`; `equipment_inventory_smoke` PASS em `.agent/evidence/arena-rulesets-equipment-inventory-regression-v2.txt`.
- Conteúdo/configuração: `python3 tools/validate_content.py` PASS em `.agent/evidence/arena-rulesets-equipment-content-validation-v1.txt`; JSON válido; `git diff --check` PASS.

Limites restantes: a matriz de balanceamento com diferentes itens e níveis ainda não foi produzida; o smoke usa `moon_shell` em Ember Fox e River Otter para verificar matching da banda épica, efeitos e persistência. A suíte integral `make test` não foi iniciada: o processo preexistente PID 273373 continua executando `rpg_battle_balance_smoke.gd` e foi preservado. Online/servidor não cobertos.
