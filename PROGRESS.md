# Progresso

## 2026-12-04 — Cenário artístico Mosslight

- Cenário do bosque recebeu placa artística 2D original, reproduzível e integrada à exploração; o portal foi alinhado pela captura OpenGL. Importação, smoke focal e validador de hashes passaram. Evidência `.agent/evidence/exploration-mosslight-1280x720.png`; checkpoint `0052-mosslight-backdrop.md`. A licença de redistribuição continua pendente da definição da licença open source do projeto, sem aprovação de gate global.

## 2026-12-04 — Inventário animal, base persistente v1

- Adicionada uma bolsa local separada do perfil XP, com seis charms animais, compra, venda, recompensa de moeda e equipamento por criatura; a chave de origem torna os prêmios repetidos idempotentes e cópias extras viram moeda. Smoke e validação de catálogos passaram. Evidência `.agent/evidence/equipment-inventory-v1.md`; checkpoint `0053-equipment-inventory-store.md`. A unidade maior de economia PvE permanece em progresso porque falta ligar recompensas, loja/UI e runtime.

## 2026-12-04 — Comerciante Moss Badger, fluxo local v1

- Conectei a bolsa ao texugo comerciante na exploração: presente de amizade único, compra de seis charms, escolha de criatura e equipamento individual persistente. Os smokes de loja, bosque, fluxo entre cenas e inventário passaram; validadores e captura OpenGL 1280×720 também passaram/revisada. Evidência `.agent/evidence/equipment-exploration-shop-v1.md`; checkpoint `0054-equipment-exploration-shop.md`. Os atributos ainda não entram no combate PvE e outras fontes de tokens/UI permanecem pendentes.

## 2026-12-04 — Regras locais de Casual e Free

- Added arenas locais Casual/Free em estado de implementação parcial: seleção determinística por experiência/poder usando nível persistido; crescimento de combate por nível; Free com aviso de confirmação e recompensas locais normais; retorno a Exhibition restaura roster-base.
- Smoke direcionado repetido passou; os hashes Exhibition/Casual/Free permanecem distintos (`8c26224d…`, `0043d95a…`, `81ad0297…`). Um `make test` integral havia passado em checkpoint anterior; a suíte integral ainda não foi repetida após o inventário/loja. Evidência atualizada: `.agent/evidence/arena-rulesets-local-v1.{md,json}`.
- A unidade permanece aberta: inventário e loja persistentes já existem, mas o matcher ainda não consome os equipamentos por criatura e os charms ainda não alteram combate PvE. Sem aprovação de gate; coeficientes de crescimento provisórios. Próxima ação: conectar loadout/equipamento ao runtime, usar estratos reais no matchmaking e expandir o laboratório de balanceamento.

## 2026-12-03

- Goal único nativo criado e ativo.
- Especificação integral copiada para `PROJECT_SPEC.md` (80.307 bytes; SHA-256 `9735540430b82d34cca8588da594d162914739f03b1c25d7393812a7bfa331b6`).
- Confirmado diretório sem código preexistente e sem repositório Git.
- Fase 0 concluída localmente: Git iniciado, documentação persistente, Godot 4.6.1 confirmado e bootstrap 2D importado.
- Primeiro slice funcional de arena implementado; quatro criaturas-base produzidas/derivadas, todas selecionáveis no combate.
- Teste automatizado da arena passou para configuração, seleção das quatro criaturas (Q), aproximação da IA, esquiva, golpe, habilidade especial, resultado e revanche. Um erro de sintaxe durante a implementação foi corrigido antes do último teste aprovado.
- Hit/hurt boxes determinísticas agora verificam direção, alcance e profundidade; a IA usa a mesma regra. A esquiva concede invulnerabilidade breve e acertos mostram flash. `make test` passou cobrindo os casos.
- Máquina de estados visuais adicionada e coberta pelo teste: idle, movimento, ataque, esquiva, hit e nocaute, incluindo retorno a estado ativo na revanche. Os estados atuais transformam um único sprite, ainda sem spritesheets de animação.
- Capturas reais renderizadas em 960×540, 1280×720 e 1920×1080 e inspecionadas; evidências em `.agent/evidence/`.
- O Goal geral continua ativo. GATE-01 ainda exige pipeline de build realmente reproduzível; GATE-02 e os demais permanecem em progresso.
- Catálogos de combate em JSON agora contêm 12 classes, 12 elementos, quatro perfis jogáveis e todas as 66 combinações não ordenadas para cada sistema de fusão; gerador determinístico e validador verificam as matrizes e seus hashes.
- A arena lê os perfis declarativamente. F/G ativam fusões; atributos modificam dano, movimento e recarga, e o golpe elemental executa estados. Teste cobre Magma (queimadura e desequilíbrio) e Névoa (lentidão e empurrão). `make test` passou com importação, arena, ativos e conteúdo.
- Nova captura renderizada do HUD foi inspecionada em `.agent/evidence/arena-content-1280x720.png` (1280×720). A cena atual ainda não cumpre toda a prova de qualidade visual da especificação.
- `arena.combat_content_catalog`, arte de evolução, XP local e a cena-grove estão registrados como subitens concluídos. `arena.vertical_slice` continua em progresso: faltam evolução ramificada, comportamentos distintos e balanceados em toda a matriz, animações por frames e polimento de iluminação/áudio.
- Produzi e integrei as evoluções Cindercrest (raposa) e Bramblefort (texugo), com alpha, fontes/prompt/hashes e normalização determinística 512×512. As formas ficam selecionáveis com V a partir do nível 10; o smoke test valida sprite, nome e bloqueio até atingir nível. Capturas OpenGL inspecionadas: `.agent/evidence/arena-cindercrest-1280x720.png` e `arena-bramblefort-1280x720.png`.
- Teste novamente passou após a integração: import Godot, smoke de arena, validação dos seis sprites de criaturas, dois áudios e pipelines, e validação dos catálogos. Evoluções ramificadas e mudanças de capacidades continuam pendentes.
- A primeira fatia de progressão individual está integrada: partidas ativas concedem XP, vitórias acrescentam bônus, nível sobe até 100, perfil local preserva XP/nível/partidas/vitórias, e a evolução da raposa/texugo fica selecionável a partir do nível 10. Smoke test verifica bloqueio pré-requisito, desbloqueio, salvamento e recarga usando arquivo isolado removido ao final.
- Ajustei a captura para exibir a linha de nível no céu livre, sem cobrir os personagens. Capturas foram refeitas e revisadas depois da mudança.
- `scenes/exploration.tscn` oferece o bosque Mosslight: tiles determinísticos em coordenadas mundiais, câmera seguindo a criatura, troca de elenco compartilhada entre cenas, portal de arena e texugo errante. T alterna entre bosque e arena rápida; Enter abre o portal próximo.
- `exploration_smoke` passou verificando tile repetível, movimento, seleção preservada, proximidade do portal e movimento autônomo do NPC. A captura OpenGL `.agent/evidence/exploration-mosslight-1280x720.png` foi inspecionada; o cenário ainda é protótipo, sem biomas, streaming ou persistência ambiental.
- O último `make test` passou com os três smoke tests (`arena`, `exploration`, `scene_flow`), importação Godot, validação de arte/proveniência e matrizes 66+66 de fusão. O fluxo arena → bosque → arena preserva a criatura selecionada.
- As 12 classes receberam mecânicas especiais únicas, consumidas pelo combate e herdadas em pares pela fusão: proteção, marca, cura, controle, alcance, esquiva, impulso e demais assinaturas do catálogo. `class_mechanics_smoke` confere os efeitos e a interação de alcance Elementalista+Atirador. O `make test` completo passou após a integração. Os valores ainda não estão balanceados e as matrizes completas de fusão continuam pendentes.
- Criei e integrei a primeira animação desenhada por quadros: tira RGBA de respiração ociosa da raposa, com quatro quadros e procedência/prompt/hash registrados. A arena usa o ciclo em idle, volta ao primeiro quadro durante ataque/esquiva/dano e mantém a forma evoluída sem recorte da tira. `arena_smoke` percorre os quatro quadros e verifica o loop. `make test` passou integralmente; captura real OpenGL 1280×720 inspecionada em `.agent/evidence/arena-fox-idle-1280x720.png` (SHA-256 `5ec78232245a51904f96e675262fcbeec8b350c784c6fd8d856b0fd73e985f13`).
- Estendi a animação Idle ao texugo Brambleback com arte própria e escala de enquadramento maior para sua silhueta larga; a raposa continua no primeiro plano. `arena_smoke` agora verifica a folha do texugo, seleção do terceiro frame ocioso e fallback single-frame de lontra e besouro. `make test` passou integralmente. A captura OpenGL de ambas as espécies foi inspecionada em `.agent/evidence/arena-dual-species-animation-1280x720.png` (SHA-256 `72cb1b6ff4f6eadd5b234363bf9c725305fdde8f49d1851235b5508eb7dcb0da`).
- Completei o loop Idle para lontra e besouro, com formas distintas e escala própria por espécie; todo o elenco-base agora usa quatro quadros durante repouso. Smoke, hash/alpha/dimensões/proveniência e `make test` passaram. Executei Godot/OpenGL e capturei cada criatura em 1280×720; revisei as quatro imagens para verificar proporção, legibilidade e aderência à silhueta-base. Evidências e hashes estão em `.agent/evidence/arena-smoke-test.md`.
- Acrescentei perfil procedural Move individual para as quatro espécies (ritmo, balanço, compressão e inclinação). O smoke test comprova quatro resultados diferentes; rodei OpenGL e inspecionei capturas MOVE individuais em 1280×720. Raposa, texugo, lontra e besouro preservam formas distintas e legíveis; a animação continua limitada a transforms, sem ciclos desenhados por frames. `make test` passou.
- Golpes básicos e esquiva ganharam fases temporizadas e perfis por espécie: antecipação → impacto → recuperação; carga → burst → assentamento. A IA também só causa dano no impacto. Recuo de hit é amortecido. `make test` passou (arena, classes, exploração, fluxo de cenas, validadores de arte e conteúdo). Seis capturas OpenGL 1280×720 foram revisadas; antecipação/impacto/recuperação, carga/burst e hit estão em `.agent/evidence/arena-fox-*-1280x720.png`. São transforms procedurais, e especiais ainda não usam essa sequência.
- A arena agora tem ataque pesado e guarda direcional. `arena_smoke` passou para dano/alcance maiores após a antecipação pesada e bloqueio parcial apenas no lado protegido. Capturas OpenGL 1280×720 de impacto pesado e guarda foram inspecionadas. `make test` passou integralmente.
- Adicionei golpes direcionais de pista com W/↑+Espaço e S/↓+Espaço; funcionam também com o golpe pesado. Hitboxes 2D independentes acertam a pista escolhida e os arcos/poses mostram a direção. Smoke e captura OpenGL para cima/baixo passaram/revisados; `make test` passou.
- Element Burst ganhou canalização, quadro ativo e recuperação temporizados; dano e efeitos de fusão agora aguardam impacto e um acerto recebido pode interromper o cast. `make test` passou; capturas OpenGL 1280×720 de charge/impact/recovery foram inspecionadas.
- Combos limitados adicionados com perfis por espécie: máximo de três impactos, dano reduzido a cada acerto, janela só após hit conectado e hitstun com controle restrito. Whiff e quarto golpe não cancelam; impacto interrompe o ataque pendente do rival. HUD e capturas mostram o contador; `make test` passou. O próximo checkpoint prioriza tick fixo de 60 Hz e reprodutibilidade.
- A arena agora avança sua lógica de combate em ticks físicos fixos de 60 Hz. A entrada é capturada como snapshot por tick, ações discretas entram numa fila, e animação/HUD/partículas continuam no ciclo de renderização. Cada tick registra entrada, comandos consumidos e SHA-256 do estado. `combat_determinism_smoke` repetiu 90 ticks com os mesmos eventos de teclado e movimento, variando renderização de 60 para 144 Hz: os registros e hashes finais coincidiram. `make test` passou integralmente. Checkpoint de implementação: `f484777`.
- Controles remapeáveis concluídos: 15 ações com padrões de teclado/gamepad, painel rolável, captura por tecla/botão/eixo, persistência `user://`, bloqueio de conflitos e restauração dos padrões. O remapeamento preserva os bindings do outro dispositivo e pausa o combate. Smoke verifica vetor digital, rebind independente/persistido, conflito, pausa e comando chegando ao tick; `make test` passou integralmente. Captura OpenGL do painel inspecionada em `.agent/evidence/arena-controls-panel-1280x720.png`. Commit `8b8fdf4`; Goal permanece ativo.
- A arena ganhou corrida e salto com altura virtual, ambos incluídos no tick determinístico e remapeáveis. Perfis individuais das quatro espécies controlam velocidade de corrida e arco de salto; golpes aéreos alcançam o plano terrestre com ajuste de hitbox e golpes no chão passam abaixo do jogador em altura suficiente. Guarda recém-pressionada abre janela de contra-ataque frontal de 0,14 s, interrompendo e punindo o rival; fora dela permanece a guarda parcial. Smoke e validador cobrem os casos; `make test` passou. Capturas OpenGL de corrida/salto/queda/contra foram inspecionadas. Checkpoint `e7878c7`.
- Hitstop configurável, stagger, derrubada e recuperação concluídos. Impactos aplicam 2–6 ticks conforme tipo e congelam timers/poses; comandos ficam na fila e são registrados até a execução. Stagger acumulado derruba ao threshold configurado; a criatura fica protegida no chão, pode levantar naturalmente ou encurtar a espera com light/jump, e recebe invulnerabilidade temporária de recuperação. `impact_state_smoke` e replay determinístico passaram; `make test` integral passou. Capturas de derrubada/recuperação inspecionadas. Checkpoint `8e47a43`.
- Primeiro subitem de equipes concluído: arena local 2v2 com quatro criaturas, companheiros autônomos, alvos e hitboxes independentes, dano por combatente, nocaute de equipe e revanche. Hash do replay agora inclui estado dos quatro atores. `team_arena_smoke` passou e `make test` integral passou. Captura OpenGL 1280×720 revisada em `.agent/evidence/arena-team-2v2-1280x720.png`; critérios e limites em `.agent/evidence/team-arena-smoke.md`. A tarefa mais ampla `arena.multifighter_modes` segue aberta: referências principais ainda são legadas e a matriz de modos, cooperação e multiplayer não foi implementada.
- Subunidade local concluída: botão de modo oferece 1v1, 2v2, 3v3 e 4v4; HP agregado escala pelo elenco, e aliados são recriados e resetados ao trocar de tamanho. `team_arena_smoke` verifica todos os tamanhos, reset e trocas dinâmicas; `make test` integral passou. Capturas OpenGL 1280×720 de 2v2 e 4v4 revisadas; critérios e limites em `.agent/evidence/local-team-sizes.md`. A tarefa `arena.multifighter_modes` segue aberta: FFA, demais regras de arena, cooperação, bots selecionáveis, online e refatoração completa do núcleo continuam pendentes.
- FFA local para oito participantes implementado no ciclo de modo. Alvos são outros sete combatentes individuais; ataques e especiais escolhem inimigos ativos, bots processam estados, e a luta termina pelo último sobrevivente. `team_arena_smoke`, replay FFA de 90 ticks e `make test` integral passaram. A captura OpenGL `.agent/evidence/arena-free-for-all-1280x720.png` foi inspecionada; detalhes e limites em `.agent/evidence/free-for-all-smoke.md`. A matriz maior de arena e multiplayer permanece aberta.
- Sobrevivência por ondas adicionada ao ciclo de modo: dois inimigos na primeira onda, até quatro depois, HP/dano escalam e o HP do jogador persiste entre ondas; derrota informa ondas vencidas e revanche retorna à onda 1. A criação da próxima onda ocorre depois da iteração do tick. `team_arena_smoke`, replay determinístico de 90 ticks e `make test` integral passaram. Captura OpenGL 1280×720 inspecionada e hash registrado em `.agent/evidence/survival-waves-smoke.md`. Checkpoint `a9694c1`. A unidade está implementada; não aprova o gate de arena nem conclui `arena.multifighter_modes`. Próximos modos da unidade: desafio contra chefe e treinamento livre.
- Primeiro chefe de arena integrado: Crowned Rootback tem sprite animal original transparente, três fases, Root Sweep/Moss Quake telegrafados, ataques escalados, vulnerabilidade explorável, chamadas/impactos sonoros próprios e bônus de 250 XP. `team_arena_smoke`, replays determinísticos de 90 ticks, `make test` e validador de arte/áudio passaram. Captura OpenGL revisada; detalhes e hashes em `.agent/evidence/boss-challenge-smoke.md`. Checkpoint `fdf0811`. É uma amostra executável, não satisfaz os 16 chefes nem a cobertura cooperativa/chefes de exploração exigidos.
- Treinamento livre agora segue o chefe no ciclo de modos. O texugo fica passivo, dano do jogador é bloqueado, o alvo se recupera automaticamente, e o HUD conta dano e melhor combo; Enter reinicia o exercício. Smokes de recuperação/reset e replay determinístico, `make test` e captura OpenGL 1280×720 passaram. Evidência `.agent/evidence/free-training-smoke.md`. O modo implementado é a base; ferramentas avançadas de treino ainda não existem. Checkpoint `307d20e`.

