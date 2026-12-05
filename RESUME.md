# Retomada — Goal único Anima Wilds 1.0

## Estado

- Goal nativo `01a23e5c-67fe-7a61-b23f-4db0c543bf17` está pausado pelo proprietário após a primeira build local testável; o objetivo completo Anima Wilds 1.0 permanece inalterado e incompleto. Checkpoint de pausa: `.agent/checkpoints/0150-local-linux-debug-build.md`.
- A solicitação posterior preparou a configuração do Codex Cloud e o workflow GitHub Actions em `.agent/checkpoints/0151-cloud-and-github-actions-build.md`; isso não reativa a sequência de gameplay. A execução Actions `47558923128` passou e produziu o artefato por 30 dias. O Cloud requer publicação da configuração pela UI da conta.
- Escopo integral e requisitos: `PROJECT_SPEC.md` (SHA-256 `a8b8f1972bd850f7b267b602f464a83dbe839c297c5f7f75d656b440d59b0420`). Não declarar gates globais sem evidência.
- Retomada planejada: `arena.vertical_slice`; checkpoint de pausa mais recente: `0150-local-linux-debug-build.md`. O benchmark AI-only v4 completou 100.224 partidas em 232 seeds, zero timeouts; análise e reprodução do seed final são registradas em `.agent/reports/ai-combat-benchmark-100k-v4.md`. Segue necessária investigação causal de classe/elemento/estilo e assimetria de equipes; GATE-07 e GATE-08 permanecem abertos. A especificação integral não foi reduzida.
- GATE-14: `VERIFIED` (12/12), relatório `.agent/reports/gate-14-minigames-acceptance-v1.md`; snapshot `.agent/evidence/gate-progress-audit-v14.md`. Esse estado aprova somente o catálogo funcional dos minigames. Outros 15 gates seguem em progresso e 5 não iniciados; Goal ativo.

## Unidade 0110 — temporização de ataque nos registros de equipe

- Elapsed/duration dos ataques primários e startup/active azul foram migrados para cada registro; aliases seguem compatíveis, hash inclui os valores. `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram. Falta migrar flags, combo e defesa; sem aprovação de GATE-08. Evidência `.agent/evidence/primary-attack-timing-team-state-v1.md`.

## Unidade 0109 — cooldown de ataque nos registros de equipe

- Cooldown primário usa o campo `attack_cooldown` por combatente; aliases de compatibilidade continuam sincronizados e o hash por equipe cobre o valor. `team_arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram. Fases de ataque e os demais estados por lado continuam por migrar. Evidência `.agent/evidence/primary-attack-cooldown-team-state-v1.md`; sem aprovação de GATE-08.

## Unidade 0108 — energia primária nos registros de equipe

