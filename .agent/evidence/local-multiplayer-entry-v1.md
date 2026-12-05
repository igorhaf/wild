# Entrada para Multiplayer local — v1

Data: 2026-12-05  
Tarefa: `phase1.local_multiplayer_entry_v1`

O menu “Multiplayer · Local Co-op” abre a expedição cooperativa já jogável e seleciona Local Duo antes de exibir o tutorial. P1 usa WASD/E e P2 usa setas/Enter; o botão de entrada inicia a simulação com ambos os participantes controláveis. Escape volta à exploração e ao menu.

`main_menu_smoke` confirmou a solicitação de rota, modo duo, tutorial de controles, início e retorno. `cooperative_expedition_smoke` cobre movimento/assistência real de P2, cooperação dos santuários, vitória/timeout, recorde e recompensas idempotentes. `make test` passou.

Captura do menu em 1280×720: `.agent/evidence/main-menu-local-multiplayer-1280x720.png`, SHA-256 `9b93d17c9beabd835412bf280f371bf27eb422d035e4c07c7c6f6e5a99916b87`.

Esta unidade entrega multiplayer local. Não há aqui salas privadas online, conexão por endereço, matchmaking, reconexão, espectador nem servidor público/comunitário; esses itens continuam pendentes na seção 36 e não são anunciados por este botão.