- Primeiro encontro cooperativo local de chefe implementado e verificado: uma criatura humana + aliada de IA versus Crowned Rootback. IA aliada ataca o chefe; Root Sweep/Moss Quake miram o membro ativo mais próximo; KO do aliado não encerra a partida; revanche e bônus de 350 XP funcionam. Smoke, replay determinístico de 90 ticks, `make test` integral e captura OpenGL revisada passaram. Evidência `.agent/evidence/cooperative-rootback-boss.md`; checkpoint `0016-cooperative-rootback-boss.md`. O modo não implementa co-op entre humanos ou rede e não cobre os demais chefes/torneios. `arena.multifighter_modes` permanece em progresso; nenhum gate foi aprovado.

- Publicadas regras de exibição local de torneio versão 1.0.0, explicitamente não ranqueadas e sem normalização, mais motor determinístico de chave eliminatória para quatro participantes. A chave exige seed, registra hash exato do JSON público, bloqueia a final até duas semifinais válidas e permite salvar/revalidar resultado/campeão. Smoke cobre seeding, transições, placares inválidos e tampering; `validate_content.py` e `make test` passaram. Evidência `.agent/evidence/tournament-bracket-v1.md`; checkpoint `0017-tournament-bracket-v1.md`. A UI, partidas reais, séries longas, ranking, online e balanceamento seguem pendentes; `arena.multifighter_modes` continua em progresso e nenhum gate foi aprovado.

- Primeiro modo de combate automático entre IAs implementado: duelo local roster-driven 1v1, IA azul com movimentação, ataque/especial, defesa/contra e recuperação contra IA rival. Entradas humanas de combate são ignoradas; perfis/XP não recebem recompensas. `ai_only_smoke` comprovou dois jogos completos com logs e hashes idênticos e perfil inalterado; `team_arena_smoke` validou entrada/saída; `make test` passou integralmente. Captura OpenGL revisada em `.agent/evidence/arena-ai-only-1280x720.png`; evidência e limites em `.agent/evidence/ai-only-duel.md`; checkpoint `0018-ai-only-duel.md`. O modo é local 1v1, ainda sem AI-only em equipes ou integração da chave de torneio. `arena.multifighter_modes` segue em progresso; gates não aprovados.

- Chave de torneio v1.1 conectada à arena: botão `TOURNAMENT` inicia 1 humano + 3 bots; semifinal e final humanas usam golpes da partida real, semifinal restante roda em combate AI-only, sem simular resultado por sorteio. O jogador avança após cada confronto; recorde JSON por torneio é salvo em `user://tournaments` e verifica regras/hash/seed/placares/campeão. Fusões, evolução e recompensas de perfil ficam desativadas conforme regras da exibição. `tournament_flow_smoke`, `tournament_bracket_smoke`, `make test` com onze smokes e captura OpenGL foram aprovados/revisados. Evidência `.agent/evidence/tournament-flow-v1_1.md`; checkpoint `0019-tournament-playable-local.md`. É protótipo local não ranqueado; não há normalização ou adversários humanos e os bots não são competitivamente simétricos. Parent `arena.multifighter_modes` continua aberto; gates não aprovados.

- Implementada telemetria local JSONL por combate e baseline AI-only com as mesmas regras de movimento, corrida, ataques, dano e mobilidade para os dois lados; habilidades sem contraparte ficaram desativadas para ambos. `ai_only_smoke` verificou repetição exata e troca de lado no par Ember Fox × Moss Badger; Ember venceu nos dois lados, portanto não há viés lateral demonstrado nesse único confronto, mas a vantagem de criatura exige matriz maior. `make test` passou. Evidência `.agent/evidence/ai-side-symmetry-telemetry.md`; checkpoint `0020-ai-side-symmetry-telemetry.md`. A arena competitiva/casual/livre e laboratório com 100.000 combates seguem pendentes; nenhum gate aprovado.

- Matriz headless AI-only cobre 6 pares não ordenados × 2 lados: 12/12 combates completos, zero timeout. Runner `make benchmark-mirror` foi executado duas vezes com JSON byte-idêntico (SHA-256 registrado). Cinco pares preservaram o vencedor ao espelhar o lado; Ember Fox × Amber Beetle foi exceção e aponta problema aberto. Na amostra: Ember 5, Amber 5, River Otter 2, Moss Badger 0. `make test` passou. Evidência `.agent/evidence/ai-mirror-matrix-v1.md` e relatório `.json`; checkpoint `0021-ai-mirror-matrix.md`. Não aprova balanceamento: agentes/fusões/modos ainda faltam e 100.000 simulações continuam exigidas.

- Experimento de simetria: blue e red passaram a decidir sobre o mesmo snapshot do início do tick, e a matriz foi repetida com saída determinística. A exceção Ember/Amber persistiu; isso descarta apenas a assimetria específica de atualização sequencial de posições, não as demais diferenças entre atores. `make test` passou; investigação segue aberta no checkpoint `0022-ai-mirror-tick-snapshots.md`.

- Instrumentação do par Ember/Amber adicionou eventos de ataque por tick e alinhou a fila de intenção dos dois lados. O JSON da matriz permanece idêntico ao reexecutar; 5/6 pares invariantes, Ember/Amber continua exceção. O trace mostra golpes de Amber/Ember interrompidos em ordem diferente após a troca de lados. `make test` passou; nenhuma calibração foi presumida. Checkpoint `0023-ai-attack-event-trace.md`.


- Agentes de combate iniciais agora aceitam cinco políticas determinísticas (`aggressive`, `defensive`, `opportunistic`, `beginner`, `random_controlled`) e as decisões alimentam a arena AI-only real. Sementes estáveis por agente e estado do RNG no hash permitem replay. `ai_only_smoke` cobre repetição e diversidade de decisões. `make benchmark-styles` mede os seis pares do elenco-base em ambos os lados para cada estilo: 60/60 partidas completas, zero timeouts; duas execuções produziram relatório JSON idêntico. 27/30 pares estilo × espécie passaram simetria lateral e três divergiram. É evidência diagnóstica, não balanceamento: cinco de doze estilos, só quatro espécies-base, sem classes/elementos/fusões estratificados, intervalos estatísticos ou as 100.000 simulações exigidas. Evidência `.agent/evidence/ai-style-matrix-v1.md` e `.json`; nenhum gate aprovado.


