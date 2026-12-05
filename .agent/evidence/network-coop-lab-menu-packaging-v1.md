# Evidência — menu e servidor co-op empacotado (unidade 0100)

Data: 2026-12-05. Estado: integração de desenvolvimento local comprovada; não é build de distribuição final nem aprovação do GATE-07.

## Implementação

- O menu possui rota `Network Co-op Lab · Local`; a cena inicia o autoload `LocalLobbyServer`, mostra erros de runtime, permite conectar/criar/entrar e retorna ao menu.
- `make package-local-servers` gera Go sem CGO para Linux amd64 e Windows amd64. O jogo seleciona o alvo por plataforma/arquitetura, copia o recurso para `user://network_server`, define permissão de execução em Unix e inicia sem invocar `go` ou outra ferramenta de desenvolvimento.
- O processo recebe bind `127.0.0.1:0`, endereço de readiness e caminho de log. O cliente espera pelo JSON de endereço e exige `/healthz` HTTP 200 antes de liberar a URL.
- O token de encerramento aleatório de 256 bits só é entregue na linha de comando à instância local; `POST /shutdown` exige bearer token comparado em tempo constante. O servidor cancela tick loop, fecha o HTTP listener e remove readiness; o cliente tem fallback de término forçado em timeout.

## Artefatos

| Alvo | Tipo verificado | Tamanho | SHA-256 |
| --- | --- | ---: | --- |
| Linux amd64 | ELF x86-64, estaticamente ligado, Go, stripped | 7,2 MB | `a09ffcb230233342085138dd72e1b4e5bcf8b95efbb2e68eb8df32438b8b103e` |
| Windows amd64 | PE32+ x86-64, console | 7,1 MB | `ca956893cf3a8c09f542c0d54eb97112daf64f309c1893c22205eef3fab53b92` |

Os dois artefatos estão em `server/packaged/`. Linux foi iniciado pelo cliente e passou readiness/parada graceful. Windows foi compilado e identificado via `file` no host Linux; não foi executado em Windows.

## Verificação

- `make test GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go` — PASS 2026-12-05, incluindo import, builds de servidor, unitários Go, lifecycle smoke, dois clientes Godot, cena de jogo, navegação de menu e regressão de gameplay/conteúdo.
- `cd server && /home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go test -race -count=1 ./...` — PASS.
- `main_menu_smoke` abriu o laboratório pelo menu, esperou a prontidão real e verificou que voltar encerra o servidor e retorna ao menu.
- `local_lobby_server_smoke` verificou execução do binário empacotado, endereço loopback, health check e encerramento graceful autorizado.
- O smoke de dois clientes completou o objetivo com hash comum `5a0893b972994acde81adab36378cfdd46bc4e4111eb99e6d1171da4ed0d282d` nesta execução da suíte.

## Limites

Somente o binário do servidor local está incluído; o cliente Godot ainda não foi exportado/distribuído. Não há autenticação de jogadores, endereço remoto, NAT, convite, matchmaking, reconexão, servidor dedicado/comunitário, persistência SQLite, autoridade de arena/RPG nem execução Windows nativa. Isso satisfaz somente a etapa local de iniciar o servidor sem toolchain do usuário; não aprova GATE-07.