- Energia de cada primário está no registro do lutador; os aliases antigos ficam sincronizados e o hash por equipe inclui a reserva. `team_arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram. A suíte integral não foi executada porque processos Godot de RPG balance e network client permanecem ativos. Evidência `.agent/evidence/primary-energy-team-state-v1.md`; GATE-08 aberto.

## Unidade 0107 — HP primário nos registros de equipe

- Registros de combatente agora são a fonte de verdade para HP primário; aliases de compatibilidade leem/escrevem o registro. `team_arena_smoke`, `ai_only_smoke` e `arena_smoke` passaram. Ainda faltam outros estados de combate e a matriz completa. Evidência `.agent/evidence/primary-health-team-state-v1.md`; sem aprovação de GATE-08.

## Unidade 0106 — resolução simultânea de especiais AI-only

- Em AI-only, os dois relógios de especiais avançam antes de resolver. Se ambos cruzam impacto no mesmo tick, os dois ataques conectam sem interrupção mútua. `ai_only_smoke` passou; trace e matriz completos repetidos duas vezes, idênticos. Matriz: 12/12, zero unresolved, 3/6 pares invariantes, 3/6 Red/Red. `make test` integral ficou pendente por processos Godot preexistentes de RPG/network ainda ativos no workspace. Ver `.agent/evidence/ai-mirror-special-interrupt-order-v1.md`; não declarar GATE-05.

## Laboratório de combate

- Execução `make benchmark-combat-100k` concluiu 100.224 partidas em 232 seeds, zero timeout. Manifesto original preservado em `.agent/evidence/ai-combat-benchmark-progress.json` (mutável e fora do commit).
- Auditoria curada `.agent/evidence/ai-combat-benchmark-100k-v1.md/json`: Azul 43.613, Vermelho 56.611; desequilíbrio e outliers por estilo/loadout permanecem. A execução AI-only não aprova equilíbrio ou GATE-07.
- `scripts/arena.gd` mudou depois daquela coleta para o minigame de sobrevivência. A execução permanece baseline da versão hashada, mas não se deve agregar lotes novos ao manifesto antigo; novo benchmark versionado é necessário antes da aceitação do gate. Não afrouxar critérios.

## Retrospectiva — RPG

- `rpg.ai_policy_balance_matrix_v1` comparou três políticas versionadas, com self-play estratificado e partidas cruzadas pareadas/espelhadas: 792 partidas, nenhum timeout/empate, side screen entre 48,48% e 51,01% por tamanho. Repetição integral idêntica, digest `85a33015a5a82dd759e59a1c03f1d8887b3954214b0227c2a2902d5c608d9b7a`.
- As taxas de espécie mudam com política/oponente; não calibrar atributos a partir desta matriz determinística pequena. Evidência `.agent/evidence/rpg-ai-policy-balance-v1.md`, relatório `.agent/evidence/rpg-battle-balance-v4.json`.
- `rpg_battle_balance_smoke`, `rpg_battle_smoke` e `make test` passaram. GATE-10 continua parcial; progresso do RPG não aprova balanceamento global.

## Continuidade do menu

- Checkpoint 0092 (`phase1.credits_support_routes_v1`) adicionou créditos verificáveis e formulário que salva feedback localmente. Smoke e suíte completa passaram; captura `.agent/evidence/main-menu-credits-support-1280x720.png` revisada.
- Unidade 0093 implementou Continue/New World pelo autoload `WorldSession`: sessão local versionada, seed/posição retomadas, confirmação ao substituir e perfil preservado. Smokes e `make test` passaram; `.agent/evidence/continue-new-world-v1.md` registra também que isso não constitui mundo aberto integral.
- Unidade 0094 conectou “Competitive Arena” diretamente ao rascunho normalizado e trial local existente. Smoke cobre entrada/início/saída; `make test` passou. Evidência `.agent/evidence/competitive-arena-menu-entry-v1.md`.
- Unidade 0095 conectou “Combat Lab” ao treino livre com dummy, sem XP, e verificou o perfil antes/depois. `make test` passou. Isso não substitui a seção 25 de laboratório automatizado.
- Unidade 0096 adicionou “Multiplayer · Local Co-op” para a expedição P1/P2, com controles e tutorial reais. Smokes e `make test` passaram; `.agent/evidence/local-multiplayer-entry-v1.md` registra o limite local.
- `phase1.main_menu_full_access` segue em progresso. Próxima unidade: lobby online em protocolo versionado e servidor local; depois servidor comunitário. Não apresentar os modos online como entregues.

## Histórico de unidades

- `0064-flag-capture-minigame.md`: modo local 2×2 com captura/retorno de bandeiras, IA runner/defender, dash, três pontos, recorde, replay, recompensas idempotentes e sons originais. Smoke focal, fluxo das oito cenas e `make test` passaram; evidência `.agent/evidence/flag-capture-minigame-v1.md`.
- `0065-survival-waves-minigame.md`: entrada dedicada `V` com tutorial, três dificuldades, 10 ondas finitas na arena real, saúde persistente, vitória/derrota, recorde, replay e prêmio idempotente. `make test`, fluxo de nove cenas, validadores e captura repetível passaram; evidência `.agent/evidence/survival-waves-minigame-v1.md`.
- `0066-creature-football-minigame.md`: futebol 2×2, com passes/chutes, bots animais, goleiro, placar, dificuldade, bônus anatômicos, recorde, replay e prêmio idempotente. `make test`, fluxo de dez cenas, validadores e captura repetível passaram; evidência `.agent/evidence/creature-football-minigame-v1.md`.
- `0067-knockout-arena-minigame.md`: ring-out 2D 4 animais, ataques com dano/impulso, dash, dificuldades, vitória/derrota/empate, recorde, replay e recompensas diárias idempotentes. Smoke, fluxo de onze cenas, `make test`, validadores e captura OpenGL repetível/revisada passaram; evidência `.agent/evidence/knockout-arena-minigame-v1.md`.
- `0068-cooperative-expedition-minigame.md`: expedição diária cronometrada de três santuários, companion animal IA ou coop local P1/P2, três dificuldades, score, recorde, vitória/timeout, replay e prêmio diário idempotente. Smoke, fluxo de doze cenas, `make test` com os 12 smokes, validadores e captura OpenGL repetível/revisada passaram; evidência `.agent/evidence/cooperative-expedition-minigame-v1.md`.
- `0069-gate14-minigames-verified.md`: matriz formal dos doze jogos, smokes na suíte, entrada/retorno, capturas e escopo de igualdade competitiva; GATE-14 verificado com limitações declaradas.
- `0070-audio-catalog-audit.md`: 27 WAVs catalogados, mas apenas uma faixa composta e nenhum controle de volume por categoria; GATE-15 segue pendente. Relatório `.agent/evidence/audio-catalog-audit-v1.md`.
- `0071-audio-music-catalog.md`: 15 composições locais novas + Mosslight = 16 faixas em 15 categorias; síntese reproduzível duas vezes, manifesto enriquecido e validador integrado. `make test` passou. Evidência `.agent/evidence/audio-music-catalog-v1.md`; GATE-15 segue pendente.
- `0072-audio-mixer-controls.md`: buses Music/SFX/Ambience/UI, preferências persistentes, overlay F2 e roteamento de players atuais; tema Verdant Ring ligado ao bus Music. Smoke focal/runtime e `make test` passaram. Evidência `.agent/evidence/audio-mixer-controls-v1.md`; GATE-15 segue pendente.
- `0073-audio-context-music.md`: player Music compartilhado troca de tema ao navegar por arena/bosque/minigames; inclui Rootback, fase de despertar e torneio. Smokes de fluxo/tournament/áudio e `make test` passaram. Evidência `.agent/evidence/audio-context-music-v1.md`; GATE-15 segue pendente.
- `0074-audio-combat-cues.md`: 15 cues sintetizados para UI, ataque/guarda/esquiva/poder/elemento/fusão/evolução, vitória/derrota e vocalizações por espécie; smoke de integração e geração determinística duas vezes; `make test` passou. Evidência `.agent/evidence/audio-combat-cues-v1.md`; GATE-15 segue pendente.
- `0075-audio-ambience-loops.md`: cinco camas ambientais de 12 s; água e vento selecionados nos minigames aquático/aéreo, player Ambience global e fallback headless. `make test` e `make verify-audio-runtime` passaram; geração integral repetida idêntica. Evidência `.agent/evidence/audio-ambience-loops-v1.md`; GATE-15 segue pendente.
- `make test` e validadores de conteúdo/assets passaram nesta retomada. Capturas `.agent/evidence/flag-capture-1280x720.png`, `.agent/evidence/survival-waves-1280x720.png` e `.agent/evidence/creature-football-1280x720.png`.

## Próximas ações

1. Planejar uma validação adicional de equilíbrio com política/oponente mais representativos e mais amostras antes de calibrar atributos; nunca tratar Wilson descritivo como inferência.
2. Continuar `phase1.main_menu_full_access` com arena competitiva integrada e os destinos restantes da seção 34, depois prosseguir pelas demais fases/gates obrigatórios.
3. Prosseguir pelas unidades e pacotes integrais dos 21 gates em `ROADMAP.md` e `ACCEPTANCE_CRITERIA.md`, sem reduzir escopo.

Preservar o arquivo preexistente `goal` e o manifesto mutável do laboratório; não os incluir no Git. Não publicar nem distribuir externamente.

- `0076-audio-elemental-cue-palette.md`: 12 cues originais por elemento, selecionados em impactos especiais; geração determinística, validador de variantes, smoke focal e `make test` passaram. Evidência `.agent/evidence/audio-elemental-cue-palette-v1.md`; GATE-15 segue pendente.

- `0077-audio-fusion-cues.md`: cues separados para fusão de classes e elemental, seleção de runtime validada, geração determinística, smoke focal e `make test` passaram. Evidência `.agent/evidence/audio-fusion-cues-v1.md`; GATE-15 segue pendente.

- `0078-audio-defense-dodge-variants.md`: contra-ataque temporizado e esquivas verticais selecionam cues próprios; smoke, suíte, validadores e geração determinística passaram. Evidência `.agent/evidence/audio-defense-dodge-variants-v1.md`; GATE-15 segue pendente.

- `0079-main-menu-entry.md`: novo menu 2D tornou-se a cena inicial e conecta exploração, arena rápida, corrida, áudio e saída; smoke e `make test` passaram; captura 1280×720 inspecionada. Evidência `.agent/evidence/main-menu-entry-v1.md`. A seção 34 segue incompleta; lista de destinos pendentes registrada na evidência.


- `0080-minigames-hub.md`: o hub do menu conecta os doze minigames a cenas existentes; smoke de todos os caminhos, lançamento real, retornos, suíte completa e validadores passaram. Captura `.agent/evidence/minigames-hub-1280x720.png` inspecionada; evidência `.agent/evidence/minigames-hub-v1.md`. `phase1.main_menu_full_access` continua aberta; próximo passo é implementar um destino real pendente e seu sistema, em unidade pequena.


- `0081-creature-collection.md`: coleção de quatro espécies lê o catálogo/perfil, apresenta evolução e progressão, e altera a criatura ativa compartilhada. Smoke, `make test`, validadores e capturas do menu/coleção passaram. Evidência `.agent/evidence/creature-collection-v1.md`. `phase1.main_menu_full_access` segue aberta: implementar próximos destinos e sistemas reais, sem placeholders.


- `0082-rpg-turn-engine-core.md`: núcleo headless por turnos de 1×1 a 4×4 usa catálogo existente, iniciativa e ações básicas com hashes reprodutíveis. `rpg_battle_smoke` e `make test` passaram. GATE-10 ainda não é funcionalmente completo. Próxima tarefa persistida: `rpg.turn_engine_tactical_depth_v1` — posições, proteção, trocas, estados e sinergias, preservando determinismo.


- `0083-rpg-formation-protection.md`: formação 2×2, alcance de classes, interceptação de aliado, troca de slots e validação sem mutação em erro. `rpg_battle_smoke`, `audio_effects_smoke` e `make test` final passaram. Evidência `.agent/evidence/rpg-formation-protection-v1.md`. Próxima tarefa: `rpg.status_synergy_v1` — estados temporários e sinergias de classe/elemento com regras declarativas e replay determinístico.


- `0084-rpg-status-synergy.md`: receitas de sinergia fogo/vento, água/vento e guardião/místico; burn e dampened são limitados por ativações/golpes. Smokes e `make test` integral passaram. Um aviso ObjectDB não fatal segue no encerramento do smoke de áudio e está declarado na evidência. Próxima tarefa: `rpg.environment_joint_actions_v1`.

- `0085-rpg-environment-joint-actions.md`: três ambientes com cura/modificadores; sinergias cobram ambos os participantes, refletem posições da formação e registram resolução determinística. Smokes e `make test` passaram; GATE-10 segue parcial. Próxima tarefa: `rpg.playable_battle_flow_v1` — integrar seleção de equipe/ambiente e ações do motor à UI tática local.

- `0086-rpg-playable-battle-flow.md`: setup local de time/campo/tamanho, combate 2D 1×1–4×4, IA determinística para Red e perfil com W/L/XP idempotentes; rota pelo menu, smokes, suíte e capturas revisadas. GATE-10 segue parcial. Próxima tarefa: `rpg.battle_ledger_v1` — persistir o histórico/replay completo com regras, times, eventos e hash final.

- `0087-rpg-battle-ledger.md`: ledger persistente de RPG com versão, ID canônico, validação, replay/hash exato, recarga e recompensas idempotentes; smoke focal, UI smoke e `make test` passaram. GATE-10 segue parcial.
- Próxima ação RPG: `rpg.battle_balance_audit_v1`, montar benchmark pareado e reproduzível por tamanho de equipe, campo, composição e política de IA; diagnosticar enviesamentos antes de ajustes. Em paralelo, fases restantes e os outros gates permanecem no escopo do Goal.

## Continuidade — rede

- `network.protocol_contract_v1` (0097) concluída: contrato `AW` binário v1 validado cruzadamente em Go/GDScript, Go oficial checksum-verificado em instalação local, ADR-001 e suíte completa PASS. GATE-07 continua parcial; nenhuma conexão online foi implementada.
- `network.local_lobby_server_v1` (0098) concluída: handshake WebSocket real de loopback com dois clientes Godot, servidor Go, sala determinística, Ping/Pong, limites e rejeição do bind wildcard. Não há gameplay em rede ou segurança para acesso remoto.
- `network.authoritative_coop_slice_v1` (0099) concluída: protocolo v2 e minijogo de coleta no bosque a 60 Hz, dois clientes Godot, snapshots/resultados, rejeição de comandos inválidos e replay hash determinístico; smoke da cena 2D independente. Evidência `.agent/evidence/network-authoritative-coop-v1.md`.
- Unidade 0100 integrou o laboratório ao menu e incluiu servidores Go para Linux/Windows amd64; o binário Windows só foi cross-compiled. Unidade 0101 adicionou agenda de falhas WebSocket repetível e recuperação única do resultado terminal após aborto. Unidade 0102 limitou mensagens por sessão e preservou o fluxo Godot normal. Unidades 0103–0105 corrigiram orientação, custo/cooldown e dois efeitos especiais AI-only e mantiveram trace/matriz reproduzíveis. Ainda há 3/6 pares Red/Red. Próxima subunidade: `arena.ai_mirror_special_interrupt_order_v1`; `arena.multifighter_modes` e o laboratório permanecem abertos. Requisitos de auth/TLS, partida ativa retomável e servidores remotos seguem sem entrega. Nenhum GATE de rede foi aprovado.
- Retomar também o fluxo da seção 34 e as demais fases conforme `.agent/state.json`, `.agent/tasks.json`, `ROADMAP.md` e `PROJECT_SPEC.md`; não declarar conclusão até os gates e executáveis integrais estarem comprovados.

## Retomada — unidade 0111

- `arena.primary_attack_flags_team_state_v1` concluída: flags pending/resolved/connected, ataque pesado/direção azul, escala de dano e combo por lado vivem nos registros primários; aliases continuam sincronizados e a assinatura determinística inclui esses estados.
- PASS em `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke`, logs em `.agent/evidence/primary-attack-flags-*-smoke-v1.txt`. `make test` integral não foi executado porque os processos preexistentes de RPG balance e network client seguem ativos.
- Próxima tarefa: migrar guarda/defesa, temporizadores de status e hitstun dos combatentes primários para os registros, verificando reset, interrupção e replay. Manter `arena.multifighter_modes` e GATE-08 abertos; o Goal 1.0 continua ativo.

## Retomada — unidade 0112

- `arena.primary_defense_status_team_state_v1` concluída: `player_guarding`, timers de status, stagger, hitstun, knockdown e invulnerabilidade de recuperação dos primários são armazenados nos registros de equipe; aliases continuam compatíveis. Hash de equipe e reset cobertos.
- PASS em `team_arena_smoke`, `impact_state_smoke`, `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke`. Logs em `.agent/evidence/primary-defense-status-*-smoke-v1.txt`. Um parse inicial falhou por indentação no novo setter, foi corrigido e a repetição passou. `make test` integral não foi executado enquanto os processos preexistentes seguem ativos.
- Próxima tarefa: mapear e migrar os demais estados especiais/movimento dos combatentes primários ao estado por equipe; manter `arena.multifighter_modes` e GATE-08 abertos.

## Retomada — unidade 0113

- `arena.primary_special_team_state_v1` concluída: cooldown, elapsed/duration, startup/active azul, flags pending e flash azul, além de elapsed/duration/pending/cooldown vermelho, agora ficam nos registros primários. Aliases preservados; assinatura determinística inclui estado de especial.
- PASS em `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke`; logs em `.agent/evidence/primary-special-*-smoke-v1.txt`. O smoke detectou inicialmente reset incompleto de startup/active; foi corrigido e repetido com PASS. `make test` integral segue adiado por processos preexistentes ativos.
- Próxima tarefa: migrar temporizadores e estado primário de dash/projétil, verificando movimento, invulnerabilidade e replay. GATE-08 e a matriz completa continuam em aberto.

## Retomada — unidade 0114

- `arena.primary_movement_projectile_team_state_v1` concluída: cooldown/invulnerabilidade/tempo/direção/pendência do dash azul e cooldown de projétil azul/vermelho são campos dos registros primários; aliases preservados. A assinatura inclui esses estados e os projéteis dinâmicos seguem hashados.
- PASS em `team_arena_smoke`, `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke`; este último verifica colisões reais de projéteis nas duas orientações. Logs `.agent/evidence/primary-movement-projectile-*-smoke-v1.txt`. `make test` integral segue adiado por processos preexistentes.
- Próxima tarefa: migrar estado de locomoção/jump primário e verificar run/jump/counters e replay. GATE-08 permanece aberto.

## Retomada — unidade 0115

- `arena.primary_locomotion_team_state_v1` concluída: corrida ativa, altura/velocidade/gravidade do salto, timer de aterrissagem e janela/flash do contra armazenados no registro primário azul. Aliases compatíveis e assinatura hash atualizada.
- PASS em `team_arena_smoke`, `arena_smoke` (corrida, salto, ataques aéreos e counters), `combat_determinism_smoke` e `ai_only_smoke`; logs `.agent/evidence/primary-locomotion-*-smoke-v1.txt`. `make test` integral segue adiado por processos preexistentes.
- Próxima tarefa: inventariar e migrar orientação/facing e estados de animação/hit-flash por combatente. GATE-08 permanece aberto.

## Retomada — unidade 0116

- `arena.primary_orientation_animation_team_state_v1` concluída: facing azul/vermelho, timers `attack_flash`/`hit_flash` e estado/tempo visual de animação são armazenados nos registros primários. Aliases existentes mantidos; orientação, estado e timers entram no hash. `animation_time` é armazenado, mas não entra no hash pois avança por frame de renderização.
- PASS em `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` (60/144 Hz) e `ai_only_smoke`. A divergência inicial de replay foi resolvida retirando o tempo visual do hash; evidencia-se em `.agent/evidence/primary-orientation-animation-team-state-v1.md` e logs associados. `make test` integral segue adiado por processos preexistentes.
- Próxima tarefa: migrar timers de tick de dano contínuo (burn) para os primários e testar o ciclo completo. GATE-08 continua aberto.

## Retomada — unidade 0117

- `arena.primary_status_damage_ticks_team_state_v1` concluída: acumuladores de tick de burn dos dois primários armazenados nos registros, sincronizados pelos aliases e cobertos pelo hash de equipe. Cadência preservada: 2 HP ao cruzar 1 s.
- PASS em `team_arena_smoke`, `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke`. Log focal testa dano de ambos os lados e reset. A primeira execução encontrou ausência de tipo em duas variáveis de teste; corrigido e repetido. `make test` integral segue adiado por processos preexistentes.
- Próxima tarefa: inventariar os últimos estados globais de classe/equipe e identificar quais ainda precisam de autoridade por combatente. GATE-08 continua aberto.

## Retomada — unidade 0118

- `arena.primary_class_stack_team_state_v1` concluída: stacks de classe dos lados azul/vermelho nos registros primários; aliases preservados e assinatura inclui os valores. Gain de stack de Berserker em impacto especial continua coberto.
- PASS em `team_arena_smoke`, `class_mechanics_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke`; logs `.agent/evidence/primary-class-stacks-*-smoke-v1.txt`. `make test` integral segue adiado por processos preexistentes.
- Próxima tarefa: migrar a seleção de forma/evolução e flags de fusão do primário quando forem estado individual do combatente; GATE-08 continua aberto.

## Retomada — unidade 0119

- `arena.primary_loadout_flags_team_state_v1` concluída: flags de forma evoluída azul e fusões de classe/elemento dos primários azul/vermelho armazenadas nos registros; aliases compatíveis, assinatura/hash e reset cobertos.
- PASS em `team_arena_smoke`, `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke`; logs `.agent/evidence/primary-loadout-flags-*-smoke-v1.txt`. `make test` integral segue sem execução por processos preexistentes.
- Próxima tarefa: migrar o índice da criatura primária azul para o campo `fighter_index` e o marcador de participação para o registro; verificar seleção, persistência de recompensa e reset. GATE-08 continua aberto.

## Retomada — unidade 0120

- `arena.primary_species_engagement_team_state_v1` concluída: espécie azul é alias de `fighter_index`, participação é campo `engaged` no primário, ambos incluídos na assinatura determinística e no reset correspondente.
- PASS em `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke`, `class_mechanics_smoke` e `ai_only_smoke`; evidências `.agent/evidence/primary-species-engagement-*-smoke-v1.txt`. `make test` integral segue adiado por processos Godot preexistentes. GATE-08 aberto.
- Próxima ação: inventariar estado global restante por lado para definir uma migração pequena e independente.

## Retomada — unidade 0121

- Auditoria de estado de arena concluída. `guard_input_held` permanece como estado simulação relevante: detecta transição de defesa para contra, atualiza também durante hitstop, zera no reset, mas ainda não está no primário nem no hash.
- Próxima unidade em andamento: migrar esse latch para o primário azul e verificar hold/release/hitstop/reset, sem alterar a ordem atual do tick. GATE-08 permanece aberto.

## Retomada — unidade 0122

- `arena.primary_guard_input_latch_team_state_v1` concluída: latch `guard_input_held` no primário azul, coberta pelo hash/reset e atualizada no mesmo ponto durante hitstop. Cinco smokes PASS; casos de borda hold/release/hitstop verificados.
- Próxima ação: retomar o parent `arena.multifighter_modes` e avançar os modos de arena obrigatórios ainda pendentes. `make test` integral segue adiado por processos preexistentes; GATE-08 aberto.

## Retomada — unidade 0123

- `arena.local_two_player_duel_v1` concluída: duelo local P1/P2 acessível na arena, com movimento/combate/defesa separados, estado e comandos P2 no replay/hash, sem XP single-player. Smokes de equipe, arena, determinismo, classes e AI-only passaram; captura real 1280×720 revisada.
- Limites: teclado P2/gamepad não validados em hardware, remapeamento conflitante não coberto. Multiplayer online e times mistos permanecem ausentes; GATE-08 continua aberto. `make test` integral ainda aguarda encerramento do processo de balanceamento Godot preexistente.
- Próxima ação: avançar `arena.multifighter_modes` contra a lista completa da seção 14, sem tratar esta fatia local como gate aprovado.

## Retomada — unidade 0124

- Em andamento: `arena.local_mixed_player_bot_teams_v1`. A seção 14 ainda exige equipes mistas; a próxima fatia estende o fluxo P1/P2 para 2v2 com um suporte AI em cada lado, mantendo o modo 1v1 acessível.
- Critérios: entradas primárias separadas, atuação dos dois suportes, transição/rematch, replay determinístico, sem recompensa single-player e captura OpenGL inspecionada. Online e a matriz integral permanecem abertos.

## Retomada — unidade 0124 concluída

- `arena.local_mixed_player_bot_teams_v1`: transição local 1v1 → 2v2 P1/P2 + suportes AI → saída padrão. Smokes de equipe e replay passaram; captura 1280×720 inspecionada.
- Limites: slots primários apenas para humanos, sem configuração arbitrária de vagas, validação hardware P2 ou partida online. `make test` integral aguarda PID preexistente 273373; GATE-08 aberto.
- Próxima tarefa: continuar `arena.multifighter_modes` com a próxima modalidade em falta segundo a seção 14 de `PROJECT_SPEC.md`.

## Retomada — unidade 0125

- Em andamento: `network.authoritative_arena_sim_v1`. Próxima fatia do multiplayer é a simulação autoritativa de arena 1v1 no servidor Go, com roster imutável, ticks fixos, inputs sequenciados por sessão, combate determinístico e replay verificável.
- Este núcleo ainda não é modalidade online jogável: transporte AW, fluxo de sala, cliente Godot, validação de latência/desconexão e GATE-09 permanecem pendentes.

## Retomada — unidade 0125 concluída

- `network.authoritative_arena_sim_v1` implementou o núcleo Go server-owned de combate 1v1. Suíte Go, race detector e vet passaram; perfis estão verificados contra o roster local.
- Ainda não é online jogável: falta protocolo AW de arena, ligação ao lobby, cliente Godot/UI, snapshots, desconexão e integração da mecânica completa. GATE-08/GATE-09 continuam abertos.
- Próxima ação: definir o contrato AW para arena (start/input/snapshot/result) e preservar interoperabilidade com o protocolo cooperativo v2.

## Retomada — unidade 0126 concluída

- `network.authoritative_arena_protocol_v3_v1`: kinds 13–16 e schemas estritos em Go/GDScript; vetor golden compartilhado. Go, vet, smoke de protocolo e lobby v2 regressivo passaram.
- Próxima tarefa: integrar v3 e a simulação autoritativa ao servidor de sala; não há arena online jogável ainda. GATE-09 permanece aberto.


## Retomada — unidade 0127 concluída

- `network.authoritative_arena_lobby_integration_v1`: AW v3 e a simulação autoritativa foram integrados ao lobby loopback. Host inicia partida; inputs são validados por sessão/slot/sequência; snapshots/resultados saem no tick fixo; desconexão produz aborto. Atualização de lotação chega ao host. Cadência de snapshot cooperativa v2 preservada em seis ticks.
- PASS: `go test ./... -count=1 -v`, `go test -race ./... -count=1`, `go vet ./...`, `network_protocol_smoke`, smoke de dois clientes Godot v3 (hash comum e aborto) e regressão de dois clientes Godot v2. Evidências `.agent/evidence/network-authoritative-arena-lobby-*`. `git diff --check` passou. O processo Godot preexistente PID 273373 impediu a suíte integral `make test`; não foi interrompido.
- Limites: sem cena online visual, servidor público/Internet, reconexão durante partida, identidade persistente, modos mistos ou integração completa do moveset local. GATE-08/GATE-09 seguem abertos.
- Adendo solicitado pelo proprietário: segurança online proporcional ao jogo, mantendo validação autoritativa e controles básicos; sem requisito de hardening empresarial/auditoria independente. Registrado na seção 41 de `PROJECT_SPEC.md` e refletido em `goal`/`NETWORK_SPEC.md`.
- Próxima tarefa: `network.authoritative_arena_client_scene_v1` — criar cena Godot 2D de arena conectada ao `NetworkClient`, com criaturas, controle local, interpolação de snapshots, HUD/resultado, fluxo pela sala e smoke de ponta a ponta. Não declarar GATE-09 até cumprir a matriz integral e validação remota exigida pela especificação.


## Retomada — unidade 0128 concluída

- `network.authoritative_arena_client_scene_v1`: criada cena Godot 2D e rota pelo menu, usando AW v3. Controles: WASD/setas movimento, J light, K heavy, L special, Shift dash, Space guard. Start é limitado pelo servidor ao host; o cliente interpola snapshots, apresenta ACK/HP/hash/resultado e libera foco da UI ao começar. Rejeição e desconexão são mostradas. Arte usa sprites animais aprovados e cenário desenhado em 2D.
- `make network-arena-smoke GO=... GODOT=...` PASS: Go arena/lobby focados; dois clientes Godot contra server temporário; duas cenas com rejeição do não-host, sprites, inputs ACK e hashes idênticos, aborto; repetição com pacote Linux iniciado automaticamente. Pacotes Linux/Windows atualizados. `main_menu_smoke`, protocolo e exploração passaram; captura OpenGL 1280×720 revisada.
- Lote paralelo `audio.mosslight_ambience_loop_v1` também concluído: 12 s determinísticos, manifesto, seleção na exploração e limpeza ao sair. Validador, compilação Python e runtime windowed/Xvfb passaram. Hashes/logs em `.agent/evidence/audio-gap-batch-*` e `.agent/evidence/audio-ambience-*`. A tarefa pai `audio.full_catalog_v1` não está completa.
- Quatro adendos operacionais foram preservados em `.agent/OPERATING_ADDENDUM_I.md` até `IV.md`; a síntese está em `.agent/OPERATING_ADDENDUM.md` e vinculada em `AGENTS.md`. A execução paralela deste checkpoint usou visual, smoke/rota e lote de áudio em arquivos delimitados; não há medição comparativa para afirmar ganho percentual.
- Limites: loopback apenas, sem cena online remota, reconexão em andamento, matchmaking, bots, equipes online, espectadores ou replay; GATE-09 segue aberto. GATE-08 e GATE-15 também abertos. PID 273373 permanece ativo, logo `make test` integral foi adiado sem encerrar o processo.
- Próxima tarefa: retomar `arena.multifighter_modes` (GATE-08) como caminho crítico da arena; o auditável GATE-09 seguirá com hospedagem remota e requisitos restantes da seção 36 depois.


## Retomada — unidade 0129 concluída

- Fluxo local ampliado para 1v1/2v2/3v3/4v4: P1 e P2 controlam os primários; IA determinística preenche os outros slots.
- `team_arena_smoke` passou em `.agent/evidence/local-mixed-player-bot-teams-3v3-4v4-smoke-v2.txt`; replay repetido 3v3/4v4 e SHA-256 por tick passou em `.agent/evidence/local-mixed-player-bot-teams-3v3-4v4-determinism-v3.txt`.
- O ciclo local atual termina em 4v4; ao avançar a partir dele, retorna à arena padrão 1v1. Não há seleção arbitrária de slots nem P3/P4 humano. Isso não conclui a seção 14 nem aprova GATE-08.
- PID preexistente 273373 ainda executa `rpg_battle_balance_smoke.gd`; preservar e adiar `make test` integral.
- Próxima ação: continuar a auditoria incremental de `PROJECT_SPEC.md` seção 14 e selecionar a próxima lacuna funcional do caminho da arena. GATE-08/09/15 continuam abertos.


## Retomada — unidade 0130 concluída

- Casual/Free agora carregam inventário persistido e aplicam os modifiers dos charms sem projeção normalizada Competitiva; Casual escolhe rival por experiência, banda de raridade, poder e ID. O perfil real do rival local acompanha progressão/equipamento. Hash, HUD e aviso Free cobrem o loadout.
- Evidência: `.agent/evidence/arena-casual-free-equipment-v1.md`; checkpoint `.agent/checkpoints/0130-arena-casual-free-equipment.md`.
- Smokes finais PASS: ruleset, replay determinístico, arena, loadout Competitivo, inventário, validador de conteúdo, JSON e `git diff --check`.
- Limites: apenas uma combinação de charm validada; balanceamento por matriz/loadout segue pendente. PID 273373 permanece ativo; não iniciar `make test` integral até que termine.
- Próxima ação: continuar `arena.competitive_casual_free_modes` com validação representativa de equilíbrio entre faixas e itens; manter `arena.multifighter_modes`, GATE-08, GATE-09 e áudio integral abertos.

## Retomada — unidade 0131 concluída

- Runner `tools/run_arena_pve_balance_matrix.gd` + analisador `tools/analyze_arena_pve_balance.py`; alvo `make benchmark-arena-pve-balance`.
- 1.512 partidas Casual/Free AI-only, três níveis, seis pares de espécies, todos os seis charms contra slot vazio, três pares de estilo, dois lados espelhados; 0 timeouts, 174,84 s. Smoke curto repetido com digest idêntico. Ver `.agent/evidence/arena-pve-balance-matrix-v1.md`.
- Vermelho venceu 948/1512 (62,7%), consistente com AI lab 100k. Auditar orientação/estado antes de quaisquer ajustes de combate; resultados de IA não comprovam equilíbrio humano.
- 208/756 pares espelhados mantiveram o mesmo lado vencedor, variando por estilos. Há métodos distintos nos caminhos de decisão/movimento de IA azul e vermelha. Próxima unidade: trace pareado com observações iniciais idênticas e localizar a primeira divergência antes de modificar combate.
- `arena.competitive_casual_free_modes` segue em progresso; GATE-08 aberto. PID 273373 ainda executa `rpg_battle_balance_smoke.gd`; preservar e adiar `make test` integral.
- Próxima ação: construir/usar um trace de replay espelhado para comparar a primeira divergência dos caminhos AI azul/vermelha. Preservar o caminho arena e só rodar regressão ampla após o processo antigo terminar.

## Retomada — unidade 0132 concluída

- O trace AI espelhado aceita espécie/estilo/ruleset/nível/equipamento/seed. Corrigidos o agendamento de ataque AI-only vermelho, movimento durante ataque e ordem de impacto simultâneo por ID estável; alcance de follow-up de combo é compartilhado.
- Smokes focados v2 de AI-only, determinismo, ruleset, loadout Competitivo e arena passaram. Trace Casual Ember Fox/River Otter, nível 31, Ember Seed contra vazio, aggressive/defensive: início canônico equivalente; primeira diferença de hitstun no tick 46 (`.agent/evidence/arena-pve-mirror-trace-casual-v5.json`). Causa completa permanece aberta.
- Matriz v2 completa: 1.512 lutas, 0 timeouts, 182,32 s; 800 azul / 712 vermelho, 47,1%. Mesmo lado vencedor em 188/756 pares espelhados (24,9%), contra 208/756 na v1. Não comprova equilíbrio humano/global.
- Preservar PID 273373 e processos preexistentes; `make test` integral segue adiado. Tarefa Casual/Free, GATE-08 e demais gates seguem abertos.
- Próxima ação: prosseguir aceitação integral da arena e investigar diferenças restantes em hitstun/traços; não repetir a matriz completa sem alteração relevante.

## Retomada — unidade 0133 concluída

- Causa de hitstun assimétrico localizada: só o caminho azul multiplicava hitstun da combo pelo fator de dano do golpe. Aplicada paridade no caminho vermelho; tracer agora inclui a escala de ataque.
- Trace Casual v6 preserva estado inicial canônico, confirma hitstun igual e localiza a primeira diferença residual em posição no tick 80. Ainda não há simetria total.
- Quatro smokes focados passaram. Matriz v3: 1.512/1.512, zero timeouts, 178,90 s; azul 804 / vermelho 708 (46,8% vermelho), 156/756 pares espelhados com vencedor no mesmo lado. Análises v1-v3 foram regeneradas após correção direcional do analisador.
- `arena.competitive_casual_free_modes` continua em progresso; GATE-08 aberto. Preservar PID 273373 e adiar `make test` integral até encerramento.
- Próxima ação: investigar divergência residual de posição no tick 80 e continuar aceitação integral da arena e caminho crítico do Goal.

## Retomada — unidade 0134 concluída

- Experimento de recuperação/reset AI-only foi revertido após falha do critério de dano bilateral. O gameplay foi restaurado ao SHA de `scripts/arena.gd` da matriz v3; instrumentação de trace não muda jogo.
- Matriz v3 continua válida. Smoke de baseline da unidade 0133 mede ambos os lados; falha exploratória fica preservada separadamente.
- Próxima ação: retomar aceitação integral da arena; investigar divergências restantes com hipótese pontual e regressão curta antes de alterações que afetem a matriz.

## Retomada — unidade 0135 em andamento

- PID 396187 executa `tools/run_ai_combat_benchmark.py --target-matches 100000 --manifest .agent/evidence/ai-combat-benchmark-100k-v2-progress.json`; Godot filho PID 396188; sessão de ferramenta 65285.
- Primeiro seed 2026: 432 partidas concluídas em 57,3 s. Consulte manifesto v2 antes de retomar; processo pode ter avançado/terminado.
- Este benchmark substitui o uso da evidência v1 para código atual, mas não altera nem apaga v1. Não modificar `scripts/arena.gd`, `tools/run_ai_style_matrix.gd`, `scripts/combat_agent.gd`, `scripts/competitive_capacity.gd` ou os arquivos `content/` hashados durante a execução.
- GATE-07 permanece aberto até relatório integral e revisão de anomalias. GATE-08 também segue aberto.

## Retomada — checkpoint 0136; benchmark 0135 ativo

- Correção concluída: `scripts/main_menu.gd` mostra os quinze destinos em duas colunas. `tests/main_menu_smoke.gd` valida colunas e containment de cada botão. Smoke e captura real OpenGL passaram; a captura atual foi inspecionada. Evidência `.agent/evidence/main-menu-grid-smoke-v1.txt`, `.agent/evidence/main-menu-grid-capture-gui-v1.txt`, `.agent/evidence/main-menu-1280x720.png`. O headless não fornece textura da janela e não foi usado para avaliar visual.
- O menu completo segue in progress: o layout não implementa destinos/serviços restantes (incluindo servidores comunitários).
- O benchmark atual já avançou além do estado registrado abaixo. Primeiro consulte o manifesto; no último poll, nove lotes/3.888 jogos foram concluídos, 0 timeouts, 57–60 s por lote. Estimativa simples de restante ~3h39. Processos não foram interrompidos.
- Não altere arquivos hashados do benchmark; valide os hashes do manifesto antes de reutilizar qualquer resultado. `make test` integral segue adiado pelo processo preexistente PID 273373.
- A varredura parcial em 4.752/100k mostrou lado agregado quase simétrico, com sinais de classe/elemento sujeitos a confusão e comparações múltiplas. Consulte `.agent/reports/ai-combat-benchmark-v2-interim-anomaly-scan.md`; não ajuste balanceamento até análise completa e reprodução.

## Retomada — checkpoint 0137; benchmark v2 recuperando

- A folha original de mordida Ember Fox está importada e ligada por `scripts/arena_attack_visuals.gd` como apresentação apenas. O smoke e a captura OpenGL passaram, o alfa é verdadeiro e o hash de simulação não muda. Evidências e limites no checkpoint `.agent/checkpoints/0137-ember-fox-bite-animation.md`.
- Não editar `scripts/arena.gd` nem entradas hashadas da coleta. O seed 2045 falhou quando o novo PNG ainda não tinha import sidecar; após a importação oficial, o mesmo seed foi retomado e passou (8.640 matches no manifesto). A execução completa foi reiniciada sem reset para o próximo seed.
- Após a confirmação do lote 2045, continuar o manifesto v2. A etapa analítica final deve revisar sinais de classe/elemento do corte parcial; nenhuma calibração antes de reproduzir os outliers.

## Retomada — checkpoint 0138; ataques do elenco inicial

- As quatro criaturas-base têm agora ataques ilustrados específicos de espécie através do adaptador. Evidências de smoke, validador e OpenGL estão listadas no checkpoint 0138. Não declarar a arena visual completa: especiais, outros estados/arquétipos e qualidade integral permanecem pendentes.
- O benchmark 100k continua rodando sobre o manifesto v2. Consulte `.agent/evidence/ai-combat-benchmark-100k-v2-progress.json` e o PID atual registrado em `.agent/state.json`; não altere suas entradas hashadas. Gate de balanceamento continua aberto.


## Estado operacional — checkpoint 0138

Benchmark AI v2 continua ativo no manifesto `.agent/evidence/ai-combat-benchmark-100k-v2-progress.json`: 12,960/100.000, 30 lotes. Média observada 59.66s/lote; projeção linear ~3.34h. Retomar do manifesto sem reiniciar nem alterar entradas hashadas; analisar estratos somente com coleta final. O processo Godot preexistente PID 273373 e demais smokes longos foram preservados.


## Retomada — unidade 0139

O cliente aceita endpoint de arena `wss://` remoto e só permite `ws://` em loopback. Política e regressão local/empacotada passaram; evidência `.agent/evidence/network-arena-remote-endpoint-v1.md`. Nenhum endpoint remoto real foi testado, o servidor permanece loopback e GATE-09 segue aberto. Próxima ação global permanece benchmark AI v2 resumível e, em paralelo, completar os requisitos restantes da arena sem tocar nos inputs hashados durante a coleta.