- As doze categorias de agente da especificação agora têm políticas ligadas à arena AI-only. O `combo_specialist` agenda cadeias conectadas nas janelas reais tanto para o agente azul quanto para o vermelho. Smoke cobre cada política, replay e equivalência do modo rápido. A matriz cobre 12 estilos × seis pares de quatro espécies × dois lados = 144 combates completos, sem timeout; repetida duas vezes, gera JSON idêntico. Foram invariantes 58/72 comparações laterais; vitórias: Amber 66, Ember 47, River 28 e Moss 3. O padrão confirma desequilíbrio nesta amostra, não autoriza calibração nem gate. `combat_benchmark_fast_mode` preserva o resultado/hash final e pula trace por tick, HUD, efeitos, áudio e persistência de telemetria, permitindo escalar o runner. Limites: falta estratificar classes/elementos/fusões/progressão, executar 100.000 partidas, calcular intervalos/anomalias; support ainda não controla companheiros e long_range não tem projétil. Evidência `.agent/evidence/ai-style-matrix-v1.md` e `.json`.


- Unidade `arena.combat_agent_styles_v3` implementada: agente vermelho também executa especiais de classe/elemento, estados e telemetria de cura/interrupção foram integrados, e a matriz stratifica classes e elementos por amostragem cíclica. Evidência: 144/144 partidas completas, 0 timeouts; 12 classes e 12 elementos com n=24, 48 combinações classe-elemento com n=6; espelho 57/72 (15 divergências). Duas execuções byte-idênticas, SHA-256 `6546b63a145ff68d17626e9ae241703ff38c0e7f64b0518efcef3783c91f0508`. `make test` passou. A matriz mede diagnóstico, não balanceamento; faltam fusões, progressão, equipe/suporte funcional, ataque de projétil, relatório completo de anomalias e 100.000 partidas. Goal ativo, gates não aprovados.


- Unidade `arena.combat_fusion_matrix_v1` concluída: simulação simétrica de fusões em ambos os lados, assinatura de estado e telemetria agora identificam o loadout completo; matriz base e fundida com 12 estilos × 6 pares de criaturas × dois lados = 288 partidas completas sem timeout. Cobertura das 66 fusões de classe e 66 elementais (amostras n=4 ou n=6); JSON idêntico em duas execuções, SHA-256 `ab4cf9845741569372f4b2273d01b671ded618e5262a46470df531e079d94257`. `make test` passou. O detector listou 31/144 divergências laterais e 28 intervalos não ajustados fora de 50%; são alertas com amostras pequenas, não conclusões. Faltam progressão, equipes, suporte aliado, projétil de longa distância, 100.000 partidas e todos os demais gates.


- A subunidade `progression.xp_curve_compliance` implementou a curva de XP obrigatória e configurável por JSON: arredondamento de `75 + 25L + 8L²`, níveis 1–100. Valores verificados: L1 108, L5 400, L99 80.958, L100 0; testes cobrem limiar de avanço e save individual. `make test` passou. Fontes/recompensas, anti-abuso, maestrias e progressão horizontal continuam pendentes; gate não aprovado.


- `arena.long_range_projectile_v1` implementada: novo ataque de projétil integrado ao agente longo alcance dos dois lados, com movimentação fixa, colisão lane 2D, dano/efeitos elementais, cooldown, hash e telemetria. Smoke verifica impacto real, replay e fast mode. Matriz atualizada: 288/288 completa, zero timeout; 66+66 fusões cobertas; 115/144 espelhos invariantes; 29 divergentes. Long range teve 419 disparos e 411 acertos em 24 partidas. Duas execuções byte-idênticas, SHA-256 `38d73471bfd00f722dbff63920b2d7d4ec96d3c41bb3630a90ce3f56ea3d4fe1`; `make test` passou. Alta taxa é um sinal para contrajogo/amostragem maior, não prova de balanço. Suporte aliado, equipes, progressão estratificada e 100.000 partidas seguem pendentes; sem gate aprovado.


- `arena.team_support_agent_v1` entrega suporte autônomo real aos companheiros de equipe: o agente identifica o aliado ativo com menor vida (até 78%) ou com queimadura, lentidão, raiz, stagger ou interrupção; aproxima-se, cura até 10 HP, remove queimadura/lentidão e concede 3 s de armadura. Cooldown de 5 s, cura/ações por lado na telemetria e estado/cooldown/estado RNG no hash. O registro de telemetria também passa a iniciar já na primeira luta. `team_arena_smoke` verifica cura e proteção azul/vermelha, cooldown e hash. `make test` passou (importação, onze smokes, validadores de assets/proveniência e conteúdo). Evidência `.agent/evidence/team-support-agent-v1.md`. É uma subunidade funcional, não completa cenários de equipe no laboratório, estratificação de progressão ou as 100.000 lutas; nenhum gate de equilíbrio aprovado.


- `arena.team_support_matrix_v1` integra lutas AI-only 2v2 reais à matriz por 12 políticas × seis pares de criaturas × duas orientações: 144 partidas 2v2, combinadas a 288 duelos, resultando em 432/432 completas, zero timeout. Cobriu as 12 classes e os 12 elementos; suportes registraram 218 ações e 2.620,661884 HP curados. Duas execuções idênticas: SHA-256 `f88a71646b4837993a617ed9317514f562884887ad23aba9e2e1f87d3e55b76c`. `make test` passou. A amostra mostra 102 vitórias azuis/42 vermelhas e apenas 42/72 vencedores mudando de lado nos espelhos de equipe; isso é uma anomalia para investigação, não aprovação nem tuning de equilíbrio. Ainda faltam progressão estratificada e 100.000 lutas. Evidência `.agent/evidence/ai-style-matrix-v1.md/json`.


- `arena.ai_team_nearest_target_v1` atualiza a decisão do agente vermelho para considerar o oponente ativo mais próximo, incluindo companheiros, mantendo snapshots de tick-start quando enfrenta o primário em 1v1. A matriz repetida ficou idêntica: 432/432, zero timeout, SHA-256 `ce891e76f7d6068f98750ae139d74a97e3f24f6fe823db74ccb33203164541c9`; `make test` passou. Em 2v2, o resultado mudou de viés azul (102–42) para viés vermelho (49–95); 43/72 espelhos trocam o vencedor, 29 favorecem o mesmo lado. Isso diagnostica sensibilidade à seleção de alvo, não equilíbrio; causa raiz segue aberta e nenhum gate aprovado. Evidência atualizada `.agent/evidence/ai-style-matrix-v1.md/json`.


- `arena.team_target_trace_v1` cria `make trace-team-target`, um trace determinístico de duas lutas 2v2 espelhadas com posições, HP, estados, alvos, projéteis e eventos de telemetria. O par long-range terminou com vitórias azuis em ambas orientações; os líderes registraram 12/11 disparos/acertos azuis vs 2/2 vermelhos numa orientação e 12/12 vs 7/7 na outra. Em um trace o alvo vermelho ficou a 142,32 (abaixo do mínimo 145) no tick 270. Repetido byte-idêntico, SHA-256 `973dcda956ba3d82d6adaff835141a0c3ecd2a6b705a16e69e4e86b3e2a57333`. É indício para capturar intenção de movimento e ampliar a amostra, não causa raiz ou balanço. Evidência `.agent/evidence/ai-team-nearest-target-trace-v1.md/json`.


- `arena.ai_ranged_disengage_v1` corrige o gate de movimento da IA vermelha: o estilo `long_range` agora pode executar recuo abaixo de 145 unidades mesmo quando a hitbox corpo a corpo já intersecta o alvo. Trace de decisão, desligado por padrão, captura alvo, distância, intenção e ações; em dois espelhos validou 89 e 67 recuos e elevou os disparos vermelhos de 2 para 6 no primeiro confronto. Matriz repetida: 432/432, zero timeout, SHA-256 `bd173e66533b691fa18a07814fb0fec7d4b05b0785c140edcc279aed44928118`. O viés 2v2 global continua 48–96 vermelho, portanto nenhum gate de equilíbrio foi aprovado. `make test` passou. Evidência `.agent/evidence/ai-style-matrix-v1.md` e `.agent/evidence/ai-team-nearest-target-trace-v1.md/json`.

## 2026-12-04

- `progression.pvp_level_isolation_v1`: teste AI-only controlado compara perfis nível 1 e 100 no mesmo loadout-base e seed, além de repetir o nível 1. As três partidas terminaram com telemetria/hash idênticos (`3d7481068fa9cca00c6b199084d913ee58e837bebff2eaede906384bed2d8f60`). Isso prova somente que o perfil de nível não altera esse duelo-base atual; não prova normalização competitiva nem cobre evolução/equipamento/fusões/equipes. `make test` integral passou. O Goal continua ativo e todos os gates finais seguem abertos.

- `arena.class_stat_runtime_v1`: defesa, controle e suporte agora produzem efeitos de combate configuráveis e validados, complementando ataque e mobilidade. Smoke confirma dano mitigado pelo atributo real, status mais longo por controle e cura maior por suporte. Duas matrizes determinísticas: 432/432 completas, zero timeout, SHA-256 `51d0b16e8d81bcda8bfdd97ed6af8f882a7457051d41abb745e586b11f0fcb76`; duelo vermelho 168–120, equipe vermelha 92–52, 112/144 pares laterais invariantes, 32 divergentes. `make test` passou. Valores são provisórios; normalização competitiva, energia, múltiplas dimensões e 100.000 lutas seguem pendentes. Evidências `.agent/evidence/class-stat-runtime-v1.md`, `.agent/evidence/ai-style-matrix-v1.md/json`.

