# Checkpoint — replay online de arena AW v3

**Unidade:** `network.online_arena_replay_v1`  
**Data:** 2026-12-05  
**Estado:** unidade concluída e verificada; GATE-09 continua `IN_PROGRESS`.

## Critérios desta unidade

- Reproduzir no servidor o log autoritativo da arena concluída, incluindo resultado de aborto, e só oferecer replay quando snapshot e resultado finais coincidirem.
- Transferir manifesto, snapshots e comandos em páginas dinâmicas com payload máximo de 1 KiB para membros da sala.
- O cliente Godot deve baixar streams ordenados, validar contratos, mostrar playback/seek/velocidades e exportar JSON.
- Preservar a captura integral da seção 36 como aberta: isso cobre apenas replay pós-partida AW v3 1v1 em memória.

## Implementação

- A simulação exporta seed, roster e comandos aceitos e compartilha o replay normal/aborto.
- Lobby registra estado tick 0, a cada 6 ticks (10 Hz) e no tick terminal; reexecuta ao concluir e marca o resultado como verificável apenas após igualdade exata.
- AW v1 kinds 15–18 transferem pedido, manifesto e páginas de frames/comandos; cada página é serializada sob o limite de payload de 1.024 bytes. Membros apenas; a sala/replay continuam voláteis.
- Cliente encadeia páginas sob demanda, confere sequência/contagens/hash terminal e oferece reprodução visual, pausa/seek, 0,5×/1×/2× e exportação JSON em `user://replays/`.
- Corrigido durante revisão: servidor enviava o mesmo resultado terminal duas vezes aos participantes. Validator Godot passou a exigir inteiros e concordância outcome/winner.

## Evidências reproduzíveis

- `make GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go GODOT=godot network-replay-smoke` — PASS: testes Go de arena/protocolo, replay wire E2E do lobby, schemas Godot, paginação/consumo no `NetworkClient` e playback/seek/export; saída `.agent/logs/network-replay-smoke.log`.
- `make GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go GODOT=godot network-arena-smoke` — Go arena/lobby, builds Linux/Windows, dois clientes Godot, cenas online e servidor Linux empacotado passaram. A primeira execução revelou uma colisão real de kind: AW v3 kind 17 era rejeitado pelo ramo de validação de página AW v1 kind 17. Validação agora discrimina por versão e o E2E repetido passou.
- `network_replay_download_smoke.gd` cobre a cadeia WebSocket real Godot→lobby com dois clientes, partida até resultado, download paginado, igualdade de streams/hashes e exportação JSON. O playback visual, seek e velocidade usam fixture determinística no smoke de cena.
- Não foi executado runtime Windows; o `.exe` foi apenas cross-compiled. Não foi contatado hosting remoto.

## Limites e próxima ação

Replay disponível somente a membros enquanto a sala existir; formato AW replay v1 com snapshots 10 Hz e comandos; sem histórico persistente, partilha de ficheiro pelo servidor, times online, matchmaking cross-server ou hosting remoto. Não aprova GATE-09. Próxima lacuna multiplayer: modos de equipe online e conectividade/hosting remoto, mantendo sessões simples e proporcionais a jogo. Preservar as entradas hashadas e runner do benchmark AI v4.