## Estado do benchmark v2 — seed 2056

Runner não está ativo. Manifesto preserva 12.960/100.000 em 30 lotes; seed 2056 excedeu guardas de 180 s e 600 s sem relatório. Não repetir a mesma execução sem instrumentação temporária de progresso; hashes do combate/content continuam iguais. Evidência `.agent/evidence/ai-combat-benchmark-v2-seed-2056-timeout-v1.md`. Prosseguir com trabalho de arena independente enquanto o seed é diagnosticado.


## Retomada — benchmark: falha de progressão no seed 2056

Não repetir a coleta 100k agora. Um confronto adaptive/defensive fica sem hits depois de 7.200 ticks (14.400 não alterou estado); a matriz deixa de contabilizar um bout e a asserção mantém Godot vivo até o timeout. O seed não é aceito. Reproduzir primeira divergência em harness focado, corrigir gameplay e, caso `combat_agent.gd`/`arena.gd` mude, criar novo manifesto para o novo hash. Preserve v2 histórico (12.960 resolvidas). Evidência `.agent/evidence/ai-combat-benchmark-v2-seed-2056-diagnostic-v1.md`.


## Retomada — checkpoint 0141; benchmark atual v4

A oscilação da IA adaptativa perto da parede foi corrigida: quando a fuga está bloqueada durante o ataque do rival, ela mantém posição e pode contra-atacar. O smoke `make ai-adaptive-boundary-smoke` passou nos dois cenários reproduzidos. A matriz diagnóstica para seed 2056 concluiu 432/432, sem timeout; mantém-se GATE-07 aberto.