- `arena.class_capacity_normalizer_v1`: o runner AI-only passou a limitar os cinco ratings de classe a 15 pontos totais via projeção determinística bounded water-filling (cada atributo 1–5), incluindo base, fusões e suporte. Regra incluída no hash; smoke e validator cobrem soma/limites. Matriz repetida antes/depois do cache: 432/432, JSON byte-idêntico SHA-256 `9ec17d755b0945055e6e12dbe9ecdcba7a8b1320cd8eb870753dd9f5428b54dc`. Duelo vermelho 168–120, 2v2 vermelho 91–53; sem gate. `make test` passou. Faltam as outras capacidades, energia, integração a modo competitivo de cliente, carga de 100.000 e validação humana.
- `arena.creature_profile_capacity_v1`: adicionado orçamento parcial de 12 pontos para dano base/especial, velocidade e alcance no runner AI-only. Smoke verifica soma, limites e determinismo; validador ancora intervalos no roster. `make test` passou; duas matrizes foram byte-idênticas (432/432, zero timeout, SHA-256 `171aa3640f091bff2e855ce4040da73754b8e635f774c5b9afea7ce59df24cfa`). Duelos 179–109 e equipes 95–49 para vermelho; 41/144 espelhos divergiram. Sem gate de equilíbrio; HP/energia/recuperação/combo/invulnerabilidade/passivos/sinergias e modo competitivo de cliente continuam pendentes.
- `arena.energy_economy_v1`: Element Burst agora usa 100 de máximo, regenera 5/s, custa 30 (escalado em fusão), bloqueia saldo insuficiente e mostra energia na HUD. Gasto bilateral em telemetria/hash; agente vermelho respeita saldo. Smoke, validador e `make test` passaram. Matriz repetida: 432/432, zero timeout, SHA `e379509a7190ced9cf2d77d27b902d5e33ce3c765943e128bf7a23e5b55f5e91`; 179–109 duel e 95–49 equipe para vermelho, 41 espelhos divergentes. Sem aprovação de equilíbrio; energia ainda não faz parte do orçamento total.
- `arena.creature_health_capacity_v1`: vida entrou no perfil de capacidade e no HP real do combate; elenco atual continua em 100 HP. Perfil AI-only soma 15 ratings em `max_hp`, dano base/especial, velocidade e alcance. Suíte completa e matriz duas vezes passaram: SHA `b571fe1ef32f61da12cda1d3899a7aaeefc47fdc1c80a0c69b9c5fb7bfe70994`, 432/432 sem timeout; duel azul 168–120, team vermelho 95–49, 34 espelhos divergentes/26 ICs fora de 50%. Sinais mistos, sem gate de balanceamento; modelo não unificado.
- `arena.creature_recovery_combo_capacity_v1`: orçamento de criatura agora tem 21 pontos em 7 dimensões, aplicando recuperação ao `attack_profile.duration` e potencial de combo aos hits posteriores. `make test` passou; matriz repetida 432/432 sem timeout e hash idêntico `1b83db4c868601083653c4858c5e562f71d663cca08748da2b469549e3597c97`. Duelos 171–117 e equipes 90–54 para vermelho, 39 espelhos divergentes; nenhum gate aprovado. Pool classe/energia ainda separado; demais dimensões e modo competitivo pendentes.
- `arena.creature_dps_invulnerability_capacity_v1`: pool parcial AI-only ampliado a 27 pontos em nove ratings, com força explícita, DPS e invulnerabilidade aplicados ao combate dos dois lados. Validator, smoke e hash verificam soma/limites/efeitos; `make test` passou. `make benchmark-styles` repetido: 432/432 completas, zero pendentes, JSON idêntico SHA-256 `4e024e0d72321f46dee7b220d6df925f8a72c5765fd9c60e7516392ff7f57af0`; duel 167–121 vermelho, equipe 83–61 vermelho, 35/144 divergências laterais, 24 alertas Wilson. Diagnóstico ainda enviesado, nenhum gate aprovado. Pools classe (15) e criatura (27) seguem separados; energia fora do total. Cura/sinergias/passivos, modo competitivo cliente, orçamento único e 100.000 lutas pendentes. Evidência `.agent/evidence/competitive-dps-invulnerability-capacity-v1.md/json`; matriz v15.
- `arena.creature_energy_capacity_v1`: `max_energy` por espécie entrou no pool parcial (30 pontos/10 dimensões), afetando reserva/teto inicial, regeneração e custo de especiais com limites configuráveis; HUD e hash refletem valores efetivos. `make test` passou; matriz repetida 432/432 sem pendências, JSON idêntico SHA-256 `e3a4e30af7ac29f31ffda879f11fa932fbffb51799ce78719104739ebdababf0`. Duelos 168–120 e equipes 85–59 para vermelho, 36/144 divergências laterais, 26 alertas Wilson. Evidência diagnóstica, nenhum gate aprovado. Pool classe (15) e criatura (30) continuam separados; cura/sinergias/passivos, modo competitivo do cliente, orçamento único e 100.000 lutas pendentes. Evidência `.agent/evidence/competitive-energy-capacity-v1.md/json`; matriz v16.
- `arena.unified_capacity_projection_v1`: criado projetor genérico determinístico compartilhado pelos pools parciais de classe e criatura e schema experimental com exatamente as 15 dimensões de §24, source bindings, ranges e efeitos; ponto neutro 3 × 15 = 45. Smoke verifica neutralidade, tradeoff, limites, soma e replay; validador verifica schema; `make test` passou. Matriz repetida 432/432, zero pendências, SHA `e6ac3f28e9e5d25de4a4997fa203fd038cc4a6dbe9fd4649b484b44963bfede3`; duel 168–120 e equipe 85–59 para vermelho; 36 espelhos divergentes e 26 Wilson flags. Schema marcado `runtime_integrated=false`: pools classe 15 e criatura 30 seguem separados. Nenhum gate aprovado; próximos passos são compor fontes por loadout e conectar todos os efeitos no runtime antes de testar modo competitivo. Evidência `.agent/evidence/unified-capacity-projection-v1.md/json`; matriz v17.


## Capacidade unificada ligada ao runtime AI-only (2026-12-04)

Concluída a integração do vetor único por loadout para fontes de criatura, classe, elemento e fusões, com efeitos de runtime nas 15 dimensões e orçamento fixo de 45 pontos por lado. Os pools classe 15/criatura 30 estão desligados no laboratório. `make test`, os smokes específicos e validadores passaram. Duas matrizes deram 432/432 e JSON idêntico (`5dd3fb1656968b124fe8f4733ae6636d1f2b2e2391ea1f1609b0a351bbb2af0e`): 288 duelos e 144 equipes; vermelho venceu 168–120 em duelos e 92–52 em equipe; 32/144 espelhos divergiram. Esses dados não aprovam equilíbrio. Equipamento, progressão, loadouts competitivos do cliente, 100.000 lutas e gates restantes permanecem pendentes. Evidência v18 e checkpoint 0045.


## Draft competitivo local emprestado (2026-12-04)

Implementado um primeiro acesso competitivo local independente do torneio: quatro animais iniciais, 12 classes e 12 elementos emprestados, seleção no cliente e duelo humano contra IA. Ambos os lados usam a projeção unificada de 45 pontos; o perfil e o XP não mudam. Ruleset marcado como protótipo local não ranqueado. `make test`, smoke, validadores e captura visual passaram. A matriz 432/432 repetiu com SHA `787b0d54f74eb3ed7065563b64c54d241ba37b5d2df95b62e5827cfc0a8a4b2e`, porém continua desequilibrada (vermelho 168–120 no duelo e 92–52 em equipe; 32 espelhos divergentes). Fusões, equipamento/progressão, casual/livre/online, 100.000 lutas e gates ainda pendem.


## Draft competitivo com fusões (2026-12-04)

Implementadas opções de fusão emprestadas (66 de classe + 66 elementais), espelhadas nos dois lados da luta local e normalizadas pelas 15 dimensões/45 pontos. Smoke cobre seleção, runtime, limites/soma, combate real e isolamento. `make test` passou. Matriz repetida: 432/432, hash `5cb8156f1412c036413d869c6e1b2997e8b07d2677fdc2074e0706d3e718b29c`, duelos vermelho 168–120, equipe vermelho 92–52, 32/144 divergências laterais. Resultado diagnóstico, sem gate. Próxima tarefa: fontes de equipamento/progressão no vetor; casual/livre/online e 100.000 partidas ainda pendentes. Evidências `.agent/evidence/competitive-borrowed-loadout-fusions-v1.md/json`; checkpoint 0047.


## Equipamento e progressão como fontes competitivas (2026-12-04)

Integrados seis amuletos emprestados e quatro estratos de nível real ao vetor competitivo de 45 pontos, com modificadores antes da projeção e fontes espelhadas entre humano/IA. A arena registra entrada efetiva e hashes. XP/recompensas seguem isolados. Smoke passa no nível 25, confirma efeito, fronteiras de todas as faixas, 15 ratings limitados e soma 45; perfil não muda. `make test` e validadores passaram. A matriz repetida teve 432/432 combates e SHA-256 `6327a081164d3f65778b91d25fb62bbb5e1b9e498f41ff05a4d768e621fe028c`, com 28 combinações de item/faixa; duelos 165–123 e equipes 91–53 para vermelho, 31/144 espelhos divergiram. Amostras por fonte são curtas; nenhum gate de equilíbrio aprovado. Falta inventário/economia PvE; também casual/livre/online, servidor, 100.000 partidas e os demais gates. Checkpoint 0048.

## 2026-12-04 — Repetição da linha de base do laboratório

`make benchmark-styles` executado duas vezes após a alteração de hash: 432/432 combates completos em cada execução, JSON byte-idêntico SHA-256 `fad1b408318c216155f487e1d6788102213225bcfe0ee7dbdaef55ed69b50859`. Cobertura inclui doze estilos, classes e elementos, 66 fusões de cada tipo e fontes emprestadas normalizadas. Persistem 31/144 divergências de lado e vantagem vermelha (duelos 165–123; equipes 91–53). Mesmo seed nas duas execuções: determinismo somente, nenhum incremento de amostra independente. Sem gate aprovado; laboratório de 100.000 combates ainda não existe.


## 2026-12-04 — Smoke do runner de laboratório retomável

- Novo runner sem rede, com seeds variáveis, amostragem cruzada de estilos e rotação de classe/elemento/fusão/fontes; limite 180 s, validação de 432 jogos completos por lote e salvamento atômico para retomada. Os hashes de scripts e dados combatíveis ficam no manifesto para evitar mistura de versões.
- Smoke em dois processos: 864/864 completas, 576 duelos, 288 equipes, nenhum timeout; 132 pares direcionados de estilos; 12 classes e elementos; 66 fusões por catálogo; 28 combinações de equipamento/faixa. O segundo processo retomou o primeiro sem duplicar contagens. Unit test e suíte `make test` passaram.
- Resultado desfavorável: vermelho 492, azul 372; Wilson 95% para vermelho 53,6–60,2%. Grande disparidade entre estilos; fusions n=8–12. Sem gate aprovado. Próxima execução: 100.224 lutas por `make benchmark-combat-100k`, estimativa atual ~2 h; progresso salvo a cada lote.

## 2026-12-04 — Snapshot dos gates

- Reconciliados os 21 gates canônicos com estado, tarefas e evidências: 15 em progresso, 6 não iniciados, nenhum verificado. O relatório nomeia lacunas por gate sem reduzir escopo. Evidência `.agent/evidence/gate-progress-audit-v1.md`; checkpoint `0055-gate-progress-audit.md`.


## 2026-12-04 — Trilha de exploração Mosslight

- Trilha original de 16 s sintetizada localmente, com loop e manifesto verificados. Runtime com janela reproduz a música; backend headless não carrega o recurso para evitar playback órfão.
- Smoke Xvfb confirmou playback iniciado e loop; smokes headless de exploração, loja e fluxo passaram sem vazamento de áudio; validadores de assets e conteúdo passaram; duas regenerações produziram SHA-256 idêntico.
- Não houve revisão auditiva; licença de redistribuição do projeto permanece pendente. Evidência `.agent/evidence/mosslight-audio-v1.md`; checkpoint 0056. Nenhum gate aprovado.


## 2026-12-04 — Minigame 1/12: corrida terrestre

- Corrida animal acessível pelo bosque, com trilhas de três níveis, manejo de fôlego, esquiva, obstáculos, coleta, placar, vitória/derrota, replay, recorde local e recompensas diárias idempotentes de XP/Grove Tokens.
- Sinal original de largada reproduzível; geração duas vezes com hash idêntico. Testes de regras e fluxo, smokes adjacentes, validadores e captura OpenGL passaram.
- `.agent/evidence/ground-race-minigame-v1.md`; checkpoint 0057. GATE-14 mudou conservadoramente para `IN_PROGRESS` (1/12); atualização do snapshot `.agent/evidence/gate-progress-audit-v2.md`. Zero gates aprovados.


## 2026-12-04 — Minigame 2/12: caça ao tesouro

- Implementada caça de sementes com mapa diário determinístico, pistas de proximidade direcionais, escavação, temporizador, três dificuldades, placar, vitória/derrota, recorde/replay, recompensa XP/moeda idempotente e chime original. Acesso N no bosque; Escape retorna.
- Smokes de minigame, fluxo de ambos os jogos, exploração e loja passaram. Captura OpenGL repetiu hash em duas execuções; validadores de assets/conteúdo passaram.
- `.agent/evidence/treasure-hunt-minigame-v1.md`; checkpoint 0058. GATE-14 em andamento, 2/12. Snapshot conservador v3; nenhum gate aprovado.


