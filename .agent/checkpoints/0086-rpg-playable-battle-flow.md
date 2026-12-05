# Checkpoint 0086 — fluxo local jogável do RPG

- Goal único Anima Wilds 1.0 permanece ativo.
- Unidade `rpg.playable_battle_flow_v1` concluída: entrada no menu, setup de times adversários e ambientes, 1×1–4×4, UI de formação/turno/estados/alvos, IA determinística para Red, resultado e retorno. Vitória/derrota grava partidas, vitórias e XP por criatura azul no `ProfileStore`, uma vez por resultado.
- Evidência `.agent/evidence/rpg-playable-battle-flow-v1.md`. `main_menu_smoke`, `rpg_battle_ui_smoke`, `make test` (exit 0), validadores e capturas OpenGL 1280×720 passaram; imagens foram inspecionadas.
- GATE-10 continua em progresso. O conteúdo é uma primeira fatia local; persistência de replay/histórico detalhado, balanceamento, maior roster, IA validada e multiplayer ainda faltam.
- Próxima unidade: `rpg.battle_ledger_v1` — salvar e reabrir resultado completo, times, ambiente, versão das regras, eventos e hash final com validação e reprodutibilidade.