Manifesto atual: `.agent/evidence/ai-combat-benchmark-100k-v4-progress.json`, hash novo de `scripts/combat_agent.gd`, alvo 100.000. Ao sincronizar o checkpoint multiplayer atual, concluídos os seeds 2026–2080: 23.760/100.000, zero timeout. O seed que travava concluiu oficialmente 432/432 em 62,875 s. O processo segue ativo (PID Python e filho Godot em `.agent/state.json`). Não modificar arquivos hashados nem misturar v2 (12.960 partidas) ou v3 (hash antigo). Checkpoint `.agent/checkpoints/0141-adaptive-retreat-edge-stall.md`.


## Unidade de áudio — cobertura nominal dos cues

Unidade `audio.scene_cue_manifest_coverage_v1` concluída. `python3 tools/validate_audio_catalog.py`, `python3 tests/audio_scene_cue_manifest_smoke.py` e `git diff --check` passaram; 80 WAVs não foram regenerados ou alterados. O manifesto cobre 12 contextos de minigame e Rootback warning/impact com path/hash/formato. Evidência `.agent/evidence/audio-scene-cue-manifest-coverage-v1.txt`. É verificação estrutural; não houve audição nem teste de playback. Prosseguir com o benchmark AI v4 sem alterar os arquivos hashados e manter `audio.full_catalog_v1`/GATE-15 abertos até cobertura e qualidade integral.