## 2026-12-04 — Minigame 3/12: Mira de Sementes

- Implementado desafio de precisão com sementes móveis, mouse, três dificuldades, acertos/disparos, timer, vitória/derrota, pontuação por precisão, recorde, replay, recompensa XP/moeda idempotente e ping musical original.
- Fluxo testado junto aos outros dois minigames; smokes adjacentes, validadores e captura OpenGL repetível passaram.
- Evidência `.agent/evidence/precision-trial-minigame-v1.md`; checkpoint 0059. Snapshot v4 atualiza GATE-14 para 3/12, ainda parcial.


## 2026-12-04 — Minigame 4/12: Padrão Elemental

- Puzzle solo com padrões diários determinísticos de Fogo, Água, Terra e Vento; três dificuldades ajustam tamanho das sequências e limites de tempo. Teclas 1–4 e botões, tutorial, pontuação, recorde local, vitória/derrota, replay e recompensas diárias de XP/Grove Tokens idempotentes. Acesso L no bosque, Escape retorna; usa sprite animal, cenário Mosslight e chime.
- Smoke focal cobriu determinismo, dificuldade, sequência de vitória, erro, recorde, recompensa única e replay. Fluxo de cenas com os quatro jogos e captura OpenGL 1280×720 passaram; captura inspecionada.
- `.agent/evidence/elemental-memory-minigame-v1.md`; checkpoint 0060. GATE-14 segue parcial, 4/12; oito jogos e pacote integral pendentes.


## 2026-12-04 — Minigame 5/12: Corrida das Águas

- Corrida 2D subaquática em três faixas de profundidade contra lontra NPC. Curso diário possui pérolas, bolhas de oxigênio, correntes e algas; sprint consome oxigênio, repouso recupera e impulso permite esquiva. Três dificuldades alteram a velocidade rival. River Otter recebe +8% de nado e consome 18% menos oxigênio; outras espécies usam baseline.
- Implementada vitória/derrota, tutorial, placar, recorde por criatura/dificuldade, replay e recompensa diária idempotente. Acesso U no bosque e retorno por Escape. Fundo submarino 2D procedural e dois sons locais sintetizados para largada e pérolas.
- Smokes de regras, cena, import, geração determinística de áudio, captura OpenGL repetível/inspecionada e validadores passaram. `.agent/evidence/aquatic-race-minigame-v1.md`; checkpoint 0061. GATE-14 parcial, 5/12.


## 2026-12-04 — Minigame 6/12: Circuito Aéreo

- Curso aéreo 2D em três altitudes contra rival besouro, com anéis, térmicas, correntes e nuvens. Bater asas consome energia e acelera; planar recupera energia, mas reduz altitude gradualmente; recolher asas esquiva de nuvens. Três dificuldades alteram o rival. Amber Beetle tem vantagem anatômica explícita de voo/eficiência de 8%/16%; outros animais usam baseline.
- Tutorial, score, vitória/derrota, recorde, replay, recompensa diária idempotente, entrada F/retorno Escape. Síntese original de dois sons e fundo de céu 2D.
- Smokes, fluxo dos seis minigames, import, geração determinística, captura OpenGL idêntica/revisada e validadores passaram. Evidência `.agent/evidence/aerial-circuit-minigame-v1.md`; checkpoint 0062. GATE-14 permanece parcial, 6/12.


## 2026-12-04 — Minigame 7/12: Trilha de Obstáculos

- Trilha animal 2D com três faixas, troncos/vãos para saltar, galhos para abaixar, rochas para evitar e frutas para coletar. Sprint gasta fôlego, corrida comum recupera; três dificuldades escalam o texugo rival. River Otter salta mais longe e Moss Badger reduz impacto por romper obstáculos.
- Tutorial, score, vitória/derrota, recorde local, replay e prêmio diário idempotente de XP/moeda; entrada O e retorno Escape. Sons originais sintetizados de largada e frutos.
- Import, smoke de mecânicas, fluxo de sete minigames, geração de áudio reprodutível, captura OpenGL repetida/inspecionada e validadores passaram. Evidência `.agent/evidence/obstacle-course-minigame-v1.md`; checkpoint 0063. GATE-14 parcial, 7/12.


## 2026-12-04 — Minigame 8/12: Captura da Bandeira

- Captura local 2×2 com espécies animais, IA runner/defender, roubo e recuperação de bandeira, dash, placar, recorde, replay e recompensas idempotentes. Entrada `C`; captura OpenGL com áudio original.
- `make test`, smokes, fluxo das oito cenas e validadores passaram. Evidência `.agent/evidence/flag-capture-minigame-v1.md`; checkpoint 0064. GATE-14 parcial 8/12, quatro minigames restantes.

## 2026-12-04 — Execução 100k concluída; equilíbrio pendente

- Foram concluídas 100.224 partidas AI-only (232 seeds, zero timeout). Vermelho venceu 56.611 contra 43.613 do Azul. O relatório auditado registra classes, elementos, estilos, fusões, equipamento e alertas: `.agent/evidence/ai-combat-benchmark-100k-v1.md/json`.
- O viés estatístico e a dispersão por matchup impedem aprovar balanceamento. Investigar orientação/lado e repetir amostras independentes antes da calibração; nenhum gate foi promovido.

## 2026-12-04 — Minigame 9/12: Sobrevivência por Ondas

- O modo agora tem entrada própria no bosque, tutorial pausado, três dificuldades, 10 ondas finitas no runtime real da arena, vitória/derrota, vida transportada entre ondas, recorde, replay, recompensas idempotentes e áudio original.
- `make test`, smoke focal, fluxo de nove cenas, captura OpenGL repetível/inspecionada e validadores passaram. Evidência `.agent/evidence/survival-waves-minigame-v1.md`; checkpoint 0065. GATE-14 9/12, parcial.
- Restam Futebol de Criaturas, Arena Knock-out e Expedição Cooperativa Temporizada.

## 2026-12-04 — Minigame 10/12: Futebol de Criaturas

- Partida 2×2 animal com passe/chute, gols, goleiro e IA de campo, três dificuldades, vantagens anatômicas, vitória/derrota/empate, recorde, replay e recompensa diária idempotente. Entrada `Y`; três sons originais.
- `make test`, smoke focal, fluxo dos dez minigames, captura OpenGL repetível/revisada e validadores passaram. Evidência `.agent/evidence/creature-football-minigame-v1.md`; checkpoint 0066. GATE-14 parcial 10/12.
- Faltam Arena de Expulsão e Expedição Cooperativa Temporizada.

## 2026-12-04 — Minigame 11/12: Arena de Expulsão

- Implementado ring-out 2D com quatro animais, ataques com impulso, dash, três dificuldades, último animal em ring, critério de desempate, recorde e replay. Acesso `K`; Escape retorna ao bosque.
- Smoke verificou tutorial, ataque/dano/impulso, ring-out, vitória, derrota, empate, recorde, recompensa diária idempotente e replay. Captura OpenGL repetida duas vezes, SHA-256 idêntico, revisada visualmente; áudio original regenerado duas vezes com hashes idênticos.
- `make test` passou com exit code 0, incluindo onze minigames no fluxo de cenas e validadores. `.agent/evidence/knockout-arena-minigame-v1.md`; checkpoint 0067.
- GATE-14 parcial 11/12; falta Expedição Cooperativa Temporizada e a aceitação integral. Nenhum gate foi aprovado.

## 2026-12-04 — Minigame 12/12: Expedição Cooperativa Cronometrada

- Rota diária no Bosque Mosslight com três santuários para restaurar em tempo. Jogador pode levar o Moss Badger autônomo ou habilitar coop local de 2 jogadores; presença do parceiro acelera a interação. Três dificuldades, score, recorde, vitória/timeout, replay e recompensas diárias idempotentes.
- Smoke focal cobriu seed diário, modo assistido, P1/P2, vitória, timeout, recorde e não duplicação de bônus. Entrada `J`, retorno Escape; fluxo de cena cobre doze minigames.
- `make test` passou com os smokes dos doze minigames, regressão geral e validadores. Captura OpenGL repetida duas vezes, SHA-256 idêntico e revisada; três sons regenerados duas vezes com hashes idênticos. Evidência `.agent/evidence/cooperative-expedition-minigame-v1.md`; checkpoint 0068.
- GATE-14 agora tem cobertura individual de 12/12, mas segue `IN_PROGRESS` até auditar requisitos transversais de competitividade, qualidade e balanceamento. Nenhum gate foi aprovado.

## 2026-12-04 — GATE-14: minigames verificados

- Relatório formal mapeia critérios da especificação, os doze smokes, fluxo de cenas, arte/áudio, vantagem anatômica e aplicabilidade condicional de normalização competitiva.
- `make test` passou com exit code 0 e log arquivado. Doze capturas OpenGL e relatórios individuais estão referenciados com SHA-256.
- GATE-14 foi marcado `VERIFIED`; evidência `.agent/reports/gate-14-minigames-acceptance-v1.md`, snapshot `.agent/evidence/gate-progress-audit-v14.md`, checkpoint 0069. Restam 15 gates em progresso e 5 não iniciados; Goal continua ativo.

## 2026-12-04 — GATE-15: auditoria de áudio inicial

- Catálogo atual: 27 sons sintetizados e hashados; um tema de exploração, uma cama ambiente de arena e 25 efeitos curtos. Validadores passam.
- Especificação pede ao menos 16 composições estruturadas, cobertura por contexto, efeitos específicos, loops sem emenda audível e controles independentes para música/SFX/ambiente/UI. Apenas 1 faixa composta foi localizada; controles por categoria não existem.
- GATE-15 continua pendente. Lacunas/plano em `.agent/evidence/audio-catalog-audit-v1.md`; checkpoint 0070. Próxima implementação é a biblioteca musical.

## 2026-12-04 — Catálogo musical original v1

- Adicionei 15 composições sintetizadas localmente às 16 faixas do requisito (inclui Mosslight preexistente), em 15 categorias: menu, cinco biomas, duas arenas, chefe/fase de chefe, festival/evento, minigame, comunidade, expedição cooperativa e torneio.
- Cada faixa nova tem oito compassos com progressão harmônica, baixo, motivo melódico sincopado e percussão sintetizada. Metadados incluem BPM, nota-raiz MIDI, modo, instrumentação, duração, estrutura e proveniência sem samples externos.
- Regeração completa duas vezes: hash agregado idêntico `44ad583d7bda75cc13901081c7976e4cd51a53262d75b3202e538ba250146323`. `validate_audio_catalog.py` confirma 16 faixas, WAV mono PCM16/22,05 kHz, duração, hashes, pico <= 0,80 e bordas silenciosas; `validate_assets.py` e `make test` passaram.
- Evidência `.agent/evidence/audio-music-catalog-v1.md`, checkpoint 0071. GATE-15 permanece pendente: bus/controles independentes, áudio de defesa/esquiva/elementos/fusões/evolução/vocalizações e ambiências específicas ainda não foram implementados ou verificados; loop não recebeu revisão auditiva subjetiva.

## 2026-12-04 — Mixagem e preferências de áudio v1

