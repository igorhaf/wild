# Contrato de rede Anima Wilds

Este documento implementa uma primeira unidade da seção 37 de `PROJECT_SPEC.md`. Ele define somente o envelope binário comum entre cliente e servidor. Ainda não há transporte, sala, simulação de servidor ou multiplayer online funcional.

## Envelope `AW` versão 1

Todos os inteiros usam ordem de rede (big-endian). Cada mensagem é um frame completo, de 10 a 1034 bytes:

| Offset | Tamanho | Campo | Regra |
| --- | ---: | --- | --- |
| 0 | 2 | Magic | ASCII `AW` (`0x41 0x57`) |
| 2 | 1 | Version | `1`; outras versões são rejeitadas |
| 3 | 1 | Kind | `1..7`; os schemas de cada mensagem serão definidos antes de uso de rede |
| 4 | 4 | Sequence | uint32 diferente de zero, atribuído pela sessão |
| 8 | 2 | Payload length | uint16; exatamente igual aos bytes restantes e no máximo 1024 |
| 10 | 0..1024 | Payload | bytes opacos; schema tipado da mensagem é uma unidade posterior |

Kind IDs e payloads JSON UTF-8 para o primeiro contrato de controle:

| Kind | Direção | Payload |
| ---: | --- | --- |
| 1 `Hello` | cliente → servidor | `{"client_id":"smoke-host","nonce":"client-chosen-16-to-64-chars"}` |
| 2 `HelloAck` | servidor → cliente | `{"client_id":"…","nonce":"…","session_id":"32-hex-chars","server_version":1}` |
| 3 `CreateRoom` | cliente → servidor | `{}` |
| 4 `JoinRoom` | cliente → servidor | `{"room_id":"room-000001"}` |
| 5 `RoomReady` | servidor → cliente | `{"room_id":"…","host":true,"member_count":1}` |
| 6 `Error` | servidor → cliente | `{"code":"…","message":"…"}` |
| 7 `Ping/Pong` | ambos | `{"nonce":"1-to-64-chars"}`; o servidor ecoa o nonce |

O cliente envia sequências 1, 2, 3… em ordem, sem saltos/repetições; o servidor conta sua direção de forma independente começando em 1. `Hello` precisa ser a primeira mensagem. O nonce é escolhido pelo cliente e não é segredo nem credencial. `client_id` é apenas rótulo. `session_id` usa bytes aleatórios criptográficos do servidor; ele é efêmero e não permite reautenticação ou retomada.

Go define `protocol.Frame` e `Parse` em `server/internal/protocol/frame.go`; o cliente Godot define `NetworkProtocol.encode/decode` em `scripts/network_protocol.gd`. O vetor de contrato comum para Kind 2, sequência 1 e payload `abc` é `41570102000000010003616263`. O smoke Godot e o teste Go precisam continuar verificando esse vetor literal.

Frames inválidos (magic/cabeçalho/trailing bytes), versões e tipos não suportados, sequência zero e payload maior que 1024 são rejeitados antes de entregar payload ao chamador. O lobby fecha uma conexão diante de sequência ausente, repetida ou fora de ordem. Este controle por conexão não autentica participantes e não substitui tokens/proteção anti-replay entre sessões.

## Protótipo local de sala

`server/cmd/lobby` expõe `GET /healthz` e `GET /ws`. Por padrão escolhe uma porta TCP livre e liga somente a `127.0.0.1`; `Listen` rejeita endereço wildcard e qualquer IP não-loopback. A integração Godot aceita somente `ws://127.0.0.1`, `ws://localhost` ou `ws://[::1]`.

Limites atuais: 32 conexões simultâneas, 64 salas voláteis, 8 sessões por sala, frames WebSocket de até 1034 bytes, timeout de leitura de 30 segundos e timeout de escrita de 5 segundos. IDs são incrementados por instância (`room-000001`); salas sem membros são removidas. Não existe listagem, convite, direct address remoto ou entrada em partida. As conexões não têm senha, autorização ou identidade persistente.

Foi fixada a dependência Go `github.com/coder/websocket v1.8.15` para o servidor de controle. A documentação da biblioteca apresenta API contextual de leitura/escrita e suporte a mensagens binárias; a seleção aqui serve ao protótipo loopback, não é uma medição de latência/throughput nem uma escolha para o combate [documentação e releases da biblioteca](https://github.com/coder/websocket).

## Segurança e limites

- Offline continua sem dependência de serviço externo.
- O limite de 1 KiB é somente para este primeiro controle de sala; snapshots ou dados de jogo exigem schemas e orçamento medido próprios.
- O protótipo local ainda não tem criptografia/TLS, autenticação, rate limit, persistência, validação autoritativa, reconexão nem moderação.
- Nunca aceitar progresso ou resultado do cliente como autoridade. A aplicação competitiva deve validar essas regras no servidor Go.
- Não alterar o bind do protótipo para rede pública. Um futuro servidor exige TLS, autenticação, rate limiting, permissões, auditoria, políticas de sessão e revisão independente de segurança.

## Ferramenta de desenvolvimento local

Go `1.27.4`, Linux x86-64, foi obtido da página oficial de downloads e instalado fora do repositório em `/home/meada/.local/share/anima-wilds/toolchains/go1.27.4`. O SHA-256 verificado do arquivo oficial `go1.27.4.linux-amd64.tar.gz` foi `7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840`. O jogo distribuído não deve exigir que o jogador instale Go.
