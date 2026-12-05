# Registro de decisões

## D-001 — Especificação canônica

- Data: 2026-12-03.
- Decisão: manter o texto recebido integralmente em `PROJECT_SPEC.md` como autoridade de escopo.
- Motivo: preservar critérios completos e evitar perda em sessões futuras.

## D-002 — Engine

- Estado: pendente de confirmação local.
- Direção especificada: Godot 4 estável, exclusivamente 2D. Registrar versão instalada antes do bootstrap.

## D-003 — Orçamento parcial de atributos no laboratório

- Data: 2026-12-04.
- Decisão: experimentar no runner AI-only um orçamento fixo de 15 pontos para os cinco ratings de classe, projetados por `bounded_water_filling` em 1–5.
- Motivo: criar uma normalização determinística testável enquanto o orçamento multidimensional da especificação é desenvolvido a partir do combate real.
- Limites: apenas ratings de classe; exclui atributos da criatura, energia, combos, passivos, sinergias e demais capacidades. É diagnóstico do laboratório, não modo competitivo nem regra pública. Métricas ainda mostram forte viés vermelho; sem aprovação de equilíbrio.

- 2026-12-04 — Energia inicial do Element Burst: máximo 100, custo-base 30, regeneração 5/s. A recarga de 8/s anterior foi elevada demais frente ao cooldown de 4 s (recarregava praticamente todo o custo antes da próxima janela); 5/s cria consumo líquido quando o especial é repetido no cooldown. Parâmetro segue provisório: na matriz de 432 partidas não alterou o placar observado, portanto não é gate de balanceamento. A energia runtime não se confunde com orçamento competitivo total.
- 2026-12-04 — Ratings experimentais de recuperação e potencial de combo no pool de criatura: recuperação=`attack_profile.duration - windup - impact`, direção lower-is-better; potencial de combo=`sum(damage_scaling) * (1 + chain_window)`, direção higher-is-better. A saída altera duração real do ataque e escalas posteriores mantendo o primeiro hit. São fórmulas de ranking/projeção para o laboratório atual, não valores aprovados para PvP humano.
- 2026-12-04 — No laboratório AI-only, ampliar o pool parcial de criatura a 27 pontos/nove dimensões. Força mapeia para dano base; DPS estima dano base por duração mais especial por ciclo de energia e afeta multiplicador de dano; invulnerabilidade deriva dash + recuperação e escala essas janelas. Limites em JSON e hash determinístico. Manter explicitamente os pools de classe e criatura separados e energia fora do total até concluir projeção/custos de todas as dimensões. Resultado de matriz (duelo vermelho 167–121, equipe 83–61) não aprova balanceamento.
- 2026-12-04 — Registrar `max_energy` no perfil por espécie e incluir energia como décima dimensão (30 pontos) no pool parcial AI-only. O rating ajusta reserva inicial/teto e escala regeneração e custo do especial por multiplicador limitado. Isso avança o requisito de energia, mas não substitui o orçamento único: pool de classe permanece separado e não se assume equivalência com custos de cura, sinergia ou passivos. Matriz vermelha 168–120 duel/85–59 equipe; sem gate.
- 2026-12-04 — Unificar a implementação matemática de bounded water-filling em `CompetitiveCapacity.project` e registrar os quinze nomes da especificação em schema dedicado. Orçamento de protótipo 45 = 15 ratings neutros de 3; é uma escolha de calibração ainda não aprovada. Separar a existência do schema da ativação runtime: pools parciais atuais permanecem em uso até fontes de loadout e efeitos das 15 dimensões serem integrados e testados.


## 2026-12-04 — orçamento único aplicado no laboratório AI-only

Decisão: mapear as 15 dimensões para um único vetor bounded water-filling de 45 pontos por loadout no laboratório. As fontes cobertas são espécie, classe, elemento e fusões; efeitos entram no runtime dos dois lados e os pools parciais anteriores ficam desligados nessa matriz. Manter explícito que isso ainda não cobre equipamentos/progressão nem o modo competitivo do cliente. Evidência: smoke runtime e duas matrizes idênticas (`5dd3fb1656968b124fe8f4733ae6636d1f2b2e2391ea1f1609b0a351bbb2af0e`). Sem aprovação de balanceamento; 32 divergências laterais e vantagem vermelha observadas.


## 2026-12-04 — trial local separado do torneio