- Criei buses Music, SFX, Ambience e UI no autoload `AudioSettings`, quatro sliders independentes com persistência em `user://audio_settings.cfg` e painel F2 acessível por botão na arena e no bosque.
- Roteei todos os players de arena/exploração/minigames; tema Verdant Ring toca em arena no bus Music, arena ambience fica em Ambience e sinais/impactos passam por SFX.
- `audio_settings_smoke` passou: quatro buses, alteração independente, reload da preferência, painel com quatro sliders, botão e reprodução/roteamento da arena. Suíte `make test` passou após implementação; smoke focal passou novamente após o pequeno ajuste de posição do botão.
- GATE-15 continua pendente. Temas restantes ainda não são selecionados em suas cenas, o bus UI não tem efeitos próprios e ainda faltam categorias de efeito e revisão auditiva. Evidência `.agent/evidence/audio-mixer-controls-v1.md`, checkpoint 0072.

## 2026-12-04 — Música contextual em runtime v1

- Centralizei o player musical em `AudioSettings`, que troca e repete uma única faixa Music ao navegar entre cenas. Em headless mantém a seleção contextual para teste, sem iniciar reprodução.
- Bosque toca Mosslight; arena Verdant Ring; torneio Clash of Clans; Rootback recebe tema próprio e troca para Awakening ao entrar na fase 2. Minigames selecionam temas de água, céu, prado, cooperação, competição, Seedmoon e Hollow conforme a modalidade.
- `scene_flow_smoke` confirma seleção ao percorrer as doze modalidades e retorno; `tournament_flow_smoke` confirma trilha/restauração; `audio_settings_smoke` confirma boss/fase; `make test` passou com exit code 0.
- Evidência `.agent/evidence/audio-context-music-v1.md`, checkpoint 0073. Menu, festival, comunidade e biomas cavernoso/pântano ainda não têm cenas próprias; vários efeitos da seção 42 e audição/mix continuam faltando. GATE-15 permanece pendente.

## 2026-12-04 — Efeitos originais de combate/UI/criaturas v1

- Adicionei 15 cues determinísticos sintetizados localmente: UI confirm/cancel, ataque, defesa, esquiva, poder, elemento, fusão, evolução, vitória/derrota e vocalizações harmônicas individuais para Fox, Badger, Otter e Beetle.
- Integrei-os à abertura/fechamento do painel e aos eventos da arena, incluindo vocalização no resultado. O smoke testa cada caminho, bus/categoria e condição de desbloqueio; benchmark fast suprime playback de cues.
- Regeração integral duas vezes idêntica (`f9e64bd6969242b466e498ceaf3098c28203d25414f54e79f120aed05e5491d8`); validadores passaram; `make test` exit 0.
- Evidência `.agent/evidence/audio-combat-cues-v1.md`, checkpoint 0074. Efeitos de ambiente contínuo e a matriz restante, além de revisão auditiva do mix/loops, seguem pendentes; GATE-15 não promovido.

## 2026-12-04 — Camas ambientais de áudio v1

- Produzi cinco loops originais de 12 s para água, vento, chuva, caverna e festival; manifesto registra eventos, duração, síntese e hashes. Validadores verificam formato, picos e emendas.
- Player global de Ambience troca/encerra loops sem sobreposição. Água é selecionada na corrida aquática; vento no circuito aéreo; retorno ao bosque e entrada de outros minigames limpam a camada contextual. Contextos ausentes ficam registrados como assets prontos sem seleção fictícia.
- Duas gerações integrais produziram hash agregado idêntico `6c06747d79c2cf58daea19773eb05b62ba2710464e3de65c54378da0f27a2116`. `make test` exit 0 e `make verify-audio-runtime` passou nos cinco loops com janela virtual.
- Evidência `.agent/evidence/audio-ambience-loops-v1.md`, checkpoint 0075. GATE-15 segue pendente: chuva/caverna/festival ainda sem cenas, mais variações de efeitos e revisão auditiva continuam necessárias.

## 2026-12-04 — Paleta de cues elementais

- Criados 12 efeitos distintos, um por elemento, com parâmetros e timbres sintetizados próprios; impacto de habilidade especial escolhe o cue do elemento carregado. Manifesto registra variante e hashes.
- Geração integral duas vezes idêntica (`204ed153fe347cfa8075e9a8905e1c5801b379fe2499b133360ceb969dbc1a53`); validador, smoke com 12 roteamentos e `make test` passaram.
- Evidência `.agent/evidence/audio-elemental-cue-palette-v1.md`, checkpoint 0076. GATE-15 segue `IN_PROGRESS`: integração de camas sem cenas, variantes adicionais e avaliação auditiva continuam necessárias.

## 2026-12-04 — Cues separados para fusões

- Fusão de classes e fusão elemental agora acionam efeitos originais distintos. Catálogo: 16 faixas, 29 cues SFX e cinco beds ambientais. Snapshot do Roadmap atualizado.
- Geração repetida com hash idêntico `5f791c884a41bcae5ba3bf8c7ff0327f618ac2a2050d7b7b5738dec16054203e`; smoke focal e `make test` passaram.
- Evidência `.agent/evidence/audio-fusion-cues-v1.md`, checkpoint 0077. GATE-15 continua `IN_PROGRESS`: defesa/esquiva, cenas contextuais e avaliação auditiva ainda pendem.

## 2026-12-04 — Variações de defesa e esquiva

- Contra-ataque temporizado e esquivas para cima/baixo agora têm cues próprios; o dash lateral continua distinto. Catálogo atingiu 32 SFX originais e cinco camadas ambientais.
- Geração integral repetida idêntica (`6eb070958a8a72b76afd92a0386bb472c30dc5daa7d6081958fd16d219d1045f`); validador, smoke focal e `make test` passaram.
- Evidência `.agent/evidence/audio-defense-dodge-variants-v1.md`, checkpoint 0078. GATE-15 permanece `IN_PROGRESS`: contextos ambientais/musicais faltantes e revisão auditiva continuam pendentes.

## 2026-12-04 — Entrada inicial e menu 2D

- O projeto agora abre numa tela de título original em pixel art 2D com quatro criaturas e ações funcionais para exploração, arena rápida, corrida, áudio e saída. O tema musical de menu tem seleção contextual. Escape retorna da exploração ao menu.
- `main_menu_smoke`, captura OpenGL 1280×720 inspecionada e suíte `make test` passaram.
- Evidência `.agent/evidence/main-menu-entry-v1.md`, checkpoint 0079. Menu é uma fatia de entrada; seção 34 e outros gates continuam incompletos.


- Unidade 0080 concluída: hub acessível pelo menu com doze cenas reais, lançamento e retorno validados; capturas inspecionadas e `make test` integral aprovado. Evidência `.agent/evidence/minigames-hub-v1.md`. `phase1.main_menu_full_access` segue em progresso para os destinos e sistemas restantes da seção 34.


- Unidade 0081 concluída: coleção local acessível pelo menu, com registros de progressão/evolução e seleção da criatura ativa entre quatro entradas reais. Smoke, suíte completa, validadores e capturas passaram. Evidência `.agent/evidence/creature-collection-v1.md`; tarefa ampla da seção 34 continua em progresso.


- Unidade 0082 concluída: primeiro núcleo determinístico do RPG 1×1–4×4, com iniciativa, ataque, guarda, cura limitada, alvos válidos e vitória por eliminação. Smokes e `make test` passaram. Evidência `.agent/evidence/rpg-turn-engine-core-v1.md`. GATE-10 permanece em progresso.


- Unidade 0083 concluída: formação 2×2, alcance tático por classe, proteção/interceptação de aliados, troca de posições e rejeição atômica de ações inválidas. Replay 1×1–4×4 e `make test` integral passaram. GATE-10 continua parcial; próxima tarefa: efeitos de estado e sinergias declarativas. Evidência `.agent/evidence/rpg-formation-protection-v1.md`.


- Unidade 0084 concluída: três sinergias por receitas versionadas, custos/cargas, estados burn/dampened com disparos distintos e suporte guardião+místico. Replay idêntico e suíte integral `make test` passaram; aviso não fatal de ObjectDB no teardown do smoke de áudio está documentado. GATE-10 continua parcial. Evidência `.agent/evidence/rpg-status-synergy-v1.md`.

- Unidade 0085 concluída: três ambientes versionados com cura/modificadores elementais; sinergias com dois aliados vivos, custos/cargas de ambos, posições válidas, resolução com guarda/proteção/status e fim terminal. Smoke focal, replay ambiental e `make test` integral passaram. GATE-10 segue em progresso; IA tática, UI, seleção/persistência e balanceamento continuam pendentes. Evidência `.agent/evidence/rpg-environment-joint-actions-v1.md`.

- Unidade 0086 concluída: fluxo RPG local conectado ao menu, setup de equipes/campo/tamanho, UI tática 2D, IA determinística, resultado e retorno; perfil grava W/L/XP sem duplicar ao redesenhar. Smokes, verificação de recarga do perfil, capturas inspecionadas e `make test` integral passaram. GATE-10 segue em progresso; replay/histórico completo, balanceamento e conteúdo ampliado ainda faltam. Evidência `.agent/evidence/rpg-playable-battle-flow-v1.md`.

- 2026-12-05 — Unidade 0087 concluída: ledger RPG versionado com replay determinístico por hash, validação de versão/integridade, recarga, deduplicação de registro e recompensa após migração de perfil. Smokes do ledger e UI, mais `make test` integral, passaram. Corrigida a exposição da versão do catálogo de ambientes no estado do motor. Evidência `.agent/evidence/rpg-battle-ledger-v1.md`; checkpoint `0087-rpg-battle-ledger.md`. GATE-10 continua parcial; balanceamento e aceitação integral seguem pendentes.

- 2026-12-05 — Unidade 0088 concluída: benchmark RPG versionado cobriu todas as formações ordenadas do roster 1×1–4×4 em três campos e orientações de lado (3.936 partidas). Duas execuções deram hash idêntico; zero timeout/empate. Azul venceu 59,48%, inclusive 186/192 espelhos idênticos; o desempate de iniciativa por `team_id` é viés estrutural. Nenhum atributo foi calibrado antes de corrigir esse viés. Smoke e `make test` passaram; evidência `.agent/evidence/rpg-battle-balance-v1.md`, checkpoint `0088-rpg-battle-balance-baseline.md`. GATE-10 parcial.

- 2026-12-05 — Unidade 0089 concluída: iniciativa RPG agora desempata velocidades por prioridade derivada da seed e alternada por rodada (rules 0.5.0). A matriz completa, repetida com digest idêntico, obteve 49,90% de vitórias Azuis e cada tamanho entre 49,07% e 50,58%; 0 timeout/empate. Smokes RPG e `make test` passaram. Evidência `.agent/evidence/rpg-battle-side-fairness-v1.md`, checkpoint `0089-rpg-battle-side-fairness.md`. GATE-10 continua parcial; equilíbrio de espécies permanece sem aprovação.

- 2026-12-05 — Unidade 0090 concluída: perfil RPG versionado separado do roster de arena, validação de cobertura/bounds, state hash e ledger schema 2 com proveniência, relatório estratificado por espécie × tamanho × campo/slot. Valores copiados sem alteração. Matriz de 3.936 partidas repetida com hash idêntico; smokes/validadores e `make test` passaram. Evidência `.agent/evidence/rpg-species-profile-model-v1.md`, checkpoint `0090-rpg-species-profile-model.md`; GATE-10 parcial.

- 2026-12-05 — Unidade 0091 concluída: benchmark compara `balanced_v1`, `burst_v1` e `guardian_v1` em self-play estratificado e pareamentos cruzados espelhados com seed idêntica. 792 partidas, zero timeout/empate; lados entre 48,48% e 51,01% por tamanho; duas execuções com SHA-256 `85a33015a5a82dd759e59a1c03f1d8887b3954214b0227c2a2902d5c608d9b7a`. A espécie/outlier varia com a política e pareamento; atributos não calibrados. Smokes RPG e `make test` passaram. Evidência `.agent/evidence/rpg-ai-policy-balance-v1.md`, checkpoint `.agent/checkpoints/0091-rpg-ai-policy-balance-matrix.md`. GATE-10 continua parcial.

