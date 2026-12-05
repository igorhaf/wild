# Contrato de rede Anima Wilds

Este documento implementa incrementos iniciais das seções 36, 37 e 41 de `PROJECT_SPEC.md`. AW v1 lobby, v2 cooperação e v3 arena autoritativa têm smoke local ponta a ponta. O servidor segue preso ao loopback; ainda não há cena visual de arena online, multiplayer remoto ou serviço de produção.

## Envelope `AW` versão 1

Todos os inteiros usam ordem de rede (big-endian). Cada mensagem é um frame completo, de 10 a 1034 bytes:

| Offset | Tamanho | Campo | Regra |
| --- | ---: | --- | --- |
| 0 | 2 | Magic | ASCII `AW` (`0x41 0x57`) |
| 2 | 1 | Version | `1` (controle), `2` (recorte cooperativo) ou `3` (arena autoritativa); outras versões são rejeitadas |
| 3 | 1 | Kind | V1: `1..7`; V2: `1..12`; cada versão valida seus próprios IDs |
| 4 | 4 | Sequence | uint32 diferente de zero, atribuído pela sessão |
| 8 | 2 | Payload length | uint16; exatamente igual aos bytes restantes e no máximo 1024 |
| 10 | 0..1024 | Payload | JSON UTF-8 validado pelo schema da mensagem após o framing |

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

V2 conserva o cabeçalho e o teto de payload, mas amplia os kinds do primeiro recorte cooperativo. As mensagens v1 de lobby permanecem v1; após criar/entrar numa sala, cliente e servidor alternam para os kinds de gameplay v2 mantendo a sequência direcional da conexão:

| Kind V2 | Direção | Payload JSON UTF-8 |
| ---: | --- | --- |
| 8 `Start` | host → servidor; servidor → participantes | Pedido `{}`. Cada resposta traz `{"rules_version":"coop-seed-grove-v1","player_slot":0,"snapshot":{...}}` com slot e estado inicial específicos ao participante. |
| 9 `Input` | jogador → servidor | `{"input_id":1,"action":"north"}`; ações aceitas: `north`, `south`, `east`, `west`, `wait`. Um comando pendente por jogador/tick; ID deve avançar em uma unidade. |
| 10 `Snapshot` | servidor → participantes | regra, seed hexadecimal, tick, status, posições/coletas, sementes restantes, IDs de input confirmados e SHA-256 de estado canônico. Gerado a cada 6 ticks (10 Hz). |
| 11 `Result` | servidor → participantes | versão de regras, seed, tick terminal, outcome (`success`, `timeout`, `aborted`) e hash final. Não concede XP ou moedas. |
| 12 `ResumeResult` | cliente → servidor | `{"room_id":"…","reconnect_token":"32-hex-chars"}`; só recupera uma vez o resultado terminal de aborto enquanto a sala existir em memória. Não retoma jogo ativo. |

Regras `coop-seed-grove-v1`: tabuleiro aberto 8×8, dois animais nas posições opostas, quatro sementes coletáveis criadas por xorshift64 explícito com seed que o servidor sorteia. Cada comando aceito é aplicado pela ordem fixa de slot 0/1 no próximo tick de simulação de 60 Hz. Vitória exige todas as sementes coletadas e pelo menos um comando de cada jogador; 90 s resulta em timeout; desconexão aborta. O log de comandos é suficiente para reconstruir o estado/hash em `cooperative.Replay`.

O cliente envia sequências 1, 2, 3… em ordem, sem saltos/repetições; o servidor conta sua direção de forma independente começando em 1. `Hello` precisa ser a primeira mensagem. O nonce é escolhido pelo cliente e não é segredo nem credencial. `client_id` é apenas rótulo. `session_id` usa bytes aleatórios criptográficos do servidor; ele é efêmero e não permite reautenticação ou retomada.

Go define `protocol.Frame` e `Parse` em `server/internal/protocol/frame.go`; o cliente Godot define `NetworkProtocol.encode/decode` em `scripts/network_protocol.gd`. O vetor de contrato comum para Kind 2, sequência 1 e payload `abc` é `41570102000000010003616263`. O smoke Godot e o teste Go precisam continuar verificando esse vetor literal.

### Contrato AW v3 para arena (framing e payloads)

O envelope v3 mantém o cabeçalho/binário e o limite de 1024 bytes. O cliente primeiro usa o lobby existente em v1; após criar/entrar numa sala, a sessão de arena passa a v3. V2 e kinds 8..12 continuam exclusivos da cooperação `coop-seed-grove-v1`. V3 reserva somente kinds 13..17:

| Kind | Direção | Payload JSON exato |
| ---: | --- | --- |
| 13 `ArenaStart` | host → servidor; resposta servidor → cada participante | pedido `{}`; resposta `{"rules_version":"arena-duel-authority-v1","player_slot":0,"snapshot":{...}}` |
| 14 `ArenaInput` | cliente → servidor | `{"input_id":1,"action":"light"}`; ações permitidas `north`, `south`, `east`, `west`, `light`, `heavy`, `special`, `guard`, `dash`, `wait` |
| 15 `ArenaSnapshot` | servidor → participantes | snapshot da biblioteca `simulation/arena`: regra, seed, tick, status, dois fighters, input IDs e hash |
| 16 `ArenaResult` | servidor → participantes | `{"rules_version":"arena-duel-authority-v1","seed":"0000000000000029","tick":60,"outcome":"slot_0_wins","winner_slot":0,"state_hash":"<64 hex>"}`; outcome também pode ser `draw`, `timeout` ou `aborted` |
| 17 `ArenaError` | servidor → cliente | `{"code":"input_rejected","message":"invalid input"}` |