## Diretório de servidores comunitários — retomada

Unidade `phase1.community_server_directory_manual_v1` concluída. O menu abre um diretório local, persiste endereços permitidos, permite remoção e leva à arena com o endereço selecionado sem conectar automaticamente. Smokes `community_server_directory_smoke`, `main_menu_smoke` e `scene_flow_smoke` passam. Endpoints remotos não foram contatados; descoberta, matchmaking e GATE-09 continuam pendentes. Checkpoint `.agent/checkpoints/community-server-directory-manual-v1.md`.

O teste de fluxo agora verifica a restauração da ambiência Mosslight após minigame aquático. A primeira falha veio da expectativa obsoleta de áudio vazio; não representava falha do runtime e não foi tratada como aprovação do full suite. Confira o log atual `.agent/logs/scene-flow-smoke.log`.


## Unidade recente — descoberta local de salas públicas

`network.public_room_discovery_v1` concluída: criação segue privada por padrão; toggle Public publica a sala no lobby conectado; Browse lista até 16 salas públicas abertas e permite selecionar/entrar. Go tests, `network_protocol_smoke`, `network_lobby_smoke` com dois clientes e `make network-arena-smoke` passaram, incluindo a cena visual e servidor Linux empacotado. Evidência `.agent/evidence/network-public-room-discovery-v1.txt`. Descoberta é local ao servidor conectado; bind continua loopback. GATE-09 permanece aberto para hosting remoto, matchmaking, reconexão completa, bots, equipes, espectadores, replays e demais critérios.

