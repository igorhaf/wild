# Checkpoint — contrato Godot da arena de equipe AW v4

**Unidade:** `network.team_arena_godot_contract_v1`  
**Data:** 2026-12-05  
**Estado:** contratos/client API concluídos; lobby v4 e E2E 2v2 continuam pendentes.

## Implementação

- `NetworkProtocol` reconhece AW v4 kinds 20–26 e valida slots 0–3, equipe correspondente ao slot, roster aprovado, quatro fighters/input IDs, limites numéricos, resultados e campos exatos.
- `NetworkClient` reconhece envelopes v4, registra slot/equipe/token após start, sincroniza sequência de input do snapshot, e expõe start/input/retomada com payloads tipados.
- NETWORK_SPEC distingue schemas cliente existentes de suporte ainda ausente no lobby/runtime.

## Evidência

`GODOT=/home/meada/.local/bin/godot make network-protocol-smoke` — PASS em Godot 4.6.1; log `.agent/logs/network-team-arena-godot-contract-v1.log`. O smoke cobre enquadramento v1–v4, schemas de equipe, consistência slot/equipe, precondições das APIs e compatibilidade anterior. `NetworkClient` é carregado pelo teste para validar sintaxe.

## Limites e próxima ação

O lobby Go não aceita v4 nem distribui quatro slots; `start_team_arena()` ainda não consegue completar uma partida real. Não há snapshot E2E, input de quatro clientes, reconexão/spectator/replay de equipe ou aprovação de GATE-09. Próximo: integração autoritativa no lobby e quatro clientes Godot.