- 2026-12-05 — Unidade 0092 concluída: menu recebeu créditos com informação verificável e formulário de apoio que persiste feedback local sem serviço externo. Smoke abriu/fechou os painéis e verificou o arquivo; `make test` e captura 1280×720 passaram. Evidência `.agent/evidence/menu-credits-support-v1.md`, checkpoint `.agent/checkpoints/0092-menu-credits-support.md`. Os demais destinos da seção 34 continuam pendentes.

- 2026-12-05 — Unidade 0093 concluída: Continuar retoma save schema 1 com seed/posição; Novo mundo confirma substituição, cria seed/generation distintos e preserva perfil. `main_menu_smoke`, `exploration_smoke` e `make test` passaram; captura 1280×720 revisada. Evidência `.agent/evidence/continue-new-world-v1.md`, checkpoint `.agent/checkpoints/0093-menu-continue-new-world.md`. Só o bosque atual e posição são persistidos; mundo aberto integral não concluído.

- 2026-12-05 — Unidade 0094 concluída: “Competitive Arena” do menu entra direto no rascunho competitivo normalizado e inicia trial real; saída restaura regras normais. Smokes de menu/loadout e `make test` passaram; captura 1280×720 revisada. Evidência `.agent/evidence/competitive-arena-menu-entry-v1.md`, checkpoint `.agent/checkpoints/0094-menu-competitive-arena-entry.md`. Multiplayer e servidores comunitários ainda ausentes; seção 34 permanece aberta.

- 2026-12-05 — Unidade 0095 concluída: “Combat Lab” abre treino livre real com dummy, recupera e retorna; smoke verifica perfil sem recompensa. `make test` e captura 1280×720 passaram. Evidência `.agent/evidence/combat-lab-entry-v1.md`, checkpoint `.agent/checkpoints/0095-menu-combat-lab-entry.md`. Isso é somente a rota de treino, não aprovação da seção 25; Multiplayer/Servidores continuam faltando.

- 2026-12-05 — Unidade 0096 concluída: “Multiplayer · Local Co-op” entra na expedição P1/P2 com WASD/E e setas/Enter, tutorial e saída. Smokes de menu/expedição, `make test` e captura 1280×720 passaram. Evidência `.agent/evidence/local-multiplayer-entry-v1.md`, checkpoint `.agent/checkpoints/0096-main-menu-local-multiplayer.md`. Rede online e servidores ainda não entregues.

- 2026-12-05 — Unidade 0097 concluiu o primeiro contrato comum `AW` v1, com parsers e vetor hexadecimal igual em Go/GDScript, limites e rejeições adversariais. Go 1.27.4 oficial passou verificação de checksum e foi instalado localmente fora do jogo. Smokes focais e `make test` final passaram. A primeira suíte teve uma falha transitória no encerramento do smoke de áudio, ausente na repetição. Sem transporte online ou aprovação do GATE-07. Evidência `.agent/evidence/network-protocol-contract-v1.md`; checkpoint `.agent/checkpoints/0097-network-protocol-contract.md`.

- 2026-12-05 — Unidade 0098 concluiu lobby de teste somente local com Hello/Create/Join/Ping binário, cliente Godot, servidor Go e duas conexões de ponta a ponta. Bind público é rejeitado; limites por conexão/sala e limpeza de sessões estão cobertos. `go test -race`, smoke de lobby e `make test` passaram. O smoke de áudio passou após liberar arena/overlay explicitamente. Nenhuma partida é sincronizada, e não há TLS, autenticação ou servidor público; GATE-07 segue parcial. Evidência `.agent/evidence/network-local-lobby-v1.md`; checkpoint `.agent/checkpoints/0098-network-local-lobby.md`.

- 2026-12-05 — Unidade 0099 implementou `AW` v2 e um recorte cooperativo determinístico em servidor Go, com dois clientes Godot reais, tick autoritativo de 60 Hz, quatro sementes, snapshots a 10 Hz, resultado e replay hash reproduzível. Inputs inválidos, repetidos e sem vínculo de sessão são rejeitados; a cena 2D independente renderiza snapshots/resultados. `make test GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go` e `go test -race -count=1 ./...` passaram. Sem recompensas, menu, launcher ou acesso remoto. GATE-07 e o minijogo integral continuam parciais. Evidência `.agent/evidence/network-authoritative-coop-v1.md`; checkpoint `.agent/checkpoints/0099-authoritative-coop.md`.

- 2026-12-05 — Unidade 0100 integrou o laboratório local ao menu e adicionou ciclo de vida do servidor Go empacotado (Linux/Windows amd64): extração para `user://`, bind loopback, readiness por `/healthz`, log, parada graceful com token randômico e fallback. `make test` completo e `go test -race -count=1 ./...` passaram. Hashes dos artefatos registrados em `.agent/evidence/network-coop-lab-menu-packaging-v1.md`. O PE Windows foi cross-compiled, não executado nativamente. Rede remota/serviços e jornada completa seguem pendentes; GATE-07 parcial. Checkpoint `.agent/checkpoints/0100-coop-lab-menu-packaging.md`.

- 2026-12-05 — Unidade 0101 adicionou proxy WebSocket de teste com atrasos/jitter fixos, tick sem input, desconexão abrupta, aborto autoritativo e recuperação única do resultado terminal por nova conexão com token. O tick 6 convergiu nas duas pontas para hash `7fd1a834afb203a74ca32e1445aa00017d4ca291017f93d7755cb9c697b97463` em 10 repetições; replay de sequência fecha a sessão e token consumido é rejeitado. `go test ./...`, `go test -race ./...`, smoke do protocolo Godot, importação e reconstrução dos binários passaram. A suíte integral `make test` foi validada após a unidade 0102. Não retoma partida ativa nem simula perda IP/RTT real; GATE-07 segue parcial. Evidência `.agent/evidence/network-reconnect-fault-harness-v1.md`; checkpoint `.agent/checkpoints/0101-network-resilience.md`.
- 2026-12-05 — Unidade 0102 adicionou token bucket por conexão (burst 180, 120 mensagens/s), erro tipado e fechamento ao exceder, mantendo idle timeout de 30 s e bind loopback. Burst/refill/isolation e erro/fechamento WebSocket passaram 10×; `go test ./...`, `go test -race ./...`, smoke Godot de dois clientes, reconstrução Linux/Windows e `make test` integral passaram. Windows segue cross-build apenas; autenticação de conta, TLS e quota global não existem; GATE-07 segue parcial. Evidência `.agent/evidence/network-session-rate-limits-v1.md`; checkpoint `.agent/checkpoints/0102-network-session-rate-limits.md`.
- 2026-12-05 — Unidade 0103 atualizou a orientação horizontal do AI-only pelo alvo atual e adicionou smoke bilateral para cruzamento. `ai_only_smoke` e `make test` integral passaram. A matriz atual (12 lutas, duas execuções idênticas, zero timeouts) ainda tem 3/6 pares com Red vencedor nas duas orientações; a matriz antes/depois da mudança permaneceu byte a byte igual. Não é evidência de equilíbrio nem GATE-05. Evidência `.agent/evidence/ai-mirror-matrix-v2.md/json`; checkpoint `.agent/checkpoints/0103-ai-only-target-facing.md`.
- 2026-12-05 — Unidade 0104 corrigiu a ordem de custo/cooldown do especial da IA vermelha em AI-only e adicionou trace canônico por tick para três pares espelhados. `ai_only_smoke`, duas coletas idênticas (SHA-256 `75c58dc858b0990d2c5b166877066f73c96cfa23fbe70527a546415218a7026f`) e `make test` integral passaram. As primeiras divergências surgiram nos ticks 20–25 durante impactos/interrupções de especiais; Red ainda venceu ambas orientações nos três pares. Causa terminal/balanço permanecem abertos. Evidência `.agent/evidence/ai-mirror-divergence-trace-v1.md/json`; checkpoint `0104-ai-mirror-divergence-trace.md`.
- 2026-12-05 — Unidade 0105 corrigiu sinal do status Vento `push`, fronteira de alcance do especial azul e estágio de ativação do especial AI-only vermelho; smokes espelham movimento e alcance. Trace e matriz completa repetidos duas vezes; `make test` passou. Matriz: 12/12, zero unresolved, ainda três de seis pares com Red vencedor nas duas orientações (sem mudança na contagem). Primeiras divergências de Amber deixaram de ser posicionais, mas a causa das vitórias Red permanece não isolada. Sem GATE-05. Evidência `.agent/evidence/ai-special-mirror-parity-v1.md`, `.agent/evidence/ai-mirror-divergence-trace-v2.json` e `.agent/evidence/ai-mirror-matrix-v3.json`; checkpoint `0105-ai-special-mirror-parity.md`.

- 2026-12-05 — Unidade 0106 corrigiu a ordem AI-only em que o primeiro especial do tick podia cancelar o especial adversário que também atingia impacto naquele tick. Os dois relógios agora avançam antes da resolução e ambos os contatos simultâneos são mantidos. `ai_only_smoke`, trace (3 pares) e matriz (12 partidas) passaram; trace/matriz repetidos duas vezes com saídas idênticas. Matriz permanece em 3/6 invariantes, 3/6 Red/Red, 0 unresolved; GATE-05 segue aberto. `make test` integral foi adiado por processos Godot já ativos no mesmo workspace; nenhum gate foi declarado. Evidência `.agent/evidence/ai-mirror-special-interrupt-order-v1.md`; checkpoint `.agent/checkpoints/0106-ai-mirror-special-interrupt-order.md`.

- 2026-12-05 — Unidade 0107 moveu o HP dos primários para os registros de combatente; aliases `player_hp`/`rival_hp` continuam compatíveis como propriedades sincronizadas. `team_arena_smoke`, `ai_only_smoke` e `arena_smoke` passaram via verificador Godot, cobrindo sync bidirecional, reset, 1v1–4v4, FFA e fluxos de eliminação/rematch. A suíte integral não foi executada por processos Godot preexistentes ativos. Refatoração de ataques/energia/estados e matriz completa permanecem pendentes; sem aprovação de GATE-08. Evidência `.agent/evidence/primary-health-team-state-v1.md`; checkpoint `.agent/checkpoints/0107-primary-health-team-state.md`.

- 2026-12-05 — Unidade 0108 moveu energia primária para os registros de equipe e incluiu a reserva na assinatura determinística por combatente. `team_arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram com logs hasheados. A suíte integral continua pendente enquanto processos Godot preexistentes de RPG/rede estão ativos. Ainda faltam ataques/cooldowns/estados por ator e a matriz integral; GATE-08 aberto. Evidência `.agent/evidence/primary-energy-team-state-v1.md`; checkpoint `.agent/checkpoints/0108-primary-energy-team-state.md`.

- 2026-12-05 — Unidade 0109 moveu os cooldowns de ataque primários para os registros de combatente, preservando aliases de compatibilidade. `team_arena_smoke`, `combat_determinism_smoke` (90 ticks × modos locais) e `ai_only_smoke` passaram via verificador Godot 4.6.1. Hash/replay inclui o cooldown. Estados de fase permanecem pendentes; suíte integral não foi executada devido aos processos Godot preexistentes ativos. GATE-08 segue aberto. Evidência `.agent/evidence/primary-attack-cooldown-team-state-v1.md`; checkpoint `.agent/checkpoints/0109-primary-attack-cooldown-team-state.md`.

- 2026-12-05 — Unidade 0110 moveu elapsed/duration de ataques primários e startup/active azul para os registros de combatente; aliases seguem compatíveis, e o hash por equipe contém o estado temporal. `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram, logs hasheados. Ainda faltam flags de ataque e estados defensivos; `make test` integral não foi executado devido aos processos Godot RPG/network ainda ativos. GATE-08 aberto. Evidência `.agent/evidence/primary-attack-timing-team-state-v1.md`; checkpoint 0110.