O benchmark oficial v4 segue em andamento: manifesto `.agent/evidence/ai-combat-benchmark-100k-v4-progress.json`, 28.944/100.000 (67 lotes), zero timeouts, Python PID 411820. Manter hashes das fontes da matriz; atualizar estado a partir do manifesto e nunca misturar v2/v3. O estado anterior de 18.576/43 lotes estava desatualizado e foi corrigido no checkpoint.


## Unidade recente — reconexão de arena ativa

`network.active_arena_reconnect_v1` passou: cada ArenaStart entrega token de 128 bits; ao cair, os ticks pausam por 30 s. Kind 18 restaura o slot original, mantém snapshot/input IDs, rota token e notifica o peer; expiração aborta e invalida o token. A cena habilita Reconnect e retoma após Hello. Go tests de replay/expiração, Godot protocolo/client smoke, cenas online e servidor Linux empacotado passaram. Evidência `.agent/evidence/network-active-match-reconnect-v1.txt`. Somente arena 1v1 em memória; reconexão coop v2/servidor remoto continuam pendentes, GATE-09 permanece aberto.

Benchmark v4 no último sync: 28.944/100.000, 67 lotes, zero timeouts, média 63,084 s/lote (ETA linear estimado ~2,88 h). Runner Python PID 411820 continua ativo; hash das fontes do manifesto confere. Seguir somente no manifesto v4.

## Retomada — reconexão de co-op ativo e benchmark v4

`network.active_coop_reconnect_v1` está concluída nesta unidade: AW v2 agora retoma co-op em andamento na janela de 30 s, preserva estado/input ID e slot, rotaciona token, sincroniza peer e aborta após expiração. Smokes focados de Go, contrato Godot e dois clientes Godot passaram. Uma suíte ampla em paralelo bateu timeout numa prova arena preexistente enquanto o benchmark seguia ativo; não se trata esse run como aprovação integral. Ver `.agent/evidence/network-coop-active-reconnect-v1.txt`.

O runner oficial v4 segue ativo, PID 411820, manifesto `.agent/evidence/ai-combat-benchmark-100k-v4-progress.json`: 34.992/100.000 em 81 lotes, zero timeouts; último lote 65,011 s, média 63,275 s e ~2h39 de ETA linear. Não modificar as fontes hashadas. Próximo caminho de rede: matchmaking/bot fill e demais requisitos da seção 36. GATE-07/08/09 continuam abertos.

## Retomada — matchmaking FIFO e benchmark v4

`network.basic_fifo_matchmaking_v1` está concluída: Quick Match cria uma sala privada entre os dois primeiros jogadores do servidor conectado, com papel de host estável; kind 12 cancela a busca e sessões desconectadas saem da fila. A cena e o servidor iniciam a arena AW v3 existente. Testes Go repetidos, protocolo Godot, E2E de duas cenas, co-op reconnect e servidor Linux empacotado passaram. GATE-09 permanece aberto para bot fill, matchmaking completo/cross-server, equipes, espectadores, replay e hosting remoto. Evidência `.agent/checkpoints/network-basic-fifo-matchmaking-v1.md`.

Runner AI v4 deve ser consultado diretamente no manifesto antes de atualizar a contagem. Não tocar nas fontes hashadas. Ferramenta Go 1.27.4 já existe em `/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin`; use esse caminho explícito, pois não está no PATH.

Checkpoint de benchmark lido nesta retomada: v4 em 38,880/100.000, 90 lotes, zero timeout, seed final 2115, média 63.312s/lote, ETA linear ~2h29m; PID 411820 ativo. Usar Go 1.27.4 pelo caminho local absoluto documentado (não repetir download). Próxima lacuna de rede: bot fill, depois times/espectadores/replay e hosting; GATE-09 aberto.

## Unidade recente — bot fill no matchmaking

`network.arena_matchmaking_bot_fill_v1` concluída: após 15 s sem par, a cabeça da fila recebe sala privada 1v1; o servidor inicia AW v3 e controla `moss_badger` pelo caminho normal de inputs autoritativos. Go focado/repetido, E2E de duas cenas, pacotes Linux e Windows (Windows só cross-compile) e smoke do servidor Linux empacotado passaram. A IA é heurística e não balanceada; times, espectadores, replay online, cross-server e hosting remoto seguem pendentes. GATE-09 permanece IN_PROGRESS. Evidência `.agent/checkpoints/network-arena-bot-fill-v1.md`.

O benchmark oficial v4 continua rodando no PID 411820. Última leitura após esta unidade: 43,200/100.000, 100 lotes, seed 2125, zero timeouts; média observada 63.311 s/lote e ETA linear ~2h18m. Hashes das 11 fontes do manifesto conferem; não as editar. Use Go 1.27.4 em `/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin`. Próxima lacuna de rede: equipes/espectadores/replay e hosting remoto; GATE-09 segue aberto.


## Unidade recente — espectadores em arenas ativas

`network.live_arena_spectators_v1` implementa Watch por ID em partida AW v3 ativa: até seis clientes recebem snapshot inicial/ao vivo, aviso de pausa e resultado terminal; não ocupam slots, não controlam fighters e não interrompem a partida ao sair. A cena Godot mostra os dois animais e bloqueia comandos. Testes Go repetidos 10× e E2E de três cenas passaram; protocolo Godot, pacote Linux/Windows (Windows apenas cross-compile), ciclo de vida do servidor Linux e smokes de arena empacotada passaram. Replay após a partida, times, cross-server e hosting remoto seguem abertos; GATE-09 permanece IN_PROGRESS. Checkpoint `.agent/checkpoints/network-live-arena-spectators-v1.md`.

