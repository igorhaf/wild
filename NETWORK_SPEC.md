# Contrato de rede Anima Wilds

Este documento implementa incrementos iniciais das seções 36, 37 e 41 de `PROJECT_SPEC.md`. AW v1 lobby, v2 cooperação e v3 arena autoritativa têm smoke local ponta a ponta. A cena visual online aceita `ws://` somente para loopback e `wss://` para um endpoint remoto informado pelo jogador. O lobby permite salas públicas/privadas e descoberta dentro do servidor conectado; o servidor empacotado continua preso ao loopback, sem implantação nem sessão remota verificadas ou serviço de produção.

## Endereços de arena e TLS
Procedimento operacional de servidor comunitário e proxy TLS: `NETWORK_HOSTING.md`. O documento cobre apenas a configuração; nenhum host externo foi implantado ou verificado.


`NetworkClient.supports_server_url` aceita WebSocket sem TLS somente para `127.0.0.1`, `localhost` ou `[::1]`; conexões remotas precisam usar `wss://`. Credenciais embutidas no endereço são recusadas. A conexão remota usa a validação de certificado padrão do Godot. Há diretório comunitário local de endereços manuais e descoberta das salas no servidor conectado; não há descoberta global/diretório público de servidores. Um host externo pode terminar TLS num proxy e encaminhar ao processo de lobby loopback; essa implantação e a conexão remota continuam pendentes de smoke e verificação operacional próprios.

## Envelope `AW` versão 1

Todos os inteiros usam ordem de rede (big-endian). Cada mensagem é um frame completo, de 10 a 1034 bytes:

| Offset | Tamanho | Campo | Regra |
| --- | ---: | --- | --- |
| 0 | 2 | Magic | ASCII `AW` (`0x41 0x57`) |
| 2 | 1 | Version | `1` (controle), `2` (cooperação), `3` (duelo autoritativo) ou `4` (arena de equipe); outras versões são rejeitadas |
| 3 | 1 | Kind | V1: `1..18`; V2: `1..14`; V3: `13..19`; V4: `20..26`; cada versão valida seus próprios IDs |
| 4 | 4 | Sequence | uint32 diferente de zero, atribuído pela sessão |
| 8 | 2 | Payload length | uint16; exatamente igual aos bytes restantes e no máximo 1024 |
| 10 | 0..1024 | Payload | JSON UTF-8 validado pelo schema da mensagem após o framing |

Kind IDs e payloads JSON UTF-8 para o primeiro contrato de controle:

| Kind | Direção | Payload |
| ---: | --- | --- |
| 1 `Hello` | cliente → servidor | `{"client_id":"smoke-host","nonce":"client-chosen-16-to-64-chars"}` |
| 2 `HelloAck` | servidor → cliente | `{"client_id":"…","nonce":"…","session_id":"32-hex-chars","server_version":1}` |
| 3 `CreateRoom` | cliente → servidor | `{}` ou `{"visibility":"private"}`; `{"visibility":"public"}` publica a sala para descoberta no mesmo servidor |
| 4 `JoinRoom` | cliente → servidor | `{"room_id":"room-000001"}` |
| 5 `RoomReady` | servidor → cliente | `{"room_id":"…","host":true,"member_count":1}` |
| 6 `Error` | servidor → cliente | `{"code":"…","message":"…"}` |
| 7 `Ping/Pong` | ambos | `{"nonce":"1-to-64-chars"}`; o servidor ecoa o nonce |
| 8 `ListPublicRooms` | cliente → servidor | `{}` |
| 9 `PublicRoomList` | servidor → cliente | `{"rooms":[{"room_id":"room-000001","member_count":1}],"truncated":false}`; inclui somente salas públicas ociosas com vaga, no máximo 16 por resposta |
| 10 `JoinMatchmaking` | cliente → servidor | `{}`; entra na fila FIFO de duelo de arena 1v1 no servidor conectado |
| 11 `MatchmakingStatus` | servidor → cliente | `{"status":"queued"}`; cancelamento responde `{"status":"cancelled"}`; pareamento retorna `{"status":"matched","room_id":"room-000001","host":true,"member_count":2}` aos dois clientes com papéis respectivos |
| 12 `CancelMatchmaking` | cliente → servidor | `{}`; remove o cliente ainda enfileirado e confirma por kind 11 |
| 13 `JoinActiveSpectator` | cliente → servidor | `{"room_id":"room-000001"}`; solicita entrada somente de leitura em arena já iniciada |
| 14 `SpectatorJoined` | servidor → cliente | `{"room_id":"room-000001","role":"spectator","spectator_count":1}`; o servidor envia em seguida o snapshot atual pelo v3 kind 15 |
| 15 `ArenaReplayRequest` | cliente → servidor | `{"room_id":"room-000001","stream":"frames|commands","start":0}`; solicita página sequencial de replay concluído |
| 16 `ArenaReplayManifest` | servidor → cliente | Metadados AW v3 verificados: versão de replay/regras, seed, resultado/hash, tick final, frequência e contagem de snapshots/comandos |
| 17 `ArenaReplayFrames` | servidor → cliente | `{"room_id":"…","start":0,"total":N,"frames":[snapshot,…]}`; páginas se ajustam dinamicamente ao teto de payload de 1 KiB |
| 18 `ArenaReplayCommands` | servidor → cliente | `{"room_id":"…","start":0,"total":N,"commands":[command,…]}`; páginas se ajustam dinamicamente ao teto de payload de 1 KiB |

