# Checkpoint — envelope AW v4 de arena em equipe

**Unidade:** `network.team_arena_protocol_envelope_v1`  
**Data:** 2026-12-05  
**Estado:** envelope Go concluído; schemas payload/clientes e lobby v4 ainda não implementados.

## Critérios e mudança

- Reserva aditiva da versão 4, kinds 20–26, exclusiva para arena de equipe; AW v1/v2/v3 mantêm seus pares aceitos.
- `NETWORK_SPEC.md` identifica o papel planejado de cada kind e declara explicitamente que payloads, cliente e lobby de equipe ainda não existem.
- Go `Frame`/`Parse` aceitam v4 e rejeitam kinds fora de 20..26 ou kinds de outras versões.

## Evidência

`cd server && /home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go test -count=1 ./internal/protocol ./internal/simulation/arena` — PASS; `.agent/logs/network-team-arena-contract-go-test-v1.log`.

## Limites e próxima ação

O cliente Godot ainda recusa AW v4; lobby, room membership/ownership, quatro sessões, inputs, snapshots, resultado, reconexão, espectadores e replay wire ainda faltam. Este envelope não comprova comunicação de ponta a ponta nem aprova GATE-09. Próximo: contrato estrito GDScript e integração incremental do lobby.
