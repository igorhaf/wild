# Checkpoint — configurações acessíveis pelo menu principal

- Data: 2026-12-05
- Tarefa: `phase1.main_menu_sound_controls_settings_v1`
- Dependências: `phase1.main_menu_entry_v1`, `arena.controls_remapping`, `audio.mixer_controls_v1`.

## Critérios e resultado

- Ação Settings disponível no menu principal e visível no grid de destinos: PASS.
- Hub oferece acesso ao mixer de som existente e painel de controles: PASS.
- Painel enumera todos os 17 bindings de teclado/gamepad fornecidos por `ControlSettings`; remapeamento aceita teclado, botão e eixo, rejeita conflito através do contrato existente, mostra erro e permite Escape cancelar: PASS de integração; unit smoke cobriu rotas e cancelamento sem alterar configurações do usuário.
- Ação para resetar defaults e navegação Back disponíveis na interface: PASS de presença/rota visual.
- Smoke completo do menu e capturas OpenGL 1280×720 revisadas: PASS.

## Verificações reproduzíveis

- `GODOT_BIN=/home/meada/.local/bin/godot tools/run-godot-check.sh .agent/logs/main-menu-smoke.log --headless --path . --script res://tests/main_menu_smoke.gd` — PASS. O teste inclui rotas de mundo, arena casual/competitiva, Combat Lab, co-op local, servidor local/comunitário, RPG, minigames, coleção, créditos, feedback local, Settings, lista de ações e cancelamento de remapeamento.
- `make GODOT=/home/meada/.local/bin/godot capture-main-menu-settings` — PASS; capturas em `.agent/evidence/main-menu-settings-entry-1280x720.png`, `.agent/evidence/main-menu-settings-1280x720.png` e `.agent/evidence/main-menu-controls-1280x720.png` foram revistas. Lista longa usa rolagem; texto e botões cabem no painel.
- Logs: `.agent/logs/main-menu-smoke.log`, `.agent/logs/main-menu-settings-capture.log`. Avisos XIC/v-sync do Xvfb/Mesa não impediram execução.
- `git diff --check` — PASS.

## Limites

A unidade integra mixer e controles ao menu. Ela não completa as demais páginas exigidas pela seção 34 (acessibilidade global, ranking, missões, bestiário, mapa, equipes, habilidades/fusões/evoluções, replays e torneios), nem finaliza `phase1.main_menu_full_access` ou qualquer gate.