Kind 3 sem `visibility` mantém compatibilidade e cria sala privada. Kind 8/9 permite descoberta somente no servidor conectado. A listagem é ordenada por ID e não inclui sala privada, cheia ou com partida já iniciada. `truncated` indica que mais de 16 salas públicas estavam disponíveis no instante da consulta; não há paginação nesta versão. Matchmaking combina pela ordem FIFO no servidor conectado, cria sala privada de dois jogadores e autoriza o host mais antigo a iniciar a arena AW v3. Sair da fila cancela o pedido; desconexões removem entradas pendentes. Se a cabeça da fila não encontrar par humano em 15 s, o servidor cria uma sala privada 1v1 contra o bot AW `moss_badger`, inicia a partida e controla o slot 1 pela simulação autoritativa. O bot usa uma política heurística simples baseada em distância, cooldown e energia; não concede progresso. Um cliente com o ID de sala pode pedir para assistir uma arena ativa; cada sala aceita até seis espectadores, que recebem snapshot inicial/ao vivo, aviso de pausa e resultado sem slot/token/input. Depois do resultado, membros da sala podem baixar um replay AW v3 somente se a reexecução determinística do servidor reproduzir o snapshot e resultado finais. A captura inclui tick 0, tick terminal e snapshots a cada 6 ticks (10 Hz); comandos aceitos são preservados. Manifesto e páginas frames/comandos ficam abaixo de 1 KiB e são enviados sob demanda, um pedido por página. O cliente oferece reprodução visual, seek, velocidades 0,5×/1×/2× e exportação JSON local. Os dados são voláteis e deixam de existir quando a sala é removida; replay histórico, times online, rating, preferência regional, cross-server e hosting público seguem pendentes.

Kinds são interpretados sempre como o par (versão, kind), pois AW v1 e AW v3 reutilizam números de kind com payloads diferentes. O protocolo de replay é limitado ao duelo AW v3 1v1 atual: máximo de 902 snapshots e 10.800 comandos, com validação estrita do manifesto e das páginas. O cliente solicita cada página após consumir a anterior, respeitando o backlog do WebSocket e o rate limit normal da sessão. Downloads exigem associação à sala e uma partida terminal verificada. Os arquivos locais são exportados em `user://replays/`.

V2 conserva o cabeçalho e o teto de payload, mas amplia os kinds do primeiro recorte cooperativo. As mensagens v1 de lobby permanecem v1; após criar/entrar numa sala, cliente e servidor alternam para os kinds de gameplay v2 mantendo a sequência direcional da conexão:

| Kind V2 | Direção | Payload JSON UTF-8 |
| ---: | --- | --- |
| 8 `Start` | host → servidor; servidor → participantes | Pedido `{}`. Cada resposta traz `{"rules_version":"coop-seed-grove-v1","player_slot":0,"reconnect_token":"32-hex-chars","snapshot":{...}}` com slot, token e estado inicial específicos ao participante. |
| 9 `Input` | jogador → servidor | `{"input_id":1,"action":"north"}`; ações aceitas: `north`, `south`, `east`, `west`, `wait`. Um comando pendente por jogador/tick; ID deve avançar em uma unidade. |
| 10 `Snapshot` | servidor → participantes | regra, seed hexadecimal, tick, status, posições/coletas, sementes restantes, IDs de input confirmados e SHA-256 de estado canônico. Gerado a cada 6 ticks (10 Hz). |
| 11 `Result` | servidor → participantes | versão de regras, seed, tick terminal, outcome (`success`, `timeout`, `aborted`) e hash final. Não concede XP ou moedas. |
| 12 `ResumeResult` | cliente → servidor | `{"room_id":"…","reconnect_token":"32-hex-chars"}`; recupera uma vez o resultado terminal da partida enquanto a sala existir em memória. |
| 13 `ResumeActive` | cliente → servidor | `{"room_id":"room-000001","reconnect_token":"32-hex-chars"}`; retoma somente uma partida ativa pausada por desconexão dentro da janela de 30 s. |
| 14 `ResumeActiveResult` | servidor → cliente retomando | `{"rules_version":"coop-seed-grove-v1","player_slot":0,"reconnect_token":"rotated-32-hex-chars","snapshot":{...}}`; o peer conectado recebe o mesmo estado em kind 10. |

Regras `coop-seed-grove-v1`: tabuleiro aberto 8×8, dois animais nas posições opostas, quatro sementes coletáveis criadas por xorshift64 explícito com seed que o servidor sorteia. Cada comando aceito é aplicado pela ordem fixa de slot 0/1 no próximo tick de simulação de 60 Hz. Vitória exige todas as sementes coletadas e pelo menos um comando de cada jogador; 90 s resulta em timeout. Em desconexão durante partida ativa, o servidor pausa ticks por até 30 s; o token de uso único reatribui a sessão ao mesmo slot, preserva estado/sequência de inputs e é rotacionado. O peer recebe aviso e snapshot sincronizado; expiração aborta e publica snapshot/resultado terminais, mantendo o token anterior apenas para recuperação do resultado. O log de comandos é suficiente para reconstruir o estado/hash em `cooperative.Replay`.

O cliente envia sequências 1, 2, 3… em ordem, sem saltos/repetições; o servidor conta sua direção de forma independente começando em 1. `Hello` precisa ser a primeira mensagem. O nonce é escolhido pelo cliente e não é segredo nem credencial. `client_id` é apenas rótulo. `session_id` usa bytes aleatórios criptográficos do servidor; ele é efêmero e não permite reautenticação ou retomada. Resume ativo e terminal usam tokens aleatórios em memória, de uso único e comparados em tempo constante.

Go define `protocol.Frame` e `Parse` em `server/internal/protocol/frame.go`; o cliente Godot define `NetworkProtocol.encode/decode` em `scripts/network_protocol.gd`. O vetor de contrato comum para Kind 2, sequência 1 e payload `abc` é `41570102000000010003616263`. O smoke Godot e o teste Go precisam continuar verificando esse vetor literal.

### Contrato AW v3 para arena (framing e payloads)

O envelope v3 mantém o cabeçalho/binário e o limite de 1024 bytes. O cliente primeiro usa o lobby existente em v1; após criar/entrar numa sala, a sessão de arena passa a v3. V2 e kinds 8..14 continuam exclusivos da cooperação `coop-seed-grove-v1`. V3 reserva kinds 13..19:

| Kind | Direção | Payload JSON exato |
| ---: | --- | --- |
| 13 `ArenaStart` | host → servidor; resposta servidor → cada participante | pedido `{}`; resposta `{"rules_version":"arena-duel-authority-v1","player_slot":0,"reconnect_token":"32-hex-chars","snapshot":{...}}` |
| 14 `ArenaInput` | cliente → servidor | `{"input_id":1,"action":"light"}`; ações permitidas `north`, `south`, `east`, `west`, `light`, `heavy`, `special`, `guard`, `dash`, `wait` |
| 15 `ArenaSnapshot` | servidor → participantes | snapshot da biblioteca `simulation/arena`: regra, seed, tick, status, dois fighters, input IDs e hash |
| 16 `ArenaResult` | servidor → participantes | `{"rules_version":"arena-duel-authority-v1","seed":"0000000000000029","tick":60,"outcome":"slot_0_wins","winner_slot":0,"state_hash":"<64 hex>"}`; outcome também pode ser `draw`, `timeout` ou `aborted` |
| 17 `ArenaError` | servidor → cliente | `{"code":"input_rejected","message":"invalid input"}` |
| 18 `ArenaResume` | cliente → servidor | `{"room_id":"room-000001","reconnect_token":"32-hex-chars"}` |
| 19 `ArenaResumeResult` | servidor → cliente retomando; snapshot também ao peer ativo | `{"rules_version":"arena-duel-authority-v1","player_slot":0,"reconnect_token":"rotated-32-hex-chars","snapshot":{...}}` |

Start e resume result incluem slot 0 ou 1 e um token aleatório de 128 bits em hex; `snapshot` possui exatamente `rules_version`, seed hexadecimal de 16 dígitos, tick, status, `fighters[2]`, `input_ids[2]` e hash hexadecimal de 64 dígitos. Cada fighter contém slot, creature ID aprovado, posição fixa escalada por 1000, HP/energia/facing, input ID, guarda, contadores de dash/invulnerabilidade/cooldowns e resto da regeneração. Snapshot e resultado são produzidos pelo servidor; empate/aborto usa `winner_slot=-1`. Start, input e resume de cliente rejeitam campos extras; IDs fora de ordem, duplicados, inputs desconhecidos e segundo input pendente por slot/tick são inválidos.

O vetor compartilhado para kind 14, sequência `0x01020304` e payload `{"input_id":1,"action":"light"}` é `4157030e01020304001f7b22696e7075745f6964223a312c22616374696f6e223a226c69676874227d`. Go `protocol.Frame` e GDScript `NetworkProtocol` verificam o vetor. O cliente GDScript fornece start/input/resume e valida estritamente snapshots/resultados recebidos. Em desconexão durante arena ativa, o servidor pausa os ticks por até 30 segundos; o token de uso único reatribui o mesmo slot e é rotacionado na retomada. O peer ativo recebe estado atualizado. Expirada a janela, a partida é abortada. Este recorte foi testado com clientes Godot e lobby Linux empacotado; a implementação da arena permanece parcial e o servidor continua loopback-only.

Frames inválidos (magic/cabeçalho/trailing bytes), versões e tipos não suportados, sequência zero e payload maior que 1024 são rejeitados antes de entregar payload ao chamador. O lobby fecha uma conexão diante de sequência ausente, repetida ou fora de ordem. Este controle por conexão não autentica participantes e não substitui tokens/proteção anti-replay entre sessões.

### Envelope AW v4 para arena de equipe — framing aditivo

AW v4 usa kinds `20..26` no ruleset `arena-team-authority-v1`: `20` start (host → lobby), `21` atribuição inicial, `22` input, `23` snapshot, `24` resultado, `25` retomada e `26` erro/pausa. O cliente cria/entra na sala pelos kinds AW v1; o lobby admite quatro participantes de arena e o host inicia 2v2 quando os quatro slots estão ocupados. Slots são atribuídos pela ordem efetiva de entrada: 0–1 na equipe 0 e 2–3 na equipe 1. Cada sessão controla apenas seu slot; o servidor valida sequência e input, avança a simulação a 60 Hz e preserva AW v3 1v1 sem reinterpretar seus kinds. `NetworkProtocol` valida os sete schemas v4 e `NetworkClient` oferece start/input/retomada e eventos tipados. Kind 21 fornece slot, equipe e token de retomada; kind 25 recupera o mesmo slot, gira o token e retoma o snapshot após pausa por desconexão. O kind 23 transporta quatro projeções compactas (slot, equipe, criatura, x/y, HP, energia, facing e guarda), IDs de input no topo e hash do estado autoritativo completo; o teste Go confirma que cabe no limite de frame de 1 KiB. Kind 24 publica resultado/hash terminal. Espectadores entram pelo fluxo existente AW v1 (kind 13) e recebem snapshots/resultados v4 sem controlar slots. O servidor reexecuta e verifica o replay terminal a partir da seed, roster e comandos aceitos; este recorte ainda não oferece manifesto/download/playback de replay AW v4. Roster e atributos permanecem fixos nesta primeira integração; seleção persistente de criaturas/loadout, hospedagem remota e adequação final de latência continuam pendentes. O teste agregado cobre quatro clientes Godot reais e quatro cenas renderizadas mais espectador, mas não aprova GATE-09.

