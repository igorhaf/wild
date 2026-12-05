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

Kind IDs reservados para o primeiro conjunto de mensagens: `1 Hello`, `2 HelloAck`, `3 CreateRoom`, `4 JoinRoom`, `5 RoomReady`, `6 Error`, `7 Ping/Pong`. A semântica e os campos ainda não estão implementados; não enviar essas mensagens por uma conexão real até que seus schemas sejam versionados e validados.

Go define `protocol.Frame` e `Parse` em `server/internal/protocol/frame.go`; o cliente Godot define `NetworkProtocol.encode/decode` em `scripts/network_protocol.gd`. O vetor de contrato comum para Kind 2, sequência 1 e payload `abc` é `41570102000000010003616263`. O smoke Godot e o teste Go precisam continuar verificando esse vetor literal.

Frames inválidos (magic/cabeçalho/trailing bytes), versões e tipos não suportados, sequência zero e payload maior que 1024 são rejeitados antes de entregar payload ao chamador. A sequência não oferece, sozinha, proteção anti-replay de sessão: isso exige controle de sessão e janela/replay store no servidor.

## Segurança e limites

- Offline continua sem dependência de serviço externo.
- O limite de 1 KiB é somente para esta primeira unidade de controle; snapshots ou dados de jogo exigem schemas e orçamento medido próprios.
- Não há criptografia, autenticação, rate limit, persistência, validação autoritativa, reconexão nem moderação implementados.
- Nunca aceitar progresso ou resultado do cliente como autoridade. A aplicação competitiva deve validar essas regras no servidor Go.
- Não transmitir este envelope pela rede pública sem TLS, autenticação, controle de sequência por sessão, limites por conexão e validação de schemas.

## Ferramenta de desenvolvimento local

Go `1.27.4`, Linux x86-64, foi obtido da página oficial de downloads e instalado fora do repositório em `/home/meada/.local/share/anima-wilds/toolchains/go1.27.4`. O SHA-256 verificado do arquivo oficial `go1.27.4.linux-amd64.tar.gz` foi `7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840`. O jogo distribuído não deve exigir que o jogador instale Go.