Retomada contínua: preservar o runner oficial `arena.combat_lab.current_source_100k_v4` e conferir manifesto/hash antes de cada checkpoint. A próxima lacuna multiplayer é replay online; depois, equipes e hospedagem remota. Goal 1.0 permanece ativo.

Checkpoint do benchmark após a unidade de espectadores: v4 em 47,952/100.000, 111 lotes, seed 2136, zero timeouts; média 63.340s e ETA linear ~2h07m. PID 411820 ativo e hashes das entradas conferem.

## Histórico — retomada do replay online antes do E2E Godot (superado)

Incremento `network.online_arena_replay_v1`: teste wire real do lobby em Go, schema Godot e playback/seek/export Godot passaram. Corrigi entrega duplicada do resultado terminal e validação de tipos/resultado do manifesto. `network-arena-smoke` reconstruiu Linux/Windows e passou Go/Godot; o primeiro reconnect E2E revelou colisão de kind AW v1/v3, corrigida e confirmada no rerun. Falta E2E download usando `NetworkClient` Godot. Replay só está em memória enquanto a sala vive, AW v3 1v1. Evidências `.agent/checkpoints/network-online-arena-replay-v1.md` e `.agent/evidence/network-online-arena-replay-v1.txt`.

Benchmark oficial v4 permanece ativo: conferir manifesto antes de avançar qualquer contagem; último sync 58.752/100.000 (136 lotes, seed 2161), zero timeouts até o manifesto consultado. Hashes das entradas oficiais conferem e devem permanecer congelados. CPU é o gargalo: lote Godot serial consome ~um núcleo, sem ganho medido por alteração operacional. Próxima ação imediata: implementar e rodar E2E que baixe replay real pelo NetworkClient Godot; depois times online e hosting remoto. Seguir benchmark e manter GATE-07/08/09 abertos.


## Retomada — replay Godot e hosting documentado

`network.online_arena_replay_v1` agora está concluída: `make network-replay-smoke` passa; inclui `network_replay_download_smoke.gd` com dois NetworkClient Godot, matchmaking/sala, combate até terminal, páginas WebSocket reais, verificação de hashes e export JSON. `network-arena-smoke` também passou após corrigir validação por par (versão, kind) AW v1/v3. Checkpoint/evidência: `.agent/checkpoints/network-online-arena-replay-v1.md`, `.agent/evidence/network-online-arena-replay-v1.txt`.

`network.community_hosting_guide_v1` documenta host Linux/Windows atrás de proxy TLS, e `local-lobby-server-smoke` passou no Linux empacotado. Guia em `NETWORK_HOSTING.md`; remoto não foi implantado/testado, GATE-09 aberto. Próxima lacuna multiplayer de produto: primeira arena online em equipes (2v2) no servidor autoritativo; depois validar hosting remoto quando ambiente apropriado estiver disponível.

## Retomada — simulação de equipe online v1

- Concluída subunidade `network.team_arena_sim_v1`: regras Go aditivas `arena-team-authority-v1`, quatro participantes, slot fixo por sessão, times 0–1/2–3, sequência de input, alvo determinístico, KO/timeout por equipe e replay/hash. AW v3 1v1 preservado.
- `go test -count=1 ./internal/simulation/arena` PASS; `.agent/logs/network-team-arena-sim-go-test-v1.log`. A tentativa inicial de replay sobre estado de teste mutado foi isolada; replay canônico e KO têm provas separadas.
- Benchmark v4 continua ativo; no último sync: 64.800/100.000, 150 lotes, seed 2175. Entradas congeladas conferem com hashes. Próximo: novo contrato/versionamento e integração de quatro sessões no lobby, depois cliente Godot/E2E real; GATE-09 segue aberto.

## Retomada — envelope de equipe AW v4

- AW v4 Go envelope reservou kinds 20–26; limites, round-trip e colisões versão-kind passaram em `network-team-arena-contract-go-test-v1.log`. `NETWORK_SPEC.md` documenta reserva sem sugerir payload ou cliente existente.
- Godot ainda não decodifica AW v4. Próximo: schemas/validators GDScript e então integração de quatro participantes no lobby, mantendo AW v3. Benchmark v4 permanece ativo com hashes congelados; consulte o manifesto antes de atualizar contagem.

## Retomada — contrato Godot de equipes

- `NetworkProtocol`/`NetworkClient` agora suportam framing e validação de payload AW v4; `network-protocol-smoke` PASS. APIs clientes de start/input/reconnect estão tipadas, mas sem rota no lobby Go.
- Próximo caminho crítico: integrar sala com quatro sessões, ownership fixo, tick/input/snapshot/resultados v4, preservando v3. A seguir cobrir reconnect/spectators/replay e E2E real com quatro clientes. GATE-09 aberto.


## Retomada — após integração online AW v4 2v2

- Slice `network.online_team_arena_v1` completo: quatro sessões, slots estáveis, snapshots compactos, retomada, espectador e resultado verificado; conferir `.agent/checkpoints/network-online-team-arena-v1.md`. GATE-09 permanece aberto (sem hosting remoto e sem replay de equipe transferível).
- Próximo caminho de trabalho permanece o benchmark `arena.combat_lab.current_source_100k_v4` em andamento: runner Python PID 411820, última contagem confirmada no manifesto 75.168/100.000, 174 lotes, seed 2199. Revalidar processo, manifesto e hashes antes de qualquer retomada/alteração; entradas do benchmark devem permanecer congeladas. Depois seguir caminho crítico de arena vertical slice/GATE-08 e tarefas independentes conforme `.agent/dependencies.json`.


## Retomada — especiais animados da arena

- Unidade `arena.authored_special_attack_animation_roster_v1` concluída para as quatro espécies-base; confira `.agent/checkpoints/0142-authored-special-attack-roster.md`. As strips são apresentacionais e não alteram `scripts/arena.gd` nem as regras congeladas do benchmark. Capturas e smoke estão em `.agent/evidence/arena-authored-special-attack-roster-v1.txt`.
- O benchmark `arena.combat_lab.current_source_100k_v4` continua ativo; confirmar PID, manifesto, hashes e contagem diretamente antes de qualquer ação. Em seguida avançar `arena.vertical_slice` e GATE-08. Nenhum gate foi aprovado por esta unidade.


## Retomada — hit reactions autorais das espécies-base

- Unidade `arena.authored_hit_reactions_roster_v1` concluída e evidenciada em `.agent/checkpoints/0143-authored-hit-reactions-roster.md`: quatro animais têm strip 4×1 próprio para recoil/recuperação; smokes de hit, especial e ataque passam, quatro capturas foram revistas e `validate_assets.py` confirmou 16 tiras runtime-integradas. Isso não fecha os gates globais.
- Benchmark `arena.combat_lab.current_source_100k_v4`: 80.352/100.000 válidas em 186 lotes, zero timeouts. O seed 2212 não foi aceito: Godot completou 432 jogos mas falhou em seguida por preload de PNGs antes do import headless. Rodar import, verificar os mesmos 11 hashes congelados e retomar pelo manifesto `.agent/evidence/ai-combat-benchmark-100k-v4-progress.json`, preservando seeds 2026–2211. Não modificar scripts/regras/conteúdo hashados.
- Próxima lacuna após retomada do benchmark: continuar `arena.vertical_slice` e a cobertura visual/estados da seção 12 do `PROJECT_SPEC.md`; manter GATE-02/03/08 abertos até evidência integral.

Atualização da retomada do benchmark v4: o import foi concluído e os 11 hashes conferidos. Seed 2212 passou no mesmo manifesto (432/432); seed 2213 passou em 64,842 s. Estado: 81.216/100.000, 188 lotes, zero timeouts. Runner contínuo ativo; consultar manifesto antes de retomar ou alterar qualquer fonte.
Último monitoramento: seed 2214 completou; manifesto v4 marca 81.648/100.000, 189 lotes, zero timeouts. Processo Python PID 468512 continua ativo (Godot por lote muda de PID); usar contagem e seed do manifesto como fonte de verdade.


## Retomada — Settings no menu principal

- `phase1.main_menu_sound_controls_settings_v1` concluída como integração de som e controles: smoke principal passou, as 17 ações aparecem, Escape cancela remapeamento, e capturas OpenGL da entrada/hub/rolagem foram revisadas em `.agent/checkpoints/0144-main-menu-settings-controls.md`. Configuração persistida do usuário não foi resetada. Acessibilidade global e demais páginas seção 34 seguem pendentes.
- Benchmark v4 no último sync: 82.944/100.000, 192 lotes, zero timeout, seed 2217. Processo Python PID 468512 segue ativo. As 11 entradas hashadas conferiram após import; consultar sempre o manifesto para contagem atual. Próxima continuidade: manter benchmark, então completar relatório 100k e seguir a cobertura visual de `arena.vertical_slice` sem reduzir escopo.
A execução anterior do benchmark terminou com SIGTERM após registrar seed 2217. Não foi descartado dado: o manifesto segue 82.944/100.000, 192 lotes íntegros e zero timeout. Rehash dos 11 inputs passou e o runner foi reiniciado com o mesmo manifesto; nova sessão iniciada em 2026-12-05, seed esperado 2218. Confirmar PID e manifesto na próxima retomada.