## Protótipo local de sala e recorte cooperativo

`server/cmd/lobby` expõe `GET /healthz` e `GET /ws`. Por padrão escolhe uma porta TCP livre e liga somente a `127.0.0.1`; `Listen` rejeita endereço wildcard e qualquer IP não-loopback. A integração Godot aceita somente `ws://127.0.0.1`, `ws://localhost` ou `ws://[::1]`.

Limites atuais: 32 conexões simultâneas, 64 salas voláteis, exatamente 2 sessões na partida cooperativa (limite geral de sala segue 8, com até 6 espectadores de arena), frames WebSocket de até 1034 bytes, timeout de leitura ociosa de 30 segundos e timeout de escrita de 5 segundos. Depois do Hello, cada sessão tem token bucket de 180 mensagens de burst e reposição de 120 mensagens/segundo. Exceder o limite retorna `Error(rate_limited)` e encerra a sessão. A cota cobre inputs normais de até 60 Hz e é independente por conexão. IDs são incrementados por instância (`room-000001`); salas sem membros são removidas. Descoberta, matchmaking FIFO, bot fill, espectadores e downloads de replay operam somente no servidor conectado; sessões, replays e salas são em memória e não sobrevivem ao desligamento. Matchmaking completo (rating/regiões/cross-server), IA balanceada, replay histórico, hospedagem pública, persistência de partidas e identidade durável continuam pendentes; o modo 2v2 AW v4 local usa roster fixo e ainda não transfere replay; o processo empacotado segue loopback-only.

Foi fixada a dependência Go `github.com/coder/websocket v1.8.15` para o servidor de controle. A documentação da biblioteca apresenta API contextual de leitura/escrita e suporte a mensagens binárias; a seleção aqui serve ao protótipo loopback, não é uma medição de latência/throughput nem uma escolha para o combate [documentação e releases da biblioteca](https://github.com/coder/websocket).

## Segurança e limites

- Offline continua sem dependência de serviço externo.
- O limite de 1 KiB cobre o framing e payloads do recorte. Outros snapshots/modos exigem orçamento/benchmark próprios.
- A simulação semente é autoritativa dentro deste protótipo; autoridade de arena/RPG, validação das economias e consistência do resto do jogo seguem ausentes.
- O protótipo local usa TLS somente quando o cliente aponta a um endpoint WSS remoto; o servidor empacotado permanece loopback-only. Não tem identidade de conta, autenticação de usuário, persistência de partida nem moderação. Tem rate limit técnico por sessão, tokens de uso único para retomar arena/co-op ativos por até 30 s e recuperar resultado terminal enquanto a sala permanece na memória. Matchmaking atual é FIFO local sem rating ou cross-server. Seeds e resultados de teste não concedem progressão.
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

Esta é a regra-base ainda parcial do servidor, agora integrada ao envelope AW v3, lobby e cliente/cena Godot para arena 1v1 local, incluindo reconexão ativa limitada. Ainda não implementa hitstop, combos, classes, elementos, fusões, status, conteúdo/atributos competitivos derivados dinamicamente nem recompensa no duelo AW v3; a integração AW v4 separada cobre 2v2 com roster fixo. Valores de perfil são codificados no servidor e devem ser comparados/gerados a partir do catálogo do projeto antes da integração de loadouts. Não aprova GATE-08 nem GATE-09.