Decisão: oferecer uma partida humana contra IA com criatura inicial, classe-base e elemento-base emprestados, usando a capacidade unificada e sem conceder progressão. Espelhar os dois poderes no bot para a primeira configuração e manter o torneio de exibição independente. O modo está marcado publicamente como protótipo não ranqueado. Próximo: habilitar fusões e fontes de equipamento/progressão sob o mesmo vetor. Evidência `.agent/evidence/competitive-borrowed-loadout-local-v1.md`; equilíbrio permanece reprovado/pendente.


## 2026-12-04 — fusões no draft local

Permitir todas as 66 fusões de classe e as 66 elementais como opções emprestadas, espelhando a configuração no adversário IA e preservando a projeção comum de 45 pontos. A fusão selecionada substitui o poder-base da categoria correspondente. Manter evolução, progresso e torneio público isolados. Smoke, regressão completa e matriz repetida passaram; viés vermelho permanece. Próxima: bindings determinísticos de equipamentos/progressão. Evidência `.agent/evidence/competitive-borrowed-loadout-fusions-v1.md`; checkpoint 0047.


## 2026-12-04 — normalizar fontes emprestadas de equipamento/progressão

Para o trial local, um amuleto selecionável e a faixa de nível da criatura selecionada compõem os ratings antes da projeção bounded-water-filling. O adversário recebe os mesmos modifiers, ambos os perfis conservam 45 pontos, e o nível não concede XP nem bônus de perfil ao final. Usar seis itens universais nesta camada é apenas a regra de loadout emprestado; propriedade, obtenção PvE, troca e sinks da economia permanecem por implementar. Matriz 432 partida repetida e diagnóstico ainda favorece vermelho. Não aprovar equilíbrio. Evidência `.agent/evidence/competitive-loadout-equipment-progression-v1.md`, checkpoint 0048.

## ADR-001 — envelope binário para controle de sala

- Data: 2026-12-05.
- Estado: aceito para contrato e testes; transporte e uso em produção adiados.
- Contexto: a seção 37 exige contratos binários versionados entre cliente Godot com GDScript tipado e servidor autoritativo em Go, além de testes de contrato e limites de mensagem. A seção 36 exige multiplayer direto e confiável sem dependência proprietária. A própria seção 37 condiciona WebSocket binário à medição de arena e exige alternativa quando latência/perda não forem adequadas.
- Decisão: congelar primeiro `AW` v1, um envelope binário big-endian com magic, versão, kind, sequência não nula, tamanho explícito e payload de até 1024 bytes. Implementar parsers equivalentes em Go e Godot e um vetor hexadecimal comum. Reservar IDs de controle de sala; schemas tipados por mensagem virão antes de qualquer conexão real.
- Transporte: preferir WebSocket binário apenas para controle de sala e troca confiável após uma etapa de benchmark. Não decidir que WebSocket serve para arena em tempo real; sua aptidão para combate permanece uma pergunta experimental, conforme a especificação.
- Consequências: o contrato é pequeno e independente de bibliotecas externas. Um ID de sequência sem sessão/janela não impede replay. O limite de payload não substitui limite de conexão, rate limit nem validação de schema. Sem TLS/autenticação/autoridade de servidor, o protocolo não deve ser exposto à Internet.
- Ferramenta local: Go 1.27.4 oficial, Linux x86-64, checksum verificado e instalado fora do repositório; os artefatos do jogo não devem depender do toolchain.
- Evidência: `.agent/evidence/network-protocol-contract-v1.md`. Sem aprovação do GATE-07 ou alegação de lobby/servidor online.

### ADR-001 — acompanhamento de implementação local (2026-12-05)