## Retomada — contact sheet de animações do roster-base

- `quality.animation_roster_contact_sheet_v1` concluída; `make animation-contact-sheet` repetido gerou hash idêntico em duas execuções. Contact sheet 4×4 e manifesto dos 16 hashes em `.agent/evidence/animation-roster-contact-sheet-v1.png/json`; inspeção panorâmica revisada. Não cobre todo o roster nem todos os estados da seção 12.
- Benchmark v4 havia concluído seed 2218 na última leitura (83.376/100.000, 193 lotes, zero timeout), com processo ainda ativo no handle 95644; conferir o manifesto `.agent/evidence/ai-combat-benchmark-100k-v4-progress.json` e PID antes de atualizar estado ou retomar. As 11 entradas congeladas permanecem imutáveis.
A sessão retomada recebeu SIGTERM após os seeds 2219–2220. Manifesto continua íntegro: 84.240/100.000, 195 lotes completos, zero timeout. Revalidei os 11 hashes congelados. Retomar mesmo arquivo em invocações limitadas a um lote, começando pelo seed 2221; cada lote concluído é salvo atomicamente.
Lotes 2221–2223 foram salvos no manifesto, elevando v4 para 85.536/100.000, zero timeout. Execução agora usa um loop de três invocações `--batch-limit 1` (cada lote é processo curto e manifesto persistente) para contornar SIGTERM em sessão longa. Rodada atual ativa; consultar PID e manifesto.
Última rodada curta encerrou normalmente nos seeds 2224–2226; estado validado do manifesto 86.832/100.000, 201 lotes, zero timeout. Runner de 3 lotes ativo desde seed 2227 (handle 10494, conferir PID vivo).
Rodada seguinte completou seeds 2227–2229, total 88.128/100.000, 204 lotes e zero timeouts. Runner bounded ativo desde seed 2230 (handle 86002; validar PID/manifeste). Contato-sheet segue byte-reprodutível; script agora inclui apenas entradas marcadas runtime-integrated e hash da proveniência canônica no sidecar.
Última rodada completou 2230–2232; manifesto em 89.424/100.000, 207 lotes completos, zero timeout. Nova rodada de até três lotes ativa no seed 2233 (handle 66624); usar manifesto como verdade.
Após o último checkpoint, seed 2233 foi salvo; v4 está em 89.856/100.000 (208 lotes, zero timeout), seed 2234 em execução. PIDs atualizados pela inspeção direta: runner Python 473457, Godot 473458, loop parent 473082 (handle 66624).
Lotes 2233–2235 foram persistidos; manifesto v4 agora 90.720/100.000, 210 lotes completos, zero timeouts. Nova rodada curta ativa no seed 2236, handle 55582.
Benchmark v4: seeds 2236–2238 persistidos, 92.016/100.000, 213 lotes completos e zero timeout. Runner de três lotes ativo desde seed 2239 (handle 59140; confirmar PIDs/manifesto ao retomar).
Benchmark v4 após seeds 2239–2241: 93.312/100.000, 216 lotes íntegros, zero timeout. Runner de três invocações curtas ativo desde o seed 2242; sessão 55243.
Manifesto AI benchmark v4 em 94.608/100.000, 219 lotes completos, zero timeout; seeds 2242–2244 recém-persistidos. Runner bounded ativo desde seed 2245 (handle 38471).
Benchmark v4: 95.904/100.000, 222 lotes completos, zero timeout; seeds 2245–2247 persistidos. Dez lotes ainda são necessários para atingir >=100k. Runner bounded ativo a partir do seed 2248 (handle 52203).
V4 em 97.200/100.000, 225 lotes completos, zero timeout; seeds 2248–2250 persistidos. Restam sete lotes para >=100k. Nova rodada curta ativa desde seed 2251, handle 34001.
Benchmark v4 em 98.496/100.000, 228 lotes íntegros e zero timeout; seeds 2251–2253 persistidos. Quatro lotes restantes para cruzar o mínimo; runner ativo a partir do seed 2254 (handle 79966).
Benchmark v4 em 99.792/100.000, 231 lotes válidos, zero timeout; último lote concluído seed 2256. Um lote de 432 resolve o limiar (100.224). Execução final ativa no seed 2257, sessão 77844; confirmar saída e manifesto antes de gerar relatório final.


## 2026-12-05 — Benchmark AI-only v4, análise concluída

- Coleta oficial: 100.224/100.000 partidas completas, 232 seeds contíguas (2026–2257), 66.816 duelos, 33.408 partidas de equipe e zero timeouts. Os 11 SHA-256 congelados conferem com o manifesto.
- Repeti o seed 2257: 432/432 e SHA-256 idêntico ao batch oficial (`3d3263fad4428a42c0de667f7a4c3d96fd83496e09ea2b2170f9d92b7e3f0d9a`). `make analyze-combat-100k-v4` gera o relatório a partir do manifesto e falha em caso de coleta incompleta ou hash divergente.
- Observabilidade: 14,755.625 s de execução Godot acumulada nos batches (média 63.602 s/batch; não inclui intervalos entre processos). Execução serial recuperável foi mantida; não há comparação A/B para alegar benefício de paralelização. O relatório agora automatiza a agregação; economia não mensurada.
- Global Blue 50,12% (IC95% Wilson 49,81–50,43); modo equipe Blue 16.053 × Red 17.355. Há 2 classes, 6 elementos, 14 fusões de classe e 14 fusões elementais fora da faixa inicial pela regra nominal; estilos têm amplitude forte. Ver `.agent/reports/ai-combat-benchmark-100k-v4.md`.
- `failed_seed=2212` e `failure_tail` preservam erro transitório de loader PNG, mas o seed 2212 aparece completo e a coleta terminou; isso é histórico, não partida contabilizada como falha final.
- Fechada apenas a unidade de coleta/relatório. Revisão causal/calibração, testes contra jogadores humanos e GATE-07 permanecem abertos; nenhuma aprovação global. Próxima unidade: decompor anomalias da arena e continuar o vertical slice. Checkpoint `.agent/checkpoints/0146-ai-combat-benchmark-v4-analysis.md`.


## 2026-12-05 — Perfis animais de guarda e esquiva

- A camada visual da arena agora distingue guarda/esquiva de Ember Fox, Moss Badger, River Otter e Amber Beetle por compressão, apoio, alongamento e inclinação, sem alterar combate ou hitboxes.
- `make arena-guard-dodge-visual-smoke` passou em ambos os lados e comprovou pose distinta por espécie com hash de simulação invariável. `make capture-guard-dodge-visuals` gerou oito capturas OpenGL 1280×720, inspecionadas visualmente.
- A seção 12 permanece incompleta em muitos estados; GATE-02/03/08 e a arena vertical slice continuam abertos. Evidência `.agent/checkpoints/0147-species-guard-dodge-poses.md`.


## 2026-12-05 — Ataque pesado visual por espécie

- A arena agora apresenta antecipação, avanço no impacto e recuperação específicos por espécie para ataques pesados das quatro criaturas-base; diferencia visualmente ataques leves e pesados nos dois lados. Reutiliza as tiras de ataque básico autorais com transformações paramétricas, ainda sem strips próprios de ataque pesado.
- Smoke focado confirmou quatro espécies, ambos os lados e hash de simulação invariável. Quatro capturas OpenGL 1280×720 foram revisadas. `.agent/checkpoints/0148-species-heavy-attack-poses.md`.
- Persistem lacunas na seção 12 e na aceitação completa audiovisual/fluxo da arena; GATE-02/03/08 continuam abertos.


## 2026-12-05 — Estados aéreos paramétricos por espécie

- Salto, queda e aterrissagem agora variam por anatomia nas quatro criaturas-base para o lutador controlado. A altura de teste respeita a trajetória física (pico aproximado 66 px); 12 capturas 1280×720 foram revistas sem cortes.
- Smoke focal e regressão de ataque pesado, guarda/esquiva, ataque básico, especial e hit reactions passaram; todos os estados mantêm o hash de simulação. Evidência `.agent/checkpoints/0149-species-airborne-poses.md`.
- O rival ainda não tem ação de salto, os estados não têm strips dedicados e natação/voo permanecem pendentes. GATE-02/03/08 seguem abertos.


## 2026-12-05 — Build local de PC de depuração

- Adicionado preset Linux/X11 x86_64 e os alvos `make export-linux-debug` / `make smoke-linux-debug`. Build local `build/anima-wilds-linux-debug.x86_64` (101.575.856 bytes; SHA-256 `5951cb5e6d4af8e0cebb634694e62cdb2eafb2f7fa3054dd62542afdcd670160`) abre o menu e roda 120 frames em runtime headless e OpenGL/Xvfb; ambos exit 0.
- Esta é uma versão compilável/testável para o marco solicitado pelo proprietário, não um release nem a versão 1.0. Sem distribuição externa. A especificação integral permanece; o Goal foi pausado após registrar esta evidência. Ver `.agent/checkpoints/0150-local-linux-debug-build.md`.
