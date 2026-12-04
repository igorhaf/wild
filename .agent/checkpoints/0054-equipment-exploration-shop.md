# Checkpoint 0054 — comerciante e seleção de equipamento na exploração

- Goal `01a23e5c-67fe-7a61-b23f-4db0c543bf17` permanece ativo.
- Unidade `equipment.exploration_shop_ui_v1` concluída; tarefa `equipment.pve_inventory_economy_v1` continua em progresso.
- Moss Badger oferece loja próxima, presente idempotente de 100 Grove Tokens, compra de seis charms e seleção/equipamento por criatura. A câmera centraliza durante a loja e o movimento pausa; ao sair, camera-follow retorna.
- Evidência: `.agent/evidence/equipment-exploration-shop-v1.md`, `.agent/evidence/exploration-shop-1280x720.png`, `.agent/logs/exploration-shop-smoke.log` e `.agent/logs/exploration-shop-capture.log`.
- Smokes de loja/inventário/exploração/fluxo de cena e validadores de conteúdo/assets passaram; mensagens de alcance/presente são visíveis no HUD; captura OpenGL foi inspecionada. A suíte integral `make test` fica pendente com a simulação longa ativa.
- Equipamento ainda não modifica combate PvE e só há uma fonte de tokens integrada. Nenhum gate do sistema completo foi aprovado.
- Última observação do benchmark antes da retomada: 23.760/100.000 em 55 lotes, seed 2080 (2026-12-04 21:01:06 UTC); manifesto resumível.