- Payloads dos kinds 1–7 foram tipados e implementados para o primeiro fluxo de sala: Hello/HelloAck, CreateRoom/JoinRoom, RoomReady, Error e Ping/Pong.
- O endpoint Go é loopback-only, com 32 conexões, 64 salas, 8 sessões por sala, 30 s de timeout de leitura, 5 s de escrita, limpeza de salas sem membros e IDs incrementais por instância. O cliente Godot também bloqueia URLs fora de loopback e restringe buffers/filas.
- Fixada `github.com/coder/websocket v1.8.15`. Sua API contextual e binária facilita impor limites/timeout no protótipo [documentação oficial do projeto](https://github.com/coder/websocket). A Godot `WebSocketPeer` permite mensagem binária por `send(..., WRITE_MODE_BINARY)` e exige polling recorrente [documentação estável Godot](https://docs.godotengine.org/en/stable/classes/class_websocketpeer.html).
- O smoke Godot usa dois clientes reais de loopback e verifica criação/junção e Ping/Pong. Testes Go verificam replay/ordem, campos inválidos, sala ausente, limite de conexão e bind público rejeitado; `go test -race` e `make test` passaram.
- Estado continua experimental e sem acesso remoto. Sem autenticação, TLS, rate limit por IP/sessão, matchmaking, descoberta, autoridade de combate, integração de partida ou reconexão. Não aprova o GATE-07.

## ADR-002 — recorte cooperativo autoritativo local

- Data: 2026-12-05.
- Estado: aceito como experimento local verificável; não aprovado para produção ou para GATE-07.
- Contexto: as seções 36, 37 e 41 exigem que clientes não decidam resultados e pedem testes de protocolo/replay antes da autoridade dos modos completos. A ADR-001 deixou deliberadamente o protocolo sem gameplay.
- Decisão: ampliar o envelope para `AW` v2, sem mudar cabeçalho nem kinds v1, com Start/Input/Snapshot/Result tipados. Validar slot pela sessão WebSocket, sequência da conexão, ID monotônico do comando, ação e cadência. Rodar apenas a expedição `coop-seed-grove-v1` a 60 Hz no servidor Go; enviar snapshots a 10 Hz e registrar inputs suficientes para reconstruir hash final.
- Restrições: partida de exatamente dois participantes, seed aleatória por servidor e PRNG explícito para estado determinístico, loopback-only, sem persistência/recompensa e com aborto em desconexão. A cena 2D é ferramenta isolada. A escolha de WebSocket ainda não foi medida para arena e não implica adequação ao combate.
- Evidência: `.agent/evidence/network-authoritative-coop-v1.md`; `go test -race`, dois clientes Godot e suíte integral passaram. Próximo: ciclo de vida de servidor local empacotado e rota real no menu; depois resolver os requisitos remotos de segurança/serviço, autoridade dos modos completos, medição e compatibilidade das plataformas.

## ADR-003 — ciclo de vida do laboratório loopback empacotado

- Data: 2026-12-05.
- Estado: aceito para protótipo local; sem alegação de validação de cliente distribuído ou Windows nativo.
- Contexto: a seção 36 exige iniciar servidor local automaticamente quando necessário e não exigir Go do jogador; a seção 55 pede servidor incluído para Linux/Windows. O protótipo ainda precisa limitar-se ao loopback.
- Decisão: compilar artefatos Go estáticos para Linux/Windows amd64 e incluí-los como recursos Godot; extrair para `user://` antes de executar porque PCK não é um caminho executável. O autoload inicia em `127.0.0.1:0`, valida a prontidão por HTTP e encerra pelo endpoint loopback usando token de 256 bits gerado pelo cliente; parada do Go fecha tick loop e servidor HTTP. O runtime não invoca o toolchain.
- Limites: build PE foi inspecionado/cross-compiled, mas não executado num Windows nativo. Sem empacotamento dos próprios clientes, installer/AppImage, segurança de sessão remota, NAT/matchmaking/reconexão ou autoridade da arena/RPG. Não aprova GATE-07.
- Evidência: `.agent/evidence/network-coop-lab-menu-packaging-v1.md`.

## ADR-004 — agenda de falhas WebSocket sem fingir perda IP

- Data: 2026-12-05.
- Estado: aceito como teste determinístico de integração; não é benchmark de rede nem critério final de resiliência.
- Contexto: o jogo precisa provar convergência sob atraso/jitter e definir o resultado ao perder um cliente. A camada WebSocket sobre TCP entrega bytes em ordem e retransmite perdas; descartar frames arbitrários quebraria sequência de sessão e testaria protocolo malformado, não gameplay resiliente.
- Decisão: introduzir atraso/jitter por sequência no proxy do teste, omitir inputs no nível do jogador em tick escolhido, desligar abruptamente um socket e exigir `Result(aborted)` com hash terminal. Cada slot recebe token aleatório de uso único no `Start`; uma nova conexão pode recuperar apenas o resultado terminal enquanto a sala persiste. Sequência duplicada encerra a conexão e replay do token consumido é rejeitado. A recuperação funcional também inicia sala nova com snapshot inicial igual nas duas pontas. Fixar seed/hash e repetir dez vezes.
- Limites: não simula perda IP real, variação de RTT física, NAT ou retomada de partida ativa/sessão original. Um benchmark posterior deve usar emulador de rede/ambiente real antes de alegar adequação do transporte à competição.
- Evidência: `.agent/evidence/network-reconnect-fault-harness-v1.md`.

## ADR-005 — orçamento de mensagens por sessão no protótipo local

- Data: 2026-12-05.
- Estado: aceito para loopback; não é defesa suficiente para um servidor público.
- Contexto: cada socket aceitava mensagens indefinidamente, embora já houvesse limite de conexões, frame e timeout de leitura. O input atual tem teto de uma ação por tick, até 60/s.
- Decisão: token bucket independente por conexão, capacidade 180, refill 120/s. Excesso retorna erro tipado e fecha a sessão; o idle read timeout de 30 s permanece.
- Limites: não há quota global por IP, autenticação de conta, TLS nem defesa distribuída. Alterar o ritmo de jogo exige revisar esse orçamento com telemetria e teste.
- Evidência: `.agent/evidence/network-session-rate-limits-v1.md`.

## ADR-006 — slots e autoridade da primeira arena online em equipe

- Data: 2026-12-05.
- Estado: aceito para a fatia 2v2; a compatibilidade wire e o lobby ainda serão implementados/verificados.
- Decisão: quatro clientes humanos, cada qual controla um fighter imutável durante a partida; slots 0–1 formam equipe 0 e 2–3 equipe 1. O servidor valida input/sequence por slot. O ruleset de Go `arena-team-authority-v1` é aditivo e não altera o schema duel AW v3. A seleção de alvo usa distância Manhattan e desempate por slot, seguida de dano simultâneo.
- Motivação: room atual e `Game` v3 assumem 1v1, então reinterpretá-los como dois clientes que comandam quatro corpos confundiria ownership/inputs e arriscaria replay/reconnect compatível. Quatro sessões tornam a autoridade e reconexão individual explícitas.
- Evidência parcial: `.agent/checkpoints/network-team-arena-sim-v1.md`. A decisão não afirma adequação final de tick/latência nem satisfaz a seção 36.

## ADR-007 — namespace AW v4 para combate de equipe

- Data: 2026-12-05.
- Estado: envelope aceito; payloads e runtime ainda em desenvolvimento.
- Decisão: reservar versão AW 4 kinds 20–26 para `arena-team-authority-v1`, mantendo os intervals de kinds AW 1/2/3 intactos. Kinds compartilhados são sempre interpretados em conjunto com a versão.
- Evidência: `.agent/checkpoints/network-team-arena-protocol-v1.md`. A reserva não declara compatibilidade cliente/servidor até o contrato estrito Godot e o lobby passarem E2E.

## Nota de implementação — schemas Godot AW v4

Em 2026-12-05, `NetworkProtocol` passou a validar os sete kinds da reserva AW v4 e `NetworkClient` passou a expor start/input/reconnect para slots de equipe. Smoke Godot de contrato PASS. Isso fecha somente validação/API local; servidor ainda não roteia v4, como registrado em `.agent/checkpoints/network-team-arena-godot-contract-v1.md`.


## ADR-008 — implementação integrada da arena de equipe AW v4

- Data: 2026-12-05.
- Estado: fatia 2v2 local verificada; GATE-09 segue em andamento.
- Decisão: integrar kinds 20–26 com quatro participantes diretos, atribuindo slots pela ordem de entrada; limitar cada sessão ao seu slot; conservar AW v3 para duelo. Reusar o ingresso de espectadores AW v1 e emitir snapshots compactos sob 1 KiB. A recuperação do replay terminal é server-side e determinística; transferência/playback AW v4 fica fora desta fatia.
- Evidência: `.agent/checkpoints/network-online-team-arena-v1.md`; E2E agregado com clientes/cenas Godot e pacote Linux.
- Limites: roster fixo, sessões/replays voláteis, sem teste Windows nativo, sem hosting remoto/medição de rede competitiva.


## ADR-009 — apresentação especial separada da simulação

- Data: 2026-12-05.
- Estado: aceito para quatro espécies-base; cobertura ainda parcial.
- Decisão: reutilizar o relógio especial já autoritativo para escolher uma das quatro frames da strip específica do animal por meio de `arena_attack_visuals.gd`; a apresentação não escreve HP, comandos, timers nem estado hashado. O mesmo adaptador serve player e rival e restaura idle após o especial.
- Evidência: `arena_special_visual_smoke` confirma os quatro estágios e hash inalterado por cada chamada; quatro capturas OpenGL e proveniência em `.agent/checkpoints/0142-authored-special-attack-roster.md`.