Start response tem slot 0 ou 1; `snapshot` possui exatamente `rules_version`, seed hexadecimal de 16 dígitos, tick, status, `fighters[2]`, `input_ids[2]` e hash hexadecimal de 64 dígitos. Cada fighter contém slot, creature ID aprovado, posição fixa escalada por 1000, HP/energia/facing, input ID, guarda, contadores de dash/invulnerabilidade/cooldowns e resto da regeneração. Snapshot e resultado são produzidos pelo servidor; empate/aborto usa `winner_slot=-1`. Start e input de cliente rejeitam campos extras; IDs fora de ordem, duplicados, inputs desconhecidos e segundo input pendente por slot/tick são inválidos.

O vetor compartilhado para kind 14, sequência `0x01020304` e payload `{"input_id":1,"action":"light"}` é `4157030e01020304001f7b22696e7075745f6964223a312c22616374696f6e223a226c69676874227d`. Go `protocol.Frame` e GDScript `NetworkProtocol` verificam o vetor. O cliente GDScript fornece `start_arena`/`send_arena_input` e valida estritamente snapshots/resultados recebidos. O servidor de sala agora processa v3 em loopback e passos de 60 Hz; ainda falta uma cena Godot de arena, reconexão, servidor público e validação externa.

Frames inválidos (magic/cabeçalho/trailing bytes), versões e tipos não suportados, sequência zero e payload maior que 1024 são rejeitados antes de entregar payload ao chamador. O lobby fecha uma conexão diante de sequência ausente, repetida ou fora de ordem. Este controle por conexão não autentica participantes e não substitui tokens/proteção anti-replay entre sessões.

## Protótipo local de sala e recorte cooperativo

`server/cmd/lobby` expõe `GET /healthz` e `GET /ws`. Por padrão escolhe uma porta TCP livre e liga somente a `127.0.0.1`; `Listen` rejeita endereço wildcard e qualquer IP não-loopback. A integração Godot aceita somente `ws://127.0.0.1`, `ws://localhost` ou `ws://[::1]`.

Limites atuais: 32 conexões simultâneas, 64 salas voláteis, exatamente 2 sessões na partida cooperativa (limite geral de sala segue 8), frames WebSocket de até 1034 bytes, timeout de leitura ociosa de 30 segundos e timeout de escrita de 5 segundos. Depois do Hello, cada sessão tem token bucket de 180 mensagens de burst e reposição de 120 mensagens/segundo. Exceder o limite retorna `Error(rate_limited)` e encerra a sessão. A cota cobre inputs normais de até 60 Hz e é independente por conexão. Testes determinísticos cobrem burst, refill, isolamento de sessão e retorno/fechamento de excesso. IDs são incrementados por instância (`room-000001`); salas sem membros são removidas. O recorte de partida é uma prova de consistência local, sem menu, matchmaking, endereço remoto, persistência ou identidade durável.

