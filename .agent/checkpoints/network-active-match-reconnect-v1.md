# Checkpoint — reconexão de partida ativa na arena

- **Unidade:** `network.active_arena_reconnect_v1`
- **Goal:** Anima Wilds 1.0; GATE-09 continua aberto.
- **Estado:** implementação e verificação focal concluídas.
- **Requisito:** `PROJECT_SPEC.md` §36, reconexão.

## Comportamento entregue

- ArenaStart atribui token de 128 bits a cada slot. O cliente retém o token recebido.
- Desconexão de lutador ativo pausa os ticks da partida por 30 segundos e notifica o peer conectado.
- Kind 18 autentica a retomada. Kind 19 restaura snapshot/slot e entrega token rotacionado; o peer ativo recebe o estado reconciliado.
- A sessão Go reatribui o mesmo slot sem alterar o hash/tick/input IDs. Inputs aceitos continuam associados ao seu slot e a sequência avança após a retomada.
- Replay do token anterior é recusado. Expiração aborta a partida e invalida a retomada.
- A cena habilita Reconnect, refaz Hello e solicita resume automaticamente. O cliente reconectado mantém o endpoint e a identidade do lutador local.

## Evidências e limites

Comandos e resultados estão em `.agent/evidence/network-active-match-reconnect-v1.txt`; logs do fluxo Godot em `.agent/evidence/network-arena-client-smoke-v1.txt`, `.agent/evidence/network-arena-scene-smoke-v1.txt` e `.agent/evidence/network-arena-packaged-client-smoke.txt`.

Somente duelo online 1v1 em estado volátil. Não cobre reconexão do recorte cooperativo v2, retomada após reinício do servidor, infraestrutura remota, NAT, matchmaking ou outras capacidades da seção 36. O servidor continua loopback-only; GATE-09 permanece aberto.

O benchmark AI v4 continua independente; hash e manifesto foram conferidos após a unidade. Não interromper nem modificar suas entradas hashadas.
