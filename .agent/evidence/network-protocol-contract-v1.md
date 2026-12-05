# Evidência — contrato de protocolo binário AW v1

Data: 2026-12-05

Unidade: `network.protocol_contract_v1` / checkpoint 0097

## Decisão e escopo

ADR-001 escolhe um envelope binário compacto para os contratos entre Godot/GDScript e o servidor Go exigidos pela seção 37. Conforme as seções 36, 37 e 41, WebSocket permanece uma hipótese para controle confiável e não foi aprovado para arena em tempo real. Esta unidade não implementa rede ou multiplayer online.

## Ferramenta oficial

- Fonte: [downloads oficiais Go](https://go.dev/dl/)
- Arquivo: `go1.27.4.linux-amd64.tar.gz`, Linux x86-64
- SHA-256 publicado: `7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840`
- Resultado local de `sha256sum -c`: `OK`
- Versão executada: `go version go1.27.4 linux/amd64`
- Instalação: `/home/meada/.local/share/anima-wilds/toolchains/go1.27.4`; fora do repositório e não necessária para usuários do jogo.

## Contrato

Frame big-endian de 10 bytes de cabeçalho: magic `AW`, versão 1, kind 1–7, sequência uint32 não nula, comprimento uint16 até 1024, payload opaco exato. Mensagens futuras terão schemas validados antes de transporte. Vetor compartilhado: `41570102000000010003616263`.

Implementações: `server/internal/protocol/frame.go` e `scripts/network_protocol.gd`. Testes: `server/internal/protocol/frame_test.go` e `tests/network_protocol_smoke.gd`.

## Verificações reproduzíveis

- `make network-protocol-smoke GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go` — PASS.
- `/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go test -count=1 ./...` em `server/` — PASS.
- `make test GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go` — PASS na segunda execução. A primeira execução reportou o aviso `audio_effects_smoke` ObjectDB/resource ao sair; a execução focal seguinte e a suíte completa repetida passaram. O teste focal de rede passou em ambas.
- A suíte completa inclui importação Godot, smokes de arena, combate, menu, RPG, exploração e minigames, validadores de assets/áudio/conteúdo e teste unitário do benchmark de combate.

## Limites atuais

Sem WebSocket, sala, matchmaking, autenticação, TLS, rate limiting, sessão, proteção anti-replay real, validação de schema de payload, persistência, simulação autoritativa ou reconexão. Kind IDs são reservados; não devem ser tratados como mensagens prontas. GATE-07 e a seção 34 permanecem em progresso.