Foi fixada a dependência Go `github.com/coder/websocket v1.8.15` para o servidor de controle. A documentação da biblioteca apresenta API contextual de leitura/escrita e suporte a mensagens binárias; a seleção aqui serve ao protótipo loopback, não é uma medição de latência/throughput nem uma escolha para o combate [documentação e releases da biblioteca](https://github.com/coder/websocket).

## Segurança e limites

- Offline continua sem dependência de serviço externo.
- O limite de 1 KiB cobre o framing e payloads do recorte. Outros snapshots/modos exigem orçamento/benchmark próprios.
- A simulação semente é autoritativa dentro deste protótipo; autoridade de arena/RPG, validação das economias e consistência do resto do jogo seguem ausentes.
- O protótipo local não tem criptografia/TLS, identidade de conta, autenticação de usuário, persistência de partida, retomada de partida ativa nem moderação. Tem rate limit técnico por sessão e token aleatório de uso único para recuperar apenas o resultado terminal de aborto enquanto a sala permanece na memória. Seeds e resultados de teste não concedem progressão.
- Nunca aceitar progresso ou resultado competitivo do cliente como autoridade. Cada regra competitiva deve ser validada no servidor Go antes de integração online.
- Não alterar o bind do protótipo para rede pública. Um servidor público de 1.0 exige TLS, autenticação apropriada ao produto, rate limiting, permissões e políticas de sessão básicas. Hardening empresarial, proteção avançada contra DDoS, auditoria independente e operação de segurança 24/7 estão fora do objetivo; conferir o escopo proporcional adicionado à seção 41 de `PROJECT_SPEC.md`.

## Ferramenta de desenvolvimento local

Go `1.27.4`, Linux x86-64, foi obtido da página oficial de downloads e instalado fora do repositório em `/home/meada/.local/share/anima-wilds/toolchains/go1.27.4`. O SHA-256 verificado do arquivo oficial `go1.27.4.linux-amd64.tar.gz` foi `7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840`. O jogo distribuído não deve exigir que o jogador instale Go.

## Cliente de desenvolvimento 2D

`scenes/network_coop_lab.tscn` mostra as coordenadas autoritativas num tabuleiro 8×8, posições dos dois animais, sementes restantes, tick confirmado e resultado final. WASD/setas enviam ações pelo `NetworkClient`. `network_coop_lab_smoke.gd` valida a tradução de snapshot/result em UI sem substituir o teste de dois clientes real. A rota pelo menu e o processo empacotado têm smoke próprio.

Desde a unidade 0100, a rota “Network Co-op Lab · Local” no menu chama `LocalLobbyServer`: ele escolhe o executável incluído conforme Linux/Windows amd64, extrai a cópia executável para `user://network_server`, inicia com bind loopback e aguarda `/healthz`. O servidor recebe um token aleatório efêmero para `POST /shutdown`; só o detentor do token pode pedir encerramento, com comparação em tempo constante. O cliente grava log e remove o arquivo de readiness em parada normal. `make package-local-servers` compila os alvos; o jogo não chama o toolchain Go. O executável Windows foi somente cross-compiled no host Linux.

## Harness de resiliência

`TestCooperativeFaultScheduleAndReconnectRejectsReplayedSequence` usa dois clientes WebSocket contra um relay de teste que adiciona 25–80 ms determinísticos a frames de input. Um tick sem comando representa perda de ação no nível do cliente. Seed e agenda fixas produzem hash de snapshot `7fd1a834afb203a74ca32e1445aa00017d4ca291017f93d7755cb9c697b97463`; teste repetido dez vezes. Depois de uma queda abrupta, a outra ponta recebe abort autoritativo vinculado ao hash. Uma nova conexão usa token de uso único para recuperar exatamente o mesmo resultado, e um token já consumido é rejeitado; uma nova sala também pode começar.

Este relay não simula perda IP, RTT variável em rede real ou NAT; WebSocket/TCP retransmite pacotes, então o input omitido não é uma alegação de perda de transporte. A recuperação não retoma partida ativa nem sessão original. Ver `.agent/evidence/network-reconnect-fault-harness-v1.md`.

## Núcleo autoritativo de arena (primeira fatia de servidor)

`server/internal/simulation/arena` implementa `arena-duel-authority-v1` como biblioteca de simulação Go sem transporte. O servidor escolhe o perfil a partir de quatro IDs compilados (`ember_fox`, `moss_badger`, `river_otter`, `amber_beetle`); a mensagem de input só aceita ID sequencial e ação, nunca atributos fornecidos pelo cliente. Sessões precisam ser distintas e cada sessão pode enfileirar um comando por tick.

O catálogo-base embarcado nesta regra é:

| Creature ID | HP | Energia máxima | Velocidade (px/s) | Alcance (px) | Dano leve | Dano especial |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `ember_fox` | 100 | 100 | 170 | 96 | 13 | 24 |
| `moss_badger` | 100 | 100 | 145 | 90 | 14 | 22 |
| `river_otter` | 100 | 100 | 205 | 108 | 11 | 19 |
| `amber_beetle` | 100 | 100 | 132 | 100 | 16 | 27 |

O tick é fixo em 60 Hz. Posições são inteiros fixos com escala 1000, dentro de uma arena lógica de 40..600 px × 136..332 px. Ações aceitas são `north`, `south`, `east`, `west`, `light`, `heavy`, `special`, `guard`, `dash` e `wait`. Movimento usa as velocidades, alcances e danos-base da tabela; ataque pesado aplica 1,5× o dano-base, especial custa 30 energia e usa dano especial do perfil, energia regenera a 5/s, guarda frontal reduz dano para 25%, e dash dura 14 ticks com 13 ticks de invulnerabilidade e cooldown de 48 ticks. Alcance e facing são verificados pelo servidor; ataques dos dois slots aplicam dano simultaneamente. Vida chega a nocaute; timeout ocorre após 90 segundos e desempata por vida restante.

Cada snapshot inclui tick, estado, fighters, sequências aceitas e SHA-256 canônico. O log determinístico guarda os comandos aceitos; `Replay` reaplica a mesma sequência e rejeita ticks/slots/inputs inválidos e continuação após resultado terminal. `go test ./...` testa autoridade de sessão, ordem/duplicação de input, limites, guarda, ataques, especial, dash, nocaute simultâneo, timeout e equivalência do replay.

Esta é somente a regra-base do servidor, ainda não integrada ao envelope AW, lobby, cliente Godot, UI, reconexão ou jogo executável online. Ainda não implementa hitstop, combos, classes, elementos, fusões, status, equipes, conteúdo/atributos competitivos derivados dinamicamente nem recompensa. Valores de perfil são codificados no servidor e devem ser comparados/gerados a partir do catálogo do projeto antes da integração de loadouts. Não aprova GATE-08 nem GATE-09.
