# Retomada — Goal único Anima Wilds 1.0

## Estado

- Goal nativo `01a23e5c-67fe-7a61-b23f-4db0c543bf17` permanece ativo.
- Escopo integral e requisitos: `PROJECT_SPEC.md` (SHA-256 `a8b8f1972bd850f7b267b602f464a83dbe839c297c5f7f75d656b440d59b0420`). Não declarar gates globais sem evidência.
- Tarefa atual: `arena.competitive_casual_free_modes`; checkpoint mais recente: `0130-arena-casual-free-equipment.md`. Unidades locais 0123, 0124 e 0129 cobrem P1/P2 com IA até 4v4. Unidade 0130 conecta inventário à faixa de raridade, matching e efeitos não normalizados nos rulesets Casual/Free; o balanceamento abrangente desses rulesets ainda falta. `arena.multifighter_modes` também permanece em progresso, incluindo estados de simulação restantes. GATE-08 segue aberto e a especificação integral não foi reduzida.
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
