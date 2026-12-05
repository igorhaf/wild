# Evidência — contrato AW v3 da arena autoritativa (unidade 0126)

- Data: 2026-12-05.
- Tarefa: `network.authoritative_arena_protocol_v3_v1`.
- Escopo: framing e schema compartilhado; servidor de sala ainda não processa kinds v3.

## Implementação

- AW v3 reserva kinds 13 `ArenaStart`, 14 `ArenaInput`, 15 `ArenaSnapshot` e 16 `ArenaResult`; v1 mantém controle/lobby e v2 mantém coop `coop-seed-grove-v1`.
- Go `protocol.Frame` e Godot `NetworkProtocol` aceitam os intervalos por versão. O vetor compartilhado para input `light` é `4157030e01020304001f7b22696e7075745f6964223a312c22616374696f6e223a226c69676874227d`.
- Go valida estritamente start vazio e input, rejeitando campos extras, JSON adicional, sequências inválidas e ações fora do conjunto. Godot valida start/snapshot/result com chaves exatas, roster, tipos, limites, hashes e consistência de vencedor.
- `NetworkClient` agora consegue serializar `start_arena` e `send_arena_input`, acompanhar input pendente e ler eventos v3 tipados. Ainda não há cena que use esses métodos.

## Verificação

- `cd server && go test ./... -count=1 -v`: PASS; `.agent/evidence/network-arena-protocol-go-tests-v1.txt`.
- `cd server && go vet ./...`: PASS; `.agent/evidence/network-arena-protocol-vet-v1.txt`.
- `network_protocol_smoke`: PASS em Godot 4.6.1; cobre vetor v3 Go/Godot, kinds permitidos e inválidos, payloads estritos, compatibilidade v1/v2, framing malformado e tamanho.
- `network_lobby_smoke`: PASS com dois clientes contra lobby temporário, verificando regressão v2. A execução usou log em `/tmp` para preservar logs locais existentes.

## Limitações

- `server/internal/lobby` ainda recusa kinds v3; start, input, snapshots e resultados de arena não circulam pela rede.
- Ainda falta teste de contrato do parser de resposta via conexão de arena real, integração da regra no loop do servidor, UI Godot, reconexão e servidor remoto. GATE-09 não foi aprovado.
- `make test` integral não foi executado porque o processo Godot preexistente PID 273373 permanece ativo.
- Uma primeira tentativa isolada do smoke de lobby falhou porque não recebeu `ANIMA_WILDS_LOBBY_URL`; a repetição configurou um servidor loopback temporário e passou.