- 2026-12-05 — Unidade 0111 concluiu o armazenamento das flags, tipo/direção, escala de dano e combo dos ataques primários nos registros de equipe, preservando aliases. `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram em Godot 4.6.1; logs e hashes em `.agent/evidence/primary-attack-flags-*-smoke-v1.txt`. `make test` integral não executado devido a dois processos Godot preexistentes ativos. Defesa/status/hitstun e GATE-08 continuam abertos; checkpoint `.agent/checkpoints/0111-primary-attack-flags-team-state.md`.

- 2026-12-05 — Unidade 0112 migrou guarda, status, stagger, hitstun, knockdown e invulnerabilidade de recuperação dos primários aos registros de equipe, mantendo aliases. `team_arena_smoke`, `impact_state_smoke`, `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram após correção de parse. `make test` integral não executado por processos Godot preexistentes ativos; GATE-08 segue aberto. Evidência `.agent/evidence/primary-defense-status-team-state-v1.md`; checkpoint 0112.

- 2026-12-05 — Unidade 0113 migrou o cooldown e os estados de fase/pendência dos especiais primários para os registros de equipe, incluindo o flash azul e janelas startup/active. `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram após completar o reset de startup/active. `make test` integral não executado por processos Godot preexistentes; GATE-08 continua aberto. Evidência `.agent/evidence/primary-special-team-state-v1.md`; checkpoint 0113.

- 2026-12-05 — Unidade 0114 moveu dash/invulnerabilidade, fase/direção do dash e cooldowns de projétil para os registros primários; estado dinâmico de projéteis permanece global e hashado. `team_arena_smoke`, `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram, incluindo colisões reais de projéteis. `make test` integral não executado por processos Godot preexistentes; GATE-08 aberto. Evidência `.agent/evidence/primary-movement-projectile-team-state-v1.md`; checkpoint 0114.

- 2026-12-05 — Unidade 0115 migrou estado de corrida, arco/gravidade/velocidade de salto, aterrissagem e janela/flash do contra-ataque aos registros primários. Smokes de equipe, arena, replay determinístico e AI-only passaram. `make test` integral continua adiado por processos Godot preexistentes; GATE-08 aberto. Evidência `.agent/evidence/primary-locomotion-team-state-v1.md`; checkpoint 0115.

- 2026-12-05 — Unidade 0116 migrou facing, timers de ataque/hit e estado/tempo visual de animação dos primários. O estado enum e orientação entram na assinatura; o relógio visual fica fora do hash para preservar determinismo entre 60/144 Hz. Smokes de equipe, arena, replay multirrate e AI-only passaram. `make test` integral não executado devido a processos preexistentes; GATE-08 aberto. Evidência `.agent/evidence/primary-orientation-animation-team-state-v1.md`; checkpoint 0116.

- 2026-12-05 — Unidade 0117 moveu os acumuladores de burn para os registros primários e manteve a cadência: 2 HP de dano quando o relógio cruza um segundo. Smokes de equipe/status, arena, classes, replays e AI-only passaram após tipar variáveis do teste focal. `make test` integral não executado por processos preexistentes; GATE-08 aberto. Evidência `.agent/evidence/primary-status-damage-ticks-team-state-v1.md`; checkpoint 0117.

- 2026-12-05 — Unidade 0118 migrou stacks de Berserker dos dois primários para registros de equipe e hash determinístico. Smokes de equipe, classes (ganho em acerto especial), arena, replay e AI-only passaram. `make test` integral não executado por processos preexistentes; GATE-08 aberto. Evidência `.agent/evidence/primary-class-stacks-team-state-v1.md`; checkpoint 0118.

- 2026-12-05 — Unidade 0119 moveu evolução azul e fusões de classe/elemento por lado aos registros primários, com hash e reset. Smokes de equipe, arena, classes, replay e AI-only passaram. `make test` integral não executado devido a processos Godot preexistentes; GATE-08 aberto. Evidência `.agent/evidence/primary-loadout-flags-team-state-v1.md`; checkpoint 0119.

- 2026-12-05 — Unidade 0120 concluída: espécie ativa (`fighter_index`) e participação persistidas no registro do primário, com fallback de setup, hash e reset verificados. Cinco smokes focados passaram; uma falha inicial de parse do teste foi corrigida e repetida. `make test` integral continua adiado por processos preexistentes; GATE-08 permanece aberto. Evidência `.agent/evidence/primary-species-engagement-team-state-v1.md`, checkpoint `.agent/checkpoints/0120-primary-species-engagement-team-state.md`.

- 2026-12-05 — Unidade 0121 concluída: inventário estático separou dados do lutador, entradas, estado global/modos, orquestração e apresentação. Identificada a trava `guard_input_held` como estado de borda de defesa ainda fora do primário/hash; unidade 0122 migrará apenas esse campo e manterá sua atualização durante hitstop. Sem gate aprovado. Evidência `.agent/evidence/primary-runtime-state-inventory-v1.md`, checkpoint `.agent/checkpoints/0121-primary-runtime-state-inventory.md`.

- 2026-12-05 — Unidade 0122 concluída: latch de entrada de defesa movida ao registro do primário e ao hash, mantendo update durante hitstop. Cinco smokes passaram; contra após hold/hitstop/release/repress verificado. Suíte integral adiada por processos preexistentes; GATE-08 continua aberto. Evidência `.agent/evidence/primary-guard-input-latch-team-state-v1.md`, checkpoint `.agent/checkpoints/0122-primary-guard-input-latch-team-state.md`.

- 2026-12-05 — Unidade 0123 concluída: duelo offline P1/P2 na arena, com entrada independente, defesa, ataques, especial, dash, resultado sem XP single-player e replay determinístico. Cinco smokes PASS; captura OpenGL 1280×720 revisada. Teclado físico/gamepad P2 e modalidade online seguem sem validação. `make test` integral adiado por processo preexistente; GATE-08 aberto. Evidência `.agent/evidence/local-two-player-arena-v1.md`, checkpoint `.agent/checkpoints/0123-local-two-player-arena.md`.

- 2026-12-05 — Unidade 0124 concluída: arena local 2v2 com P1/P2 nos primários e um suporte AI por lado, mantendo 1v1 local e saída padrão. Smokes de equipe e replay determinístico passaram; captura OpenGL inspecionada. Sem seleção de slots genérica nem online misto; `make test` integral adiado por PID preexistente. GATE-08 aberto. Evidência `.agent/evidence/local-mixed-player-bot-teams-v1.md`; checkpoint `.agent/checkpoints/0124-local-mixed-player-bot-teams.md`.

- 2026-12-05 — Unidade 0125 concluída: primeira simulação autoritativa de arena 1v1 em Go, com roster servidor, comandos sequenciados, replay determinístico e resultados. `go test ./...`, `go test -race ./...` e `go vet ./...` passaram. Engine ainda não conectada ao transporte/UI; arena online, sistemas completos de combate e GATE-08/GATE-09 seguem pendentes. Evidência `.agent/evidence/network-authoritative-arena-sim-v1.md`; checkpoint `.agent/checkpoints/0125-authoritative-arena-simulation.md`.

- 2026-12-05 — Unidade 0126 concluída: envelope AW v3 para arena com kinds 13–16, schemas estritos em Godot/Go e vetor golden cruzado. Suíte Go, vet, smoke de protocolo e regressão de lobby v2 passaram. Lobby ainda não processa v3; sem arena online ou GATE-09 aprovado. Evidência `.agent/evidence/network-authoritative-arena-protocol-v3-v1.md`; checkpoint `.agent/checkpoints/0126-authoritative-arena-protocol-v3.md`.


## Unidade 0127 — integração da arena autoritativa ao lobby

**Concluída, somente em loopback.** AW v3 passa pelo lobby existente, a simulação Go comanda o combate e snapshots/results chegam aos dois clientes. Adicionado evento de lotação ao host; compatibilidade cooperativa v2 mantida. `network_arena_client_smoke` comprovou start, envio de um input por cliente, snapshot com hash idêntico e resultado `aborted` após desconexão. Go suite, race, vet, protocolo Godot e regressão v2 passaram. PID preexistente 273373 continua ativo; `make test` integral não foi iniciado. GATE-08/GATE-09 permanecem abertos até a cena visual online e os demais critérios completos.

O proprietário também definiu segurança online proporcional ao risco de um jogo de PC: validar autoridade, sessão, permissões e tráfego comum, sem hardening empresarial, auditoria independente ou operação 24/7. A seção 41 de `PROJECT_SPEC.md`, `goal` e `NETWORK_SPEC.md` registra o escopo; as demais exigências do jogo não foram reduzidas.


## Unidade 0128 — cena online 2D; lote paralelo de áudio

**Cena de arena online concluída em loopback.** O menu abre a cena, que usa `NetworkClient`, arte animal do roster, controles, interpolação visual e HUD de resultado. O smoke foi executado contra lobby temporário e novamente com o servidor Linux empacotado; duas cenas confirmaram input ACK/hash igual, rejeição de Start pelo não-host e aborto por desconexão. Servidores Linux e Windows foram recompilados. Captura OpenGL revisada.

**Lote paralelo:** a linha de áudio gerou e integrou uma ambiência Mosslight original determinística (6 loops de catálogo no total); validador, runtime e exploração passaram. A tarefa pai de áudio continua aberta.

PID 273373 segue ativo; `make test` global não foi executado. GATE-08 (matriz de arena), GATE-09 (multiplayer completo e remoto) e GATE-15 (áudio integral) continuam abertos. Próxima prioridade crítica: retomar `arena.multifighter_modes`; trabalhos independentes seguem concorrentes conforme `.agent/dependencies.json`.

## Unidade 0129 — equipes locais mistas 3v3/4v4

O seletor local P1/P2 agora oferece 1v1, 2v2, 3v3 e 4v4; P1/P2 permanecem nos primários e os outros slots usam suporte IA. Rótulos, retorno ao modo padrão, atribuição de suportes e entrada P1/P2 em 4v4 foram cobertos. Smokes de equipe e replay determinístico repetido passaram: `.agent/evidence/local-mixed-player-bot-teams-3v3-4v4-smoke-v2.txt`, `.agent/evidence/local-mixed-player-bot-teams-3v3-4v4-determinism-v3.txt`. Seleção arbitrária de slots, jogador local adicional, online e matriz total ainda pendem. GATE-08 permanece aberto. PID 273373 continua ativo; `make test` integral adiado.

## Unidade 0130 — faixas Casual/Free com charms equipados

O matchmaking Casual considera, nessa ordem, distância de banda de experiência, banda de raridade do charm persistido, diferença de poder com seus modificadores e ID da criatura. Casual e Free aplicam os efeitos equipados sem normalização Competitiva; o rival da IA também lê seu perfil efetivo. HUD e aviso de Free explicitam as bandas/equipamentos e as vantagens não normalizadas. Smoke do ruleset, replay, arena, loadout Competitivo, inventário, validador de conteúdo e `git diff --check` passaram. Evidência: `.agent/evidence/arena-casual-free-equipment-v1.md`. Teste cobre uma configuração de charms; não fecha equilíbrio global, matchmaking remoto, GATE-08 nem a tarefa ampla de equipamento. `make test` integral segue adiado pelo PID preexistente 273373.
