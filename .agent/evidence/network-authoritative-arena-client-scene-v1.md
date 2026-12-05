# Evidência — arena online 2D v1

## Produto e caminho de rede

`scenes/network_arena.tscn` integra lobby AW v1 e arena AW v3. O menu tem a rota `Network Arena · Local`. `NetworkArenaScene` oferece endereço loopback, conectar, criar sala, entrar, iniciar pelo host, comandos de arena, interpolação visual e apresentação de estado/resultado. Rejeição AW v3 kind 17 e desconexão são expostas ao usuário. O servidor continua sendo autoridade; o cliente não determina vida, dano, slot ou resultado.

A camada `NetworkArenaVisual` usa as quatro definições aprovadas em `content/arena_roster.json` e suas tiras animais, desenha o ring Mosslight em Node2D e atualiza sprites, facing, HP e energia exclusivamente a partir de snapshots. A captura `.agent/evidence/network-arena-scene-1280x720.png` (SHA-256 `e47e012db3a412c1b7b7c4ed69346340f065939da6a25e4f1512d65ea92823f2`) foi revisada. Ela usa snapshot sintético para validar apenas composição; a simulação real é comprovada pelos smokes de rede abaixo.

## Verificações PASS

- `make network-arena-smoke GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go GODOT=/home/meada/.local/bin/godot`: testes focados Go, dois clientes Godot contra lobby loopback temporário, depois dois clientes-instância de cena testando host-only Start, animais, ACK/hash comum, desconexão/aborto; repetição final contra servidor Linux empacotado. Logs: `network-arena-client-smoke-v1.txt`, `network-arena-scene-smoke-v1.txt`, `network-arena-packaged-client-smoke.txt`.
- Os pacotes Linux e Windows foram recompilados por `make -j2 package-local-servers`; SHA-256 Linux `e3eb57dc277575a16e1ec1bdd443c73255744a730998ec53f5e1ff52cafa479c`, Windows `71bdf20af9d8c5eade756eeb91d3b4038973b897e6b711f396dc5dc4ea15dbfe`.
- `network_protocol_smoke`, `main_menu_smoke`, `exploration_smoke`, `git diff --check` passaram. O áudio e sua evidência estão documentados separadamente.

## Escopo e limitações

A cena aceita loopback por restrição do `NetworkClient`. Não comprova servidor Internet, host público/comunitário, matchmaking, reconexão em partida, bots, equipes, espectadores, replay ou cobertura de todas as modalidades. O motor de arena online ainda não usa o moveset completo do combate local. GATE-08/GATE-09 permanecem abertos. `make test` integral foi adiado porque PID preexistente 273373 (`rpg_battle_balance_smoke.gd`) continua ativo; não foi terminado.
