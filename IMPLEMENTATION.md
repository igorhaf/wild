# Implementação

## Bosque Mosslight — cenário artístico v1

- Substituí o campo visual primitivo dentro do primeiro quadro explorável por uma ilustração original de bosque, mantendo as tiles determinísticas apenas onde ficam fora do quadro de 640×360. Um sprite com filtro nearest desenha a placa e os atores permanecem acima dela.
- O portal de arena e sua interação foram alinhados ao arco visível (`ARENA_GATE = (232, -100)`). O rótulo agora aparece junto ao vão do portal.
- O pipeline `tools/process_mosslight_background.py` reduz a fonte a 640×360 e 96 cores; duas execuções produziram o mesmo SHA-256 `e0b8508c0f2589643f7e6da9bec2dfb719a4f005b4c94b687afcd112c91c0db1`. A proveniência registra fonte, processamento, hashes e ressalva de licença para redistribuição.
- Verificações focadas: importação Godot 4.6.1, `exploration_smoke`, `validate_assets.py` e captura OpenGL 1280×720 revisada. Captura `.agent/evidence/exploration-mosslight-1280x720.png` SHA-256 `b7511cd1ec0b76e4798857c0cd55699fb465948cb2c21f39248c8a2fb34e8835`; log `.agent/logs/exploration-background-smoke.log`.
- Esta alteração visual não aprova o gate artístico global: outros biomas, transições, animação ambiental e inspeção ampla ainda estão pendentes. A atribuição de licença de redistribuição segue pendente da definição da licença open source do projeto; a proveniência registra os Termos de Uso consultados e seus limites.

## Catálogo musical procedural original v1

- `tools/generate_audio.py` sintetiza 15 novas faixas originais e determinísticas, além do tema Mosslight preexistente: menu, biomas aquático/aéreo/cavernoso/prado/pântano, duas arenas, chefe e fase, evento, minigame, comunidade, cooperação e torneio. Cada nova faixa tem oito compassos, harmonia/modalidade, baixo, motivo sincopado, timbre diferenciado e percussão sintetizada; não usa samples externos.
- O manifesto registra título, contexto, BPM, raiz MIDI, modo, compassos, instrumentação, forma, duração do loop, SHA-256 e origem. `tools/validate_audio_catalog.py` verifica contagem/categorias, integridade dos hashes, WAV mono PCM16 a 22,05 kHz, duração, teto de pico de 0,80 e silêncio nas bordas. Está integrado a `make test` e `verify-assets`.
- Duas regenerações integrais produziram hash agregado idêntico `44ad583d7bda75cc13901081c7976e4cd51a53262d75b3202e538ba250146323`; `make test` passou nesta revisão.
- A biblioteca está produzida e validada estruturalmente. A reprodução por contexto foi centralizada em `AudioSettings`: Mosslight; arena; torneio; Rootback e fase de despertar; temas aquático/aéreo/meadow; cooperação; Wildgames em competições; Seedmoon em memória/precisão; tema Hollow na caça ao tesouro. Não há ainda menu/festival/comunidade ou biomas cavernoso/pântano com cenas próprias. A integração não constitui avaliação auditiva subjetiva; efeitos da matriz e revisão de emenda/mix continuam em aberto; GATE-15 não está aprovado.

## Mixagem e preferências de áudio v1

- `scripts/audio_settings.gd` cria buses independentes Music, SFX, Ambience e UI, carrega/salva níveis em `user://audio_settings.cfg` e oferece painel de quatro sliders por F2. Arena e bosque exibem botão `SOUND F2`.
- Todos os players encontrados em arena, exploração e doze minigames foram atribuídos a categorias. A arena toca Verdant Ring no bus Music e mantém arena ambience no bus Ambience; impactos/avisos e sinais de minigame passam pelo bus SFX.
- `audio_settings_smoke.gd` verifica existência e independência dos buses, persistência dos valores, quatro sliders, entrada visível e roteamento runtime da arena; `make test` passou.
- O painel agora tem cues de confirmação/cancelamento e os temas de jogo foram ligados aos contextos disponíveis em unidades posteriores. Ainda faltam outros efeitos da matriz e a avaliação auditiva de mix/loop; GATE-15 não está aprovado.

## Efeitos de combate, interface e criaturas v1

- `tools/generate_audio.py` gera 15 cues originais por síntese local e determinística: confirmação/cancelamento de UI, ataque, guarda, esquiva, carga de poder, elemento, fusão, evolução, vitória/derrota e uma vocalização harmônica distinta para cada espécie jogável.
- A arena aciona os cues nas transições de ataque/guarda/dash/poder/elemento/fusão/evolução e nos resultados; resultados também vocalizam a criatura. O painel do mixer usa o bus UI para confirmar/fechar. Benchmark rápido suprime efeitos para manter medições determinísticas e leves.
- `tools/validate_audio_catalog.py` verifica os eventos obrigatórios, hashes, duração, WAV mono PCM16/22,05 kHz e pico <=0,80. Regeração integral duas vezes idêntica (hash agregado `f9e64bd6969242b466e498ceaf3098c28203d25414f54e79f120aed05e5491d8`). `audio_effects_smoke` e `make test` passaram.
- Permanecem pendentes ambientes contínuos de água/vento/chuva/caverna/festival, variações de impacto e de defesas/elementos/fusões, cobertura de efeitos por personagem e avaliação auditiva. GATE-15 segue pendente.

## Inventário animal — armazenamento e economia v1

- `scripts/equipment_inventory.gd` persiste uma bolsa local versionada separada do XP, com saldo de Grove Tokens, itens únicos, reivindicações idempotentes, instâncias determinísticas e equipamento selecionado por criatura.
- Os seis charms do catálogo competitivo têm preços e valores de venda/recompensa declarados em `content/equipment_economy_rules.json`; todos são compatíveis com anatomias animais. Recompensas repetidas por chave são recusadas; uma cópia adicional do mesmo charm vira moeda, sem duplicar a bolsa. Compra desconta saldo, venda desocupa a criatura equipada e concede o valor definido.
- `validate_content.py` verifica correspondência exata entre catálogos, IDs únicos, limites de preço e conversão de duplicata. `equipment_inventory_smoke` cobre persistência, idempotência, identidade, compra, equipamento individual, duplicata, venda e item desconhecido; Godot import e os validadores passaram.
- Esta é somente a camada de armazenamento e regra econômica. Fontes de recompensa de partidas PvE e aplicação dos modificadores em combate ainda não foram conectadas. Competitive segue seu loadout emprestado e normalizado. Nenhum gate de inventário/economia completo foi aprovado.
- A exploração agora liga a bolsa ao NPC animal Moss Badger: B abre o comércio apenas por proximidade; G recebe uma única vez 100 Grove Tokens como presente de amizade; 1–6 compra, Q troca a criatura, `[`/`]` escolhe um charm guardado e E equipa o animal selecionado. Movimento é pausado e a câmera centraliza a placa durante a loja. A captura `.agent/evidence/exploration-shop-1280x720.png` foi revisada e o smoke cobre alcance, presente único, débito, equipamento por criatura e retorno do enquadramento.
- A loja e a seleção persistente existem, mas ainda não aplicam os modificadores do charm no combate PvE e não têm recompensas por partidas/atividades. O presente do NPC é a única fonte de tokens integrada até agora; o sistema completo segue parcial.

## Auditoria conservadora dos gates

- Reconciliados os 21 gates do spec com arquivos, testes, manifesto e evidências atuais. Snapshot em `.agent/evidence/gate-progress-audit-v1.md`: 15 `IN_PROGRESS`, 6 `NOT_STARTED`, nenhum `VERIFIED`. A tabela não substitui o pacote completo exigido para aceitação; as ausências explícitas (rede, RPG 4×4, minigames, comunidade, distribuições, auditoria integral) seguem no escopo. Checkpoint `0055-gate-progress-audit.md`.

## Fatia inicial — arena local

- Godot 4.6.1; projeto 2D com viewport virtual 640×360.
- Arena local com Fox Cinderpaw e Badger Brambleback; arte-base acompanhada e separável com script determinístico.
- Movimento WASD/setas, esquiva com Shift, golpe com Espaço, Solar Burst com E, IA de aproximação/ataque, vida, efeitos, revanche e áudio sintetizado localmente.
- Hitboxes retangulares de ataque e hurtboxes determinísticas; direção, alcance e profundidade controlam colisão. Esquiva concede 0,22 s de invulnerabilidade e acertos aplicam flash visual.
- Máquina de estados testada para idle, movimento, ataque, esquiva, dano e nocaute. Os estados usam transforms procedurais no sprite estático; não substituem animações desenhadas por frames.
- Cobertura automatizada inicial em `tests/arena_smoke.gd`.
- Catálogos JSON versionados cobrem as quatro criaturas jogáveis, 12 classes, 12 elementos e matrizes completas de 66 pares para cada tipo de fusão. `tools/generate_fusions.py` gera os pares deterministicamente e `tools/validate_content.py` verifica cardinalidade, referências, nomes e hashes.
- F/G ativam as fusões de classe e elemento no combate. A arena aplica modificadores de classe e elemento, custo/recuperação maiores na fusão, e estados elementais; o smoke test cobre Magma (queimadura/desequilíbrio) e Névoa (lentidão/empurrão).
- As 12 classes têm mecânicas especiais distintas: impacto e empurrão, proteção, marca, onda de área, attunement, cura, ataque eco, acúmulo de impulso, esquiva reposicionada, raiz, alcance e camuflagem adaptativa. Fusão de classe ativa as duas mecânicas componentes. `tests/class_mechanics_smoke.gd` verifica os efeitos individuais e uma combinação de alcance; valores seguem preliminares e sem validação competitiva.
- Cindercrest e Bramblefort têm sprites próprios, selecionáveis com V após o nível 10. Cada criatura registra nível, XP, partidas e vitórias no perfil local `user://`; participação em luta concede 25 XP e vitória ativa concede bônus de 100 XP. A progressão atual chega a 100 e tem teste isolado de persistência, mas ainda não implementa maestria, XP ponderado por dificuldade, ramificações ou atributos de evolução.
- A cena `scenes/exploration.tscn` traz um bosque 2D com tiles determinísticos consultados na área visível, trilha de entrada, portal para arena, câmera que segue a criatura, troca do elenco com Q e texugo NPC errante. T alterna entre arena e bosque; Enter abre o portal próximo. É uma demonstração local limitada, ainda sem chunks persistentes, biomas, descobertas, missões ou colisão ambiental.
- A fatia vertical ainda não está completa: faltam balanceamento de todas as classes/fusões, comportamentos das 66 fusões de cada matriz, animações desenhadas por espécie, colisores de física, iluminação de produção e inspeção audiovisual ampla.
- As quatro espécies da arena usam tiras artísticas RGBA distintas de quatro quadros (idle respirando) em `assets/art/animation_sources/`; cada uma tem escala própria para manter proporções. O tempo do estado Idle seleciona os quadros. O smoke test percorre o ciclo e wrap da raposa, verifica o frame ocioso do texugo e seleciona as quatro tiras no roster. Formas evoluídas continuam usando seus sprites individuais. Locomoção e estados de combate ainda usam transforms procedurais.
- O estado Move tem parâmetros por criatura em `movement_profile`: ritmo de passada, balanço vertical, squash/stretch horizontal e vertical e inclinação. `arena_smoke` garante que as quatro combinações geram movimentos distintos; capturas por espécie foram analisadas. São perfis procedurais iniciais, não ciclos de corrida desenhados nem implementação dos demais estados exigidos.

Detalhes, comandos e hashes aprovados serão adicionados conforme cada unidade termina.

- Golpes básicos agora usam perfis de ataque por espécie com windup, janela ativa, duração, avanço e pose próprios. O acerto do jogador e do rival só é resolvido no quadro ativo; dash tem carga antes de deslocamento e imunidade, e hit recoil decai até idle. `arena_smoke` verifica timing/interruptibilidade e `validate_content.py` limita os perfis. Isso usa poses procedurais sobre os sprites de Idle; a habilidade especial continua sem animação por fases.
- A arena aceita golpe leve com Espaço, pesado com Alt e guarda segurada com Ctrl. Golpe pesado tem windup e recuperação estendidos, alcance +18 e multiplicador de dano 1,7; guarda frontal reduz dano recebido em 75%, consome movimento e deixa o flanco/traseira expostos. `arena_smoke` cobre timing, dano e orientação da guarda.
- Espaço aceita direcionamento para pista superior ou inferior (W/↑ e S/↓); a mesma entrada combina com golpe pesado. A arena usa retângulos de impacto verticais separados, anima a pose/arco no mesmo sentido e preserva hurtboxes fixas. Smoke cobre hit acima, neutral miss abaixo e hit abaixo.
- Element Burst (E) tem canalização de 0,24 s, impacto de 0,09 s e recuperação até 0,76 s. O tick no quadro ativo aplica dano, status elemental e especiais de classe; dano recebido cancela a execução pendente. A animação `CHANNELING` e os anéis de carga/impacto/afterglow são procedurais. Smoke verifica timing, fusions e interrupção; ainda não há recurso de energia ou ultimate.
- `combo_profile` por criatura define três hits máximos, janela curta de cancelamento, dano progressivamente reduzido e hitstun. Apenas um hit conectado cancela a recuperação; whiff, golpe pesado e quarto hit não estendem a sequência. Receber dano limpa a cadeia. Hitstun bloqueia ações/movimento e paralisa a IA; HUD mostra `2 HIT COMBO`/`3 HIT COMBO` e escala percentual. Smoke e validador cobrem as restrições.
- O combate agora roda em `_physics_process` a 60 Hz fixos, configurados no projeto. Entrada de movimento/guarda é amostrada em snapshots; golpes, esquiva, alternância de elenco/fusões/evolução e revanche são comandos consumidos no tick. O render processa animações, partículas e HUD sem alterar o resultado simulado. `command_log` retém por tick snapshot, comandos consumidos e hash SHA-256 de estado quantizado. `tests/combat_determinism_smoke.gd` compara execuções de 90 ticks com renderizações simuladas a 60 e 144 Hz e confirma igualdade do log e do hash final. Isso comprova determinismo local no cenário coberto; autoridade de servidor, sincronização de relógio e replay persistente/portável ainda não existem.
- `ControlSettings` configura 15 ações remapeáveis para teclado e gamepad, incluindo direções, combate e fluxo entre cenas. A tela CONTROLS captura tecla física, botão ou eixo, não aceita conflito com outras ações, altera somente os bindings do dispositivo remapeado, salva em ConfigFile local e oferece reset. O painel pausa o tick e pode ser cancelado; testes cobrem persistência, rota do comando e vetor de movimento. Captura OpenGL 1280×720 revisada. O suporte por modelo físico ainda requer teste com controles reais.
- Corrida (tecla Z / trigger esquerdo) e salto (C / trigger direito) estão ligados aos bindings remapeáveis. `arena_roster.json` define quatro multiplicadores de corrida e arcos de salto diferentes, limitados pelo validador. A altura virtual, gravidade, queda e aterrissagem avançam no tick; a sombra muda com altura. Golpes leves no ar resolvem contra o plano do chão, com escala própria; o ataque terrestre do rival erra acima de 36 unidades. Guarda no rising-edge abre 0,14 s de counter frontal, que bloqueia, interrompe o golpe inimigo e causa 13 de dano/0,32 s de hitstun. `arena_smoke` e replay determinístico cobrem essas interações.
- `content/combat_tuning.json` configura hitstop por categoria de golpe, threshold/decay de stagger, tempo caído e invulnerabilidade de recuperação. O hitstop pausa ticks, timers, partículas e animação; ações permanecem enfileiradas e são consumidas depois. Dano acumula stagger e cancela ações/derruba; inputs light/jump encurtam knockdown do jogador, e a saída dá i-frames fixos. Teste dedicado verifica congelamento, replay log, ações bufferizadas, knockdown de jogador/rival e recuperação natural/ativa. Capturas de postura caída e recuperação revisadas.
- A primeira fatia local de equipes adiciona um aliado autônomo a cada lado: alvo mais próximo, movimento, windup, hitbox, dano, knockback e pool de vida independentes. HUD resume 200 HP por lado; derrubar um integrante não termina a luta, eliminar a equipe termina e revanche restaura membros. Hash de estado inclui posições e temporizadores dos quatro combatentes. `team_arena_smoke` e `make test` passaram; captura 2v2 foi inspecionada. O código ainda usa `player`/`rival` como atores principais e o restante da matriz de modos, cooperação e multiplayer permanece pendente.
- O tamanho da equipe agora é configurável entre um e quatro por lado. O botão `MODE` alterna 1v1/2v2/3v3/4v4, recria os companheiros, reinicia a luta e atualiza vida agregada. Indicadores compactam em 3v3/4v4. Smokes verificam criação/reset para os quatro tamanhos e trocas de modo; capturas 2v2 e 4v4 foram inspecionadas. Ainda não há regras de modos distintas para FFA, ondas, chefes, torneios, treino, cooperação, casual/competitivo/livre, composição mista, preenchimento de bots ou online. Os aliases `player`/`rival` também permanecem no núcleo legado.
- FFA para até oito participantes foi adicionado ao ciclo `MODE`. Cada bot tem equipe individual, persegue qualquer adversário vivo e pode ser atingido por ataques/habilidade especial; estados elementais/classe de suporte são mantidos por ator. A luta segue após eliminações e encerra com zero ou um sobrevivente. HUD mostra vida própria, total/quantidade de rivais e marca o jogador visualmente. Smoke e replay determinístico verificam montagem, alvo, especial, eliminação/vitória e igualdade de 90 ticks. Os quatro sprites atuais repetem entre bots; seleção de participantes, espectador, regras de KO/empate e demais modalidades continuam pendentes.
- O ciclo local inclui sobrevivência por ondas após FFA. A primeira onda tem dois adversários; as ondas seguintes chegam a quatro simultâneos, com vida e dano crescentes. O HP do jogador persiste entre ondas, a derrota exibe ondas concluídas e a revanche reinicia em 1. A próxima onda só é criada no limite do tick depois da eliminação do último inimigo. `team_arena_smoke` cobre progressão, escala, carry-over de HP, derrota e revanche; `combat_determinism_smoke` compara duas execuções de 90 ticks. Captura OpenGL da onda 1 foi inspecionada. Ainda não há limite/chefes, recompensas específicas, seleção de dificuldade ou balanceamento de ondas.
- Primeiro desafio de chefe de arena: Crowned Rootback, uma criatura quadrúpede original de casco-rocha, raízes e musgo. Usa sprite transparente próprio, três fases com limiares de HP, Root Sweep e Moss Quake com telegraphs, dano de fase, vulnerabilidade após esquiva/interrupção, sons sintetizados de aviso/impacto e recompensa adicional de 250 XP na vitória. `team_arena_smoke` cobre padrões/avisos, interrupção, fraqueza, transições, recompensa, revanche e retorno à luta normal; replay de 90 ticks determinístico e validadores verificam sprite/áudio/proveniência. Captura OpenGL revisada. É o primeiro de pelo menos 16 chefes exigidos; faltam outros 15, chefes de exploração, cooperação e balanceamento final.
- Treinamento livre entrou no ciclo após chefe: texugo passivo e invulnerável, sem dano ao jogador ou encerramento da sessão; o alvo recupera vida após nocaute, enquanto o HUD preserva dano total e melhor combo. Enter reinicia posição, vida, recargas e métricas. Smokes verificam ciclo, passividade, invulnerabilidade, recuperação, reset e repetição determinística; captura OpenGL foi inspecionada. Opções de alvo/dificuldade, gravação/comparação de combos, hitbox view e laboratório de fusões permanecem pendentes.

- Primeiro encontro cooperativo local: o ciclo de modos inclui `CO-OP BOSS`, com uma criatura humana e um aliado de IA contra Crowned Rootback. O chefe escolhe o adversário ativo mais próximo para aproximação e golpes telegrafados; o aliado pode ser atingido sem encerrar a luta. Vitória concede bônus cooperativo de 350 XP. O replay inclui o modo no hash. `team_arena_smoke`, replay de 90 ticks e `make test` passaram; captura OpenGL 1280×720 revisada. É uma fatia local de um chefe: dois humanos, rede, torneios, chefes adicionais/de exploração e regras completas permanecem pendentes. Evidência `.agent/evidence/cooperative-rootback-boss.md`.

- Núcleo inicial de torneio: `content/tournament_rules.json` expõe regras públicas versionadas 1.0.0 para uma exibição local não ranqueada de quatro participantes. `TournamentBracket` gera seeding determinístico por SHA-256/seed, duas semifinais e final bloqueada, verifica placares/vencedores, fixa hash de regras nos registros e salva/revalida resultado local. O validador de conteúdo confere schema e elenco permitido; o novo smoke percorre regra, chave, erros/tampering e reload. `make test` passou. É só a camada de regra/chave: não há UI, integração com partidas reais, normalização competitiva, ranking ou online. Evidência `.agent/evidence/tournament-bracket-v1.md`.

- Duelo local `AI ONLY` adicionado ao ciclo: duas espécies distintas executam movimento, combate e defesa pelo tick determinístico; teclas de combate humanas são ignoradas, o resultado não altera perfil/XP e o botão retorna ao 1v1. O `ai_only_smoke` repete duas partidas completas e compara logs/hashes finais; smoke de equipes cobre a transição CO-OP BOSS → AI ONLY → 1v1. `make test` passou; captura OpenGL 1280×720 revisada. Esta modalidade ainda não executa partidas AI-only em equipes nem integra o torneio à chave. Evidência `.agent/evidence/ai-only-duel.md`.

- Torneio local jogável ligado à arena: o botão `TOURNAMENT` cria chave determinística v1.1 de quatro vagas (jogador + três bots), joga a semifinal humana, resolve a outra semifinal em combate AI-only real e leva o vencedor humano à final. A UI bloqueia troca de modos/loadout durante combate e avança apenas após resultado. Cada resultado é persistido e revalidado em `user://tournaments`, com seed e hash exato do ruleset público; XP/recorde de progressão ficam isolados. `tournament_flow_smoke`, `tournament_bracket_smoke`, captura OpenGL e `make test` passaram. É exibição local não ranqueada, single-match e sem normalização; IAs têm capacidades assimétricas. Evidência `.agent/evidence/tournament-flow-v1_1.md`.

- Baseline AI-only agora aplica política simétrica de movimento/ataque dos dois lados, sem especiais/guarda não pareados. O motor acrescenta telemetria JSONL local versionada por combate: duração fixa, ações, hits geométricos, dano e uso defensivo/especial. Smokes repetem o mesmo replay e espelham Ember Fox × Moss Badger: Ember vence em ambos os lados. É evidência de simetria lateral para um único par, não de equilíbrio de espécie; especiais, defesa, loadouts e estilos diversos ainda estão fora. `make test` passou; nenhum gate foi aprovado. Evidência `.agent/evidence/ai-side-symmetry-telemetry.md`.

- Ferramenta `make benchmark-mirror` percorre os seis pares do elenco-base nas duas posições e grava relatório JSON com HP, telemetria, vencedor e hash final. Os 12 combates terminaram, sem timeout; duas execuções produziram o mesmo relatório. Cinco pares foram invariantes à troca de lado; Ember Fox × Amber Beetle não foi, e a diferença de vitórias (Ember 5, Amber 5, River 2, Moss 0) está registrada sem ajustes presumidos. Continua sendo amostra diagnóstica, sem estilos diversos, fusions, normalização ou intervalo de confiança. Evidência `.agent/evidence/ai-mirror-matrix-v1.md`.

- Para remover decisões dependentes da ordem de atualização, ambos os agentes AI-only agora calculam aproximação/ataque usando a fotografia de posições no início do tick. Reexecutei a matriz: o JSON permanece reproduzível, mas o caso Ember Fox × Amber Beetle não mudou. `make test` passou; a causa residual segue aberta e não foi mascarada. Checkpoint `0022-ai-mirror-tick-snapshots.md`.

- Adicionada fila de intenção de ataque para os dois bots no mesmo início de tick e trace por tick do par Ember/Amber (inícios, acertos, posições, HP e hitstun). A matriz mantém o mismatch; o trace o torna reproduzível e mostra interrupções em tempos diferentes. Não ajustei atributos com base em doze partidas. `make test` e duas execuções idênticas da matriz passaram. Evidência `.agent/evidence/ai-mirror-matrix-v1.md`; checkpoint `0023-ai-attack-event-trace.md`.


- Agentes de combate iniciais agora aceitam cinco políticas determinísticas (`aggressive`, `defensive`, `opportunistic`, `beginner`, `random_controlled`) e as decisões alimentam a arena AI-only real. Sementes estáveis por agente e estado do RNG no hash permitem replay. `ai_only_smoke` cobre repetição e diversidade de decisões. `make benchmark-styles` mede os seis pares do elenco-base em ambos os lados para cada estilo: 60/60 partidas completas, zero timeouts; duas execuções produziram relatório JSON idêntico. 27/30 pares estilo × espécie passaram simetria lateral e três divergiram. É evidência diagnóstica, não balanceamento: cinco de doze estilos, só quatro espécies-base, sem classes/elementos/fusões estratificados, intervalos estatísticos ou as 100.000 simulações exigidas. Evidência `.agent/evidence/ai-style-matrix-v1.md` e `.json`; nenhum gate aprovado.


- As doze categorias de agente da especificação agora têm políticas ligadas à arena AI-only. O `combo_specialist` agenda cadeias conectadas nas janelas reais tanto para o agente azul quanto para o vermelho. Smoke cobre cada política, replay e equivalência do modo rápido. A matriz cobre 12 estilos × seis pares de quatro espécies × dois lados = 144 combates completos, sem timeout; repetida duas vezes, gera JSON idêntico. Foram invariantes 58/72 comparações laterais; vitórias: Amber 66, Ember 47, River 28 e Moss 3. O padrão confirma desequilíbrio nesta amostra, não autoriza calibração nem gate. `combat_benchmark_fast_mode` preserva o resultado/hash final e pula trace por tick, HUD, efeitos, áudio e persistência de telemetria, permitindo escalar o runner. Limites: falta estratificar classes/elementos/fusões/progressão, executar 100.000 partidas, calcular intervalos/anomalias; support ainda não controla companheiros e long_range não tem projétil. Evidência `.agent/evidence/ai-style-matrix-v1.md` e `.json`.


- Laboratório de combate v3: arenas AI-only habilitam especiais e efeitos de classe/elemento nos dois lados; telemetria inclui cura, acertos, inícios e interrupções. A amostragem cíclica cobre 12 estilos, 12 classes e 12 elementos em 144 partidas completas, 48 pares classe-elemento × seis amostras. Matriz repetida duas vezes com JSON idêntico (`6546b63a145ff68d17626e9ae241703ff38c0e7f64b0518efcef3783c91f0508`); `make test` passou. Espelhos invariantes: 57/72. Ainda sem loadouts fundidos, progressão, equipe funcional para suporte, projétil de longa distância, 100.000 partidas ou gate de balanceamento.


- Laboratório AI-only v4: o agente vermelho agora aplica loadouts fundidos com estatísticas, mecânicas e efeitos de elemento; hash de simulação e telemetria incluem os loadouts de ambos os lados. Matriz base + fusões: 288/288 completas, 66 fusões de classe e 66 elementais cobertas; 113/144 pares de espelho invariantes. Duas execuções idênticas (`ab4cf9845741569372f4b2273d01b671ded618e5262a46470df531e079d94257`), `make test` passou e replay fundido dos dois lados é determinístico. Sem progressão/equipes, suporte funcional, projétil ou 100.000 partidas; sem gate de balanceamento.


- Conformidade inicial da curva de XP: `ProfileStore` lê coeficientes de `content/progression_rules.json` com fallback validado e usa `round(75 + 25L + 8L²)`. Smoke valida os limites 1/5/99/100, subida exata e persistência individual; `make test` passou. Isso não calibra recompensas por modo nem completa progressão. Evidência `.agent/evidence/progression-xp-curve-v1.md`.


- O agente `long_range` agora usa projétil determinístico com trajetória, colisão 2D, dano/status, cooldown e feedback visual; ambos os lados compartilham a simulação e telemetria de disparos/acertos. Smoke confirma colisão azul/vermelha, replay/hash e equivalência fast-mode. Na matriz de 288 combates, o estilo registrou 419 disparos/411 acertos (n=24); 115/144 espelhos invariantes. Repetição JSON idêntica (`38d73471bfd00f722dbff63920b2d7d4ec96d3c41bb3630a90ce3f56ea3d4fe1`), `make test` passou. O hit rate é alerta com amostra curta, não balanceamento.


- `arena.team_support_agent_v1` entrega suporte autônomo real aos companheiros de equipe: o agente identifica o aliado ativo com menor vida (até 78%) ou com queimadura, lentidão, raiz, stagger ou interrupção; aproxima-se, cura até 10 HP, remove queimadura/lentidão e concede 3 s de armadura. Cooldown de 5 s, cura/ações por lado na telemetria e estado/cooldown/estado RNG no hash. O registro de telemetria também passa a iniciar já na primeira luta. `team_arena_smoke` verifica cura e proteção azul/vermelha, cooldown e hash. `make test` passou (importação, onze smokes, validadores de assets/proveniência e conteúdo). Evidência `.agent/evidence/team-support-agent-v1.md`. É uma subunidade funcional, não completa cenários de equipe no laboratório, estratificação de progressão ou as 100.000 lutas; nenhum gate de equilíbrio aprovado.


- `arena.team_support_matrix_v1` integra lutas AI-only 2v2 reais à matriz por 12 políticas × seis pares de criaturas × duas orientações: 144 partidas 2v2, combinadas a 288 duelos, resultando em 432/432 completas, zero timeout. Cobriu as 12 classes e os 12 elementos; suportes registraram 218 ações e 2.620,661884 HP curados. Duas execuções idênticas: SHA-256 `f88a71646b4837993a617ed9317514f562884887ad23aba9e2e1f87d3e55b76c`. `make test` passou. A amostra mostra 102 vitórias azuis/42 vermelhas e apenas 42/72 vencedores mudando de lado nos espelhos de equipe; isso é uma anomalia para investigação, não aprovação nem tuning de equilíbrio. Ainda faltam progressão estratificada e 100.000 lutas. Evidência `.agent/evidence/ai-style-matrix-v1.md/json`.


- `arena.ai_team_nearest_target_v1` atualiza a decisão do agente vermelho para considerar o oponente ativo mais próximo, incluindo companheiros, mantendo snapshots de tick-start quando enfrenta o primário em 1v1. A matriz repetida ficou idêntica: 432/432, zero timeout, SHA-256 `ce891e76f7d6068f98750ae139d74a97e3f24f6fe823db74ccb33203164541c9`; `make test` passou. Em 2v2, o resultado mudou de viés azul (102–42) para viés vermelho (49–95); 43/72 espelhos trocam o vencedor, 29 favorecem o mesmo lado. Isso diagnostica sensibilidade à seleção de alvo, não equilíbrio; causa raiz segue aberta e nenhum gate aprovado. Evidência atualizada `.agent/evidence/ai-style-matrix-v1.md/json`.


- `arena.team_target_trace_v1` cria `make trace-team-target`, um trace determinístico de duas lutas 2v2 espelhadas com posições, HP, estados, alvos, projéteis e eventos de telemetria. O par long-range terminou com vitórias azuis em ambas orientações; os líderes registraram 12/11 disparos/acertos azuis vs 2/2 vermelhos numa orientação e 12/12 vs 7/7 na outra. Em um trace o alvo vermelho ficou a 142,32 (abaixo do mínimo 145) no tick 270. Repetido byte-idêntico, SHA-256 `973dcda956ba3d82d6adaff835141a0c3ecd2a6b705a16e69e4e86b3e2a57333`. É indício para capturar intenção de movimento e ampliar a amostra, não causa raiz ou balanço. Evidência `.agent/evidence/ai-team-nearest-target-trace-v1.md/json`.


- `arena.ai_ranged_disengage_v1` corrige o gate de movimento da IA vermelha: o estilo `long_range` agora pode executar recuo abaixo de 145 unidades mesmo quando a hitbox corpo a corpo já intersecta o alvo. Trace de decisão, desligado por padrão, captura alvo, distância, intenção e ações; em dois espelhos validou 89 e 67 recuos e elevou os disparos vermelhos de 2 para 6 no primeiro confronto. Matriz repetida: 432/432, zero timeout, SHA-256 `bd173e66533b691fa18a07814fb0fec7d4b05b0785c140edcc279aed44928118`. O viés 2v2 global continua 48–96 vermelho, portanto nenhum gate de equilíbrio foi aprovado. `make test` passou. Evidência `.agent/evidence/ai-style-matrix-v1.md` e `.agent/evidence/ai-team-nearest-target-trace-v1.md/json`.

- `progression.pvp_level_isolation_v1` adiciona um smoke headless reproduzível: duelo-base AI-only Ember Fox × Moss Badger sob perfis individuais nível 1 e 100, mais replay nível 1. Telemetria e SHA-256 do estado final coincidem nos três jogos (`3d7481068fa9cca00c6b199084d913ee58e837bebff2eaede906384bed2d8f60`), demonstrando que o nível do perfil não escala esse combate-base atual. É diagnóstico, não implementação de normalização. O orçamento competitivo não está definido nem aplicado; evolução, equipamento, fusões, equipes e dimensões completas da especificação não foram cobertos. `make test` passou com o novo smoke. Evidência `.agent/evidence/progression-pvp-isolation-v1.md/json`.

- `arena.class_stat_runtime_v1` torna operacionais os cinco atributos de classe no combate: ataque/dano e mobilidade/velocidade permanecem ativos; defesa reduz/eleva dano recebido, controle altera duração de status e suporte altera cura. Coeficientes explícitos e limites ficam em `content/combat_tuning.json`; validator e smokes cobrem fórmulas e aplicação real. A matriz foi repetida duas vezes: 432/432 completas, JSON igual, SHA-256 `51d0b16e8d81bcda8bfdd97ed6af8f882a7457051d41abb745e586b11f0fcb76`. Ainda há vantagem vermelha (duelo 168–120; 2v2 92–52), portanto coeficientes provisórios e nenhum gate aprovado. Evidências `.agent/evidence/class-stat-runtime-v1.md` e `.agent/evidence/ai-style-matrix-v1.md/json`.

- `arena.class_capacity_normalizer_v1` aplica no laboratório uma soma fixa de 15 pontos aos ratings de classe (ataque, defesa, mobilidade, controle, suporte), por projeção bounded water-filling em [1,5]. Inclui fusões e provedores de suporte, adiciona regra ao hash, valida schema e confirma soma exata em smoke. Duas matrizes — antes/depois do cache — foram byte-idênticas: 432/432, zero timeout, SHA-256 `9ec17d755b0945055e6e12dbe9ecdcba7a8b1320cd8eb870753dd9f5428b54dc`. A amostra continua com vantagem vermelha: duelo 168–120, equipe 91–53. É normalização parcial só de classe no laboratório; não é modo competitivo nem cobre todas as capacidades da especificação. `make test` passou. Evidência `.agent/evidence/competitive-class-capacity-v1.md/json` e matriz v10.
- `arena.creature_profile_capacity_v1` amplia o laboratório de capacidade experimental: perfil de espécie (`base_damage`, `special_damage`, `speed`, `reach`) convertido a 12 pontos totais, ratings 1–5, bounded water-filling e conversão inversa para intervalos do roster. O runner aplica antes da arena e registra regra/perfis no hash; cliente segue sem modo competitivo normalizado. Smoke/validador e `make test` passaram; matriz completa repetida deu JSON idêntico (`171aa364…`), 432/432 sem timeout. Persistem viés vermelho e dimensões/custos de especificação ausentes; nenhum gate aprovado. Evidência em `.agent/evidence/competitive-creature-profile-capacity-v1.md` e `.agent/evidence/ai-style-matrix-v1.md`.
- `arena.energy_economy_v1` implementa energia para Element Burst: 100 máximo, 5/s, custo 30 com multiplicador da fusão. Player e IA vermelha AI-only pagam ao iniciar; saldo insuficiente bloqueia, HUD mostra energia/estado, telemetria soma custo e hash inclui regra e saldo. Smoke e validador cobrem custos/regen/teto. `make test` passou e a matriz repetida teve 432/432, zero timeout, SHA `e379509a…`; vitória ficou 179–109 duel/95–49 equipe para vermelho. Parâmetros provisórios, energia ainda fora do orçamento total competitivo e sem gate de balanço. Evidência `.agent/evidence/energy-economy-v1.md/json`.
- `arena.creature_health_capacity_v1` acrescenta `max_hp` ao roster e ao orçamento de perfil de criatura (15 pontos para cinco atributos). HP inicial, cura e agregados de equipe respeitam o máximo ativo; elenco normal permanece com 100 HP, laboratório aplica a versão normalizada. Runner garante soma e HP inicial azul/vermelho; validador cobre faixa. `make test` e duas matrizes passaram (432/432, SHA `dc1312de…`). Resultado misto (110 espelhos invariantes, 26 ICs marginais), sem gate de balanço. Evidência `.agent/evidence/competitive-health-capacity-v1.md` e `.agent/evidence/ai-style-matrix-v1.md`.
- `arena.creature_recovery_combo_capacity_v1`: pool de criatura ampliado a 21 pontos/7 ratings; recuperação deriva do intervalo pós-impacto e ajusta duração ativa, potencial de combo deriva de dano acumulado/janela e ajusta hits 2+. Smoke requer efeito runtime e o validator ancora faixas ao roster. `make test` e duas matrizes passaram: 432/432, zero timeout, hash `1b83db4c…`; duel red 171–117, equipe red 90–54. Sem aprovação de balanço; pool ainda não unificado com classe/energia e faltam DPS/invuln/cura/sinergias/passivos. Evidência `.agent/evidence/competitive-recovery-combo-capacity-v1.md/json`.

## Capacidade parcial: DPS e invulnerabilidade (2026-12-04)

O laboratório de perfil AI-only usa 27 pontos em nove ratings (vida, força, dano especial, velocidade, alcance, recuperação, potencial de combo, DPS e invulnerabilidade). Os ratings efetivos ficam no perfil e na assinatura de simulação. DPS usa dano base por duração do ataque mais dano especial por ciclo de energia; seu multiplicador afeta dano de player e rival. Invulnerabilidade escala dash e janelas de recuperação. Validator, smoke e runner verificam soma, bounds, aplicação runtime e repetição. `make test` passou e a matriz repetida concluiu 432/432 (288 duelos, 144 equipes), JSON idêntico SHA-256 `4e024e0d72321f46dee7b220d6df925f8a72c5765fd9c60e7516392ff7f57af0`. Duelos: 167–121 vermelho; equipes: 83–61 vermelho; 35 divergências laterais e 24 alertas Wilson. É diagnóstico com forte viés residual, não gate de balanceamento. O pool de 15 pontos de classe e o de 27 de criatura seguem separados, energia fica fora do total e cura/sinergias/passivos, modo competitivo do cliente e benchmark de 100.000 combates seguem pendentes.

## Energia no perfil parcial de capacidade (2026-12-04)

Cada espécie declara `max_energy`; o rating de energia passou a integrar o pool experimental de criatura, agora 30 pontos/10 dimensões. A normalização define reserva/teto inicial e escala regeneração e custo do especial por efeitos limitados. HUD, gasto, regen e hash usam os valores por criatura. `class_mechanics_smoke`, `validate_content.py` e `make test` passaram. Duas matrizes repetidas: 432/432 completas, SHA-256 `e3a4e30af7ac29f31ffda879f11fa932fbffb51799ce78719104739ebdababf0`; duelos 168–120 e equipe 85–59 para vermelho; 36/144 pares laterais divergiram. Resultado diagnóstico, sem gate. Pools de classe (15) e criatura (30) seguem separados; cura, sinergias, passivos, modo competitivo e 100.000 partidas seguem pendentes.

## Projeção comum para orçamento de capacidade (2026-12-04)

`CompetitiveCapacity.project` reúne a projeção bounded water-filling usada pelos normalizadores parciais de classe e criatura. `combat_tuning.json` agora descreve as 15 dimensões obrigatórias, binding de fonte, faixa, direção e efeito-alvo; o ponto neutro é 3 em cada dimensão (schema de 45 pontos). Smoke dedicado prova rating neutro, tradeoff especializado, limites e determinismo. Validador e `make test` passaram; a matriz repetida deu 432/432 completas, SHA JSON `e6ac3f28e9e5d25de4a4997fa203fd038cc4a6dbe9fd4649b484b44963bfede3`. Limite explícito: o schema unificado ainda não está conectado ao loadout; a matriz usa os pools separados de classe 15 e criatura 30. Duelos 168–120 e equipes 85–59 favorecem vermelho; nenhum gate aprovado. Próxima unidade integra fontes e efeitos para as quinze dimensões no runtime.


- **Capacidade unificada no laboratório AI-only (2026-12-04):** cada perfil de combate recebe uma projeção bounded water-filling de 45 pontos nas quinze dimensões do schema. Espécie, classe, elemento e fusões abastecem as fontes; vida, energia/economia, dano, velocidade, stats de classe, alcance, recuperação, combo, DPS, invulnerabilidade, cura, sinergias e passivos têm bindings de runtime. O laboratório desativa os dois pools parciais legados. Smokes cobrem ambos os lados, fusões, suporte e hash. `make test` passou e a matriz de 432 lutas repetiu byte a byte (SHA-256 `5dd3fb1656968b124fe8f4733ae6636d1f2b2e2391ea1f1609b0a351bbb2af0e`). Equipamento, progressão e modo competitivo cliente ainda não foram integrados. Evidência `.agent/evidence/unified-loadout-capacity-runtime-v1.md`; checkpoint 0045.


- **Trial competitivo local com loadout emprestado (2026-12-04):** o botão `COMPETE` abre seleção de criatura-base, classe e elemento; luta humano vs IA local com classe/elemento espelhados e orçamento unificado de 45 pontos nos dois lados. O ruleset v0.1.0 é protótipo não ranqueado. O fluxo não concede progresso e restaura o estado anterior ao sair. Smoke cobre draft, combate, soma/limites e isolamento; captura 1280×720 revisada. Torneio segue separado. Falta adicionar fusões, equipamentos/progressão, modalidades casual/livre/online e completar balanceamento/gates. Evidência `.agent/evidence/competitive-borrowed-loadout-local-v1.md`; checkpoint 0046.


## Fusões emprestadas no trial local (2026-12-04)

O draft `COMPETE` oferece as 66 fusões de classe e as 66 elementais junto das escolhas-base. A fusão substitui o poder-base correspondente e é aplicada igualmente ao humano e à IA. O vetor unificado continua com 15 dimensões/45 pontos por lado; evolução e progressão permanecem desligadas. Smoke, validadores e `make test` passaram. Duas matrizes terminaram 432/432 e repetiram byte a byte (SHA-256 `5cb8156f1412c036413d869c6e1b2997e8b07d2677fdc2074e0706d3e718b29c`); vantagem diagnóstica vermelha 168–120 nos duelos, 92–52 nas equipes e 32 espelhos divergentes. Nenhum gate aprovado. Checkpoint 0047.


## Fontes emprestadas de equipamento e progressão (2026-12-04)

O trial `COMPETE` agora oferece um amuleto opcional emprestado em um slot universal: seis peças com modificadores nos ratings competitivos. O nível persistido da criatura selecionada determina uma entre quatro faixas (sprout 1–10, trail 11–30, adept 31–60, elder 61–100). O mesmo amuleto e a faixa são aplicados ao oponente IA antes do projetor bounded-water-filling; ambos mantêm exatamente 45 pontos e 15 dimensões. Inputs, modificadores, regras e ratings efetivos integram o hash. XP e perfil continuam sem alteração no trial.

O laboratório amostrou sete estados de equipamento (sem item + seis itens) × quatro faixas em 432 combates; as 28 combinações tiveram 8–12 duelos e 4–6 lutas de equipe. Duas execuções foram byte-idênticas, SHA-256 `6327a081164d3f65778b91d25fb62bbb5e1b9e498f41ff05a4d768e621fe028c`; vermelho venceu 165–123 nos duelos e 91–53 nas equipes; 31/144 espelhos divergiram. É amostra curta e enviesada, sem aprovação de equilíbrio. `make test`, smoke com nível 25 e fronteiras de faixa, validador, análise derivada repetida e captura OpenGL passaram. O catálogo é somente empréstimo competitivo: inventário/economia PvE não estão implementados. Evidências `.agent/evidence/competitive-loadout-equipment-progression-v1.md/json`, matriz v21 e análise de fontes; checkpoint 0048.
## Arena Casual e Arena Livre — protótipo local (2026-12-04)

Foi adicionada seleção explícita entre Exhibition, Casual e Free. Casual escolhe um rival da faixa de experiência mais próxima e ordena candidatos por diferença de poder e ID estável; os níveis persistidos ajustam vida, dano base/especial, velocidade e alcance. Free requer confirmação com aviso de vantagem por nível, usa a mesma progressão sem normalização e mantém as recompensas locais normais de partida. Ambos têm estado distinto no hash. Exhibition restaura o roster-base; COMPETE e torneio continuam separados.

Verificação: `tests/arena_ruleset_smoke.gd` cobre seleção, rival, crescimento, hashes distintos, aviso/cancelamento, persistência de nível/XP/histórico e retorno a Exhibition. `make test` passou, incluindo validadores de conteúdo e assets. Evidência em `.agent/evidence/arena-rulesets-local-v1.{md,json}` e log `.agent/logs/arena-ruleset-smoke.log`.

Limites explícitos: matchmaking é local contra IA e usa apenas nível e poder calculado do roster atual. O perfil ainda não possui inventário ou equipamento persistente; portanto as faixas de equipamento exigidas pela especificação continuam pendentes. O coeficiente de crescimento é provisório, ainda sem calibração por laboratório. Isso não aprova gate de arena ou equilíbrio.

## Linha de base do laboratório v22 (2026-12-04)

`make benchmark-styles` foi executado duas vezes após a inclusão de inputs do ruleset no hash. Ambas as matrizes produziram JSON idêntico, SHA-256 `fad1b408318c216155f487e1d6788102213225bcfe0ee7dbdaef55ed69b50859`, com 432/432 combates completos (288 duelos, 144 equipes), cobertura de 12 estilos/classes/elementos, 66 fusões de cada catálogo, e sete equipamentos × quatro faixas de progressão no draft normalizado. Resultado: azul/vermelho 123/165 nos duelos e 53/91 em equipes; 31/144 espelhos divergiram. É a mesma semente em ambas execuções, logo valida determinismo e não aumenta n estatístico. O viés permanece e nenhum gate foi aprovado. Evidências v22. A meta obrigatória de 100.000 confrontos continua pendente.

## Runner estratificado e retomável do laboratório de combate

`tools/run_ai_combat_benchmark.py` orquestra lotes completos de 432 confrontos usando Godot headless, varia uma seed por lote, aplica limite de 180 s e valida contagens/timeouts antes de persistir agregados atômicos. O manifesto contém fontes/regras hashadas, métricas e distribuições de duração/dano, sumários por estilo/classe/elemento/fusão/equipamento/faixa, ICs Wilson e anomalias. É retomável após interrupção e recusa misturar manifestos com mudanças de regra/fonte. A matriz agora cruza 12 estilos: seis adversários por estilo/lote, pareados em orientação inversa; as seeds rotacionam classe, elemento, fusão e fontes. Smoke de dois lotes em processos distintos completou 864/864 e provou retomada; `make test` passou. Nesse smoke, vermelho venceu 492–372 (IC Wilson 0,536–0,602); equilíbrio está reprovado para investigação e nenhum gate é aprovado. O ensaio obrigatório de 100.000 ainda está pendente; `make benchmark-combat-100k` buscará 100.224 jogos.


## Trilha original do Bosque Mosslight

- `tools/generate_audio.py` produz loop local determinístico de 16 s para exploração, registrado em `assets/audio/manifest.json`; duas gerações deram o mesmo SHA-256 `963319655988ac0a7762273e8ce9e730471991ae0683651ba6901fe2e1122542`. O validador confere duração, canal e sample rate.
- A cena toca o loop em execução com janela. O primeiro teste encontrou `AudioStreamPlaybackWAV` órfão porque `OS.has_feature("headless")` não identifica este backend; a cena agora consulta `DisplayServer.get_name()` e não carrega som em headless. O smoke adicional em Xvfb confirmou `playing=true` e loop no runtime gráfico; os smokes headless de bosque, loja e fluxo de cenas e os validadores passaram sem vazamento de áudio. Xvfb emitiu avisos de driver X11/V-Sync.
- Evidência `.agent/evidence/mosslight-audio-v1.md`, checkpoint `0056-mosslight-audio.md`. Revisão auditiva subjetiva, controle de volume e mixagem entre biomas seguem pendentes; nenhum gate aprovado.


## Minigame 1/12 — Corrida terrestre

- `M` no bosque abre Sementes no Vento. A corrida 2D tem três faixas, colecionáveis, troncos/raízes, sprint com fôlego, esquiva, rival texugo, três dificuldades, tutorial, placar, fim, recorde local, replay e retorno por Escape. Vitória e participação concedem XP/moeda uma vez por dia por criatura/dificuldade, guardados pela chave idempotente da bolsa.
- Sprites animais reais e sinal de largada musical original sintetizado. Smokes de corrida, bosque, loja e fluxo completo de cenas passaram; captura 1280×720 inspecionada; validadores passaram. Evidência `.agent/evidence/ground-race-minigame-v1.md`, checkpoint 0057.
- GATE-14 está `IN_PROGRESS` (1/12); outras onze modalidades, suas artes/sons e a validação integral permanecem obrigatórias. Nenhum gate aprovado.


## Minigame 2/12 — Caça às Sementes

- `N` no bosque abre caça diária reproduzível: o animal selecionado percorre o mapa ilustrado, segue pistas de calor/direção/distância, escava caches, compete contra o temporizador e ganha pontos. Três dificuldades escolhem 3–5 caches e tempos diferentes. Há vitória/derrota, recorde local, replay e saída para o bosque.
- Recompensas diárias de participação/vitória usam claims idempotentes, XP e Grove Tokens; chime original toca ao descobrir sementes. Smokes de regras e fluxo, smokes de bosque/loja, captura OpenGL e validadores passaram. Evidência `.agent/evidence/treasure-hunt-minigame-v1.md`; checkpoint 0058.
- GATE-14 segue `IN_PROGRESS` (2/12). Dez minigames e validação global continuam pendentes; nenhum gate aprovado.


## Minigame 3/12 — Mira de Sementes

- `P` no bosque abre desafio de mouse em clareira 2D. Doze alvos-semente móveis, três níveis que ajustam velocidade/tolerância/tempo, meta de oito acertos em até 16 disparos, bônus de precisão, vitória/derrota, recorde por criatura/dificuldade e replay. Escape retorna ao bosque.
- Recompensa diária de XP/Grove Tokens é idempotente; chime original toca ao acertar. Smoke de regras, fluxo com os três minigames, smokes de exploração/loja, captura OpenGL e validadores passaram. Evidência `.agent/evidence/precision-trial-minigame-v1.md`; checkpoint 0059.
- GATE-14 segue `IN_PROGRESS` (3/12); faltam nove jogos e validação de gate. Nenhum gate aprovado.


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

- Modo local 2×2 com criatura selecionada e aliado contra dois NPCs animais. Implementa bandeiras, corrida/guarda autônomas, recuperação do aliado, dash, interação, placar melhor de três, dificuldade, empate, recordes, replay e recompensas diárias idempotentes.
- Acesso `C` no bosque; retorno `Escape`. Sinais originais para largada e ponto; captura OpenGL 1280×720 revisada.
- `make test`, smoke focal, fluxo com oito minigames, validadores e checagem de whitespace passaram. Evidência `.agent/evidence/flag-capture-minigame-v1.md`; checkpoint 0064.
- GATE-14 permanece parcial em 8/12; quatro minigames e critérios globais pendem. Nenhum gate aprovado.

## 2026-12-04 — Laboratório AI-only de combate: 100.224 lutas

- Runner retomável concluiu o alvo de 100.000 em 232 seeds, zero timeouts: 66.816 duelos e 33.408 lutas de equipe. Geral: Azul 43.613, Vermelho 56.611.
- Auditoria de estilos, 12 classes/elementos, 66 fusões de cada tipo, 28 estratos de equipamento/progressão e 144 pares de estilos está em `.agent/evidence/ai-combat-benchmark-100k-v1.md/json`. Há 41 anomalias registradas, incluindo viés estatístico de lado vermelho.
- Execução concluída não implica equilíbrio: intervalos e resultados são autocompetição AI-only; balanceamento, identificação causal, amostras independentes e gates de arena continuam pendentes. Sem tuning automático.

## 2026-12-04 — Minigame 9/12: Sobrevivência por Ondas

- Criei acesso dedicado `V` no bosque com tutorial que pausa o combate, três dificuldades, batalha na arena 2D real, dez ondas finitas e condição de vitória; falha ocorre por nocaute. A saúde persiste entre ondas e equipes inimigas crescem/ganham capacidade.
- Recorde por criatura/dificuldade, replay, XP/token diário idempotente e sons originais sintetizados. Captura OpenGL 1280×720 repetida e revisada.
- `make test` passou integralmente, junto aos smokes de regras, cena e equipe e validadores. Evidência `.agent/evidence/survival-waves-minigame-v1.md`; checkpoint 0065.
- GATE-14 permanece parcial em 9/12, sem aprovação. Restam Futebol de Criaturas, Arena Knock-out e Expedição Cooperativa Temporizada.

### Proveniência do benchmark

A execução AI-only de 100.224 jogos continua válida como baseline de sua própria versão hashada, mas `scripts/arena.gd` mudou nesta unidade para oferecer dificuldade e limite finito ao minigame. Por integridade de versão, não misturar amostras futuras; criar nova execução versionada antes de avaliar o gate de balanceamento.

## 2026-12-04 — Minigame 10/12: Futebol de Criaturas

- Criei futebol animal 2×2 acessível por `Y`, com campo e gols 2D, posse, passe, chute, goleiro, rival corredor, interceptações, física de bola, vitória ao marcar três gols e cronômetro com empate.
- Três dificuldades, vantagem de velocidade da River Otter e chute forte do Moss Badger, recorde por criatura/dificuldade, replay e prêmio diário idempotente de XP/tokens. Áudio original de apito inicial, chute e gol.
- `make test`, smoke focal, fluxo de dez minigames, captura OpenGL repetida/revisada, validadores e teste unitário passaram. Evidência `.agent/evidence/creature-football-minigame-v1.md`; checkpoint 0066.
- GATE-14 parcial em 10/12. Faltam Arena de Expulsão, Expedição Cooperativa Temporizada e pacote de aceitação integral.

## 2026-12-04 — Minigame 11/12: Arena de Expulsão

- Ring-out 2D local com quatro animais, três níveis de dificuldade, golpes que acumulam dano e impulso, dash, último sobrevivente e desempate por dano no cronômetro. River Otter tem mobilidade superior; Moss Badger tem mais força e resistência a impulso.
- Tutorial, HUD, vitória/derrota/empate, recorde por criatura/dificuldade, replay, XP e tokens diários idempotentes, entrada `K` e retorno Escape. Três efeitos sonoros originais.
- Import e áudio determinístico, smoke focal, fluxo das onze modalidades, captura OpenGL 1280×720 repetível e inspecionada, `make test` e validadores passaram. `.agent/evidence/knockout-arena-minigame-v1.md`; checkpoint 0067.
- GATE-14 continua parcial em 11/12. Falta Expedição Cooperativa Temporizada e a validação global; nenhum gate aprovado.

## 2026-12-04 — Minigame 12/12: Expedição Cooperativa Cronometrada

- Rota diária determinística de Mosslight com três santuários sequenciais, quatro tipos de objetivo, barra de trabalho conjunto, tempo limite e pontuação. O companion Moss Badger acompanha a criatura selecionada e acelera a cooperação quando está perto.
- Incluídos modo solo com parceiro IA e modo local para dois jogadores (P1 WASD/E; P2 setas/Enter), três dificuldades, vitória/retirada, recorde, replay e recompensas diárias idempotentes. Entrada `J`, retorno Escape, fundo Mosslight e três sons originais.
- Corrigida a suíte de regressão para executar os 12 smokes de minigame. `make test` passou com fluxo de doze cenas, validadores de conteúdo/assets e unit tests; captura OpenGL repetível e revisada. `.agent/evidence/cooperative-expedition-minigame-v1.md`; checkpoint 0068.
- GATE-14 agora tem 12/12 fatias com evidência. Permanece `IN_PROGRESS` até a revisão transversal de qualidade, competitividade e balanceamento; nenhum gate aprovado.

## 2026-12-04 — GATE-14 verificado

- Produzida matriz formal para as 12 modalidades da seção 33, referenciando relatórios, smokes e capturas 1280×720 com SHA-256. `make test` executa os doze smokes e passou com exit code 0; log reproduzível arquivado em `.agent/logs/gate14-minigames-make-test.log`.
- Revisão condicional de competitividade: catálogo sem partidas ranqueadas/matchmaking humano. Provas são locais contra IA, puzzles individuais ou cooperação. Registros são locais por criatura/dificuldade; não foi alegada igualdade competitiva online.
- GATE-14 marcado `VERIFIED` no pacote `.agent/reports/gate-14-minigames-acceptance-v1.md`. Auditoria v14: 1 verificado, 15 em progresso, 5 não iniciados. Limitadores (playtest subjetivo, multiplayer online e balanceamento geral) continuam associados a outros requisitos/gates.

## 2026-12-04 — Auditoria inicial de áudio

- Inventariados 27 WAVs: um tema de exploração de 16 s, uma cama de arena de 8 s e 25 efeitos curtos; manifesto com hashes/proveniência e validator passa.
- GATE-15 continua pendente: requisito de pelo menos 16 faixas compostas não atendido, sem controles separados de bus, nem catálogo completo de combate/elemento/ambiente/vocalizações. Emenda de loop e volume percebido ainda não foram revisados.
- Plano modular e lacunas em `.agent/evidence/audio-catalog-audit-v1.md`; checkpoint 0070. Próxima unidade: biblioteca de música original.

## Camas ambientais de áudio v1

- `tools/generate_audio.py` cria cinco loops de ambiente originais de 12 s: água, vento, chuva, caverna e festival. São WAV mono PCM16/22,05 kHz, síntese periódica sem samples externos, com título/tipo/duração/hash e proveniência no manifesto.
- `AudioSettings` mantém player independente no bus Ambience, troca loops sem sobreposição e deixa seleção headless silenciosa. Corrida aquática escolhe água; circuito aéreo escolhe vento. Arena, bosque e demais minigames limpam o loop contextual anterior; arena mantém sua cama local.
- `tools/validate_audio_catalog.py` valida os cinco eventos, integridade, duração, formato, teto de pico e bordas silenciosas. `make verify-audio-runtime` verifica playback, loop e substituição dos cinco loops em janela virtual. `make test` passou.
- Chuva, caverna e festival ainda não têm cenas próprias; seus assets estão produzidos e validados, mas aguardam integração por contexto. Nenhum gate foi promovido e não há aprovação auditiva subjetiva.

## Paleta de cues elementais v1

- Produzi 12 cues sintetizados distintos para os elementos já definidos e liguei o cue do impacto especial ao elemento ativo da criatura. O manifesto e o validador checam cobertura integral, proveniência, integridade e dados de áudio únicos.
- Smoke focal percorre todos os 12 roteamentos; `make test`, validadores e duas gerações determinísticas passaram. Evidência `.agent/evidence/audio-elemental-cue-palette-v1.md`; checkpoint 0076.
- GATE-15 continua pendente: mixagem e emendas precisam de revisão auditiva, três camas ainda aguardam cenas próprias e outras variações de defesa/esquiva/fusão são trabalho restante.

## Cues separados de fusão v1

- A arena diferencia fusão de classes e fusão de elementos com dois cues originais, timbres próprios e seleção nos respectivos comandos. Validador exige ambas as variantes.
- Smoke focal, geração determinística, `make test`, validadores e `git diff --check` passaram. Evidência `.agent/evidence/audio-fusion-cues-v1.md`; checkpoint 0077.
- Snapshot do Roadmap agora reflete os 16 temas, 29 SFX e cinco camadas ambientes. GATE-15 permanece pendente de variações de defesa/esquiva, integração contextual e avaliação auditiva.

## Variações de defesa e esquiva v1

- Contra-ataque temporizado tem um cue próprio; esquiva para cima/baixo seleciona sons distintos e a esquiva lateral preserva o som anterior. O manifesto e o validador cobrem os três casos.
- Smoke focal, geração determinística duas vezes, `make test`, validadores e `git diff --check` passaram. Evidência `.agent/evidence/audio-defense-dodge-variants-v1.md`; checkpoint 0078.
- GATE-15 continua pendente de contextos reais para as camas/faixas restantes e revisão auditiva de mix, espacialização e emendas.

## Entrada inicial e menu 2D v1

- Configurei `scenes/main_menu.tscn` como cena inicial, com título, cenário Mosslight, quatro retratos animais e navegação real para exploração, arena rápida, corrida terrestre, áudio e sair. A faixa `music_menu_theme.wav` toca neste contexto; Escape retorna da exploração.
- Main-menu smoke cobre os fluxos e `make test` passou. Captura OpenGL 1280×720 foi produzida e inspecionada. Evidência `.agent/evidence/main-menu-entry-v1.md`; checkpoint 0079.
- A seção 34 continua incompleta: vários destinos ainda exigem sistemas jogáveis, detalhados na evidência; GATE global não promovido.


## Hub local dos doze minigames v1

- O menu ganhou acesso a um hub com doze destinos para cenas existentes; cada rota é validada e o smoke inicia Bluecurrent Race, depois retorna ao hub e ao menu.
- Capturas OpenGL 1280×720 do menu e do hub revisadas; `main_menu_smoke`, suíte integral `make test`, validadores e `git diff --check` passaram. Evidência `.agent/evidence/minigames-hub-v1.md`, checkpoint `0080-minigames-hub.md`.
- Isto fecha a navegação local para os minigames. A seção 34 ainda está incompleta; não implica aprovação de gate adicional.


## Coleção local das criaturas v1

- O menu abre uma coleção derivada do catálogo real de quatro espécies e do `ProfileStore`: retratos, classe/elemento, nível, XP, partidas, vitórias e nível do caminho evolutivo. A escolha altera o `GameState` compartilhado.
- Smoke verifica navegação, quatro espécies, progresso, seleção, retorno e limite do botão na viewport. `make test`, validadores e captura OpenGL passaram; capturas do menu e coleção revisadas. Evidência `.agent/evidence/creature-collection-v1.md`, checkpoint `0081-creature-collection.md`.
- Escopo é o roster atual de quatro espécies. Bestiário completo e destinos restantes da seção 34 seguem pendentes.


## Núcleo determinístico do RPG por turnos v1

- Adicionado `scripts/rpg_battle.gd`, um motor de domínio headless para partidas locais de 1×1 a 4×4, lendo atributos do catálogo de espécies e regras versionadas. Inclui iniciativa determinística, ataque single-target, guarda, cura limitada, passagem, validação, nocaute, vitória e hash SHA-256 por estado.
- O smoke cobriu os quatro tamanhos, legalidade de ação/alvo, guarda/cura e replay idêntico. `make test` integral e validadores passaram. Evidência `.agent/evidence/rpg-turn-engine-core-v1.md`, checkpoint `0082-rpg-turn-engine-core.md`.
- É somente o primeiro slice: posicionamento, sinergias, estados, ações coletivas, interface e persistência seguem ausentes; GATE-10 não foi aprovado.


## Formação, proteção e troca de posições no RPG v1

- Cada equipe ocupa até quatro posições 2×2. O elenco usa a retaguarda enquanto a linha frontal estiver viva; elementalist/sharpshooter podem alcançá-la. `legal_targets()` serve regras e futura UI.
- `protect` intercepta o próximo ataque contra um aliado; `swap` troca slots. A proteção expira após a interceptação ou ativação seguinte do protetor. Ações ilegais são rejeitadas sem alterar estado/turno. Parâmetros vêm do JSON versionado.
- Smokes táticos/replay e `make test` passaram. Corrigido teardown do smoke de áudio para encerrar seus players curtos. Evidência `.agent/evidence/rpg-formation-protection-v1.md`, checkpoint `0083-rpg-formation-protection.md`. Estados, sinergias, ambiente, habilidades conjuntas e UI seguem pendentes.


## Estados e sinergias do RPG v1

- `content/rpg_synergies.json` define receitas para fogo+vento, água+vento e guardião+místico, com recursos/custos e alvos. O motor cria sinergias apenas quando há parceiro vivo e recursos disponíveis.
- Burn causa dano no início de duas ativações; dampened reduz os dois próximos golpes; a receita guardião+místico cura e concede guarda. Tick/consumo entram no histórico e no hash de replay. `rpg_battle_smoke` e `make test` integral passaram. Evidência `.agent/evidence/rpg-status-synergy-v1.md`, checkpoint `0084-rpg-status-synergy.md`.
- São três receitas demonstrativas, sem balanceamento global. Ambiente, ações conjuntas, IA, interface, persistência e GATE-10 integral seguem pendentes. O smoke de áudio ainda imprime aviso ObjectDB não fatal; a suíte retorna código 0.


## Ambientes e ações conjuntas do RPG v1

- `content/rpg_environments.json` adiciona Mosslight Grove, Ember Cairn e Floodplain; as regras de combate sobem para `0.4.0`. Cura por afinidade e modificadores de dano elemental são aplicados em campo e por ativação.
- Sinergias exigem participante e parceiro vivos, compatíveis, com recursos/carga disponíveis e slot de formação válido. Ambos pagam energia e uma carga; o histórico e o hash registram os participantes. Smoke combina sinergia/ambiente com interceptação, redução por guarda e tick de status; a vitória é conferida antes de avançar o turno.
- Smokes cobrem todos os modificadores/cura catalogados, custo dos dois aliados, participantes, ação terminal e replay de sinergia em ambiente. `make test` passou integralmente. Evidência `.agent/evidence/rpg-environment-joint-actions-v1.md`, checkpoint `0085-rpg-environment-joint-actions.md`.
- A amostra de ambientes/receitas ainda é pequena e sem balanceamento estratégico validado. IA, interface, seleção/persistência e GATE-10 completo seguem pendentes.


## Fluxo local jogável do RPG v1

- O menu abre `scenes/rpg_battle.tscn`: setup permite escolher tamanho 1×1–4×4, roster único de até quatro criaturas para cada lado e campo. A tela mostra as duas formações 2×2, HP/energia/status, iniciativa e ações/alvos legais; sinergias apontam parceiro e alvo.
- O jogador comanda Blue; Red usa política determinística de prioridade por sinergia, cura, ataque, reposicionamento, guarda e passagem. Alvos legais recebem foco navegável. Resultado tem saída para menu e novo setup.
- Ao terminar, `ProfileStore` registra partida/vitória da equipe azul e XP de quem participou; contribuidores de sinergia contam como participantes. Uma guarda impede repetição por redesenho. Smoke isolou e recarregou o perfil e verificou a recompensa de 125 XP numa vitória ativa 1×1.
- `main_menu_smoke`, `rpg_battle_ui_smoke`, `make test` e validadores passaram. Capturas do menu/setup/formação em 1280×720 foram revisadas. Evidência `.agent/evidence/rpg-playable-battle-flow-v1.md`, checkpoint `0086-rpg-playable-battle-flow.md`.
- Ainda faltam arquivo versionado de replay/histórico, avaliação de equilíbrio da IA, mais espécies/receitas e critérios restantes do GATE-10.

## Ledger de partidas táticas v1

- `scripts/rpg_battle_ledger.gd` persiste partidas encerradas em schema versionado com ID determinístico SHA-256 sobre payload canônico, seed, versões de regras/catálogos, ambiente, equipes, eventos, resultado e hash final. Carga rejeita estruturas inválidas, versões incompatíveis, campos desconhecidos e payloads cujo ID não confere; replay recompõe o resultado a partir das ações na ordem original.
- Ações preservam alvo solicitado e alvo resolvido após proteção. Eventos derivados de ticks são validados e reproduzidos como consequência das ações do motor. O ledger evita duplicação de registros idênticos.
- `ProfileStore` migra para schema 2 e persiste claims de recompensa com partidas/vitórias/XP; a mesma partida não recompensa novamente a mesma criatura após reload. A tela de resultado escreve o ledger antes de encerrar o registro local.
- Smokes de ledger/UI e `make test` passaram. Evidência `.agent/evidence/rpg-battle-ledger-v1.md`, checkpoint `0087-rpg-battle-ledger.md`.
- GATE-10 segue parcial: validação de equilíbrio, mais conteúdo e critérios restantes do RPG ainda não foram satisfeitos.

## Baseline de equilíbrio do RPG

- `scripts/rpg_balance_benchmark.gd` enumera todas as formações ordenadas do roster atual para 1×1–4×4, três ambientes e orientações pareadas de lado; `tools/benchmark_rpg_battle.gd` grava o relatório JSON com versões dos catálogos e digest SHA-256. `make benchmark-rpg-balance` executa a matriz; smoke curto verifica estratos, resultados e reprodutibilidade.
- A matriz de 3.936 partidas foi executada duas vezes com digest idêntico `4b7daedd1e67aa96de96f54b6d1e398067b7879addce04fff81fd582033b7f7d`: 0 timeout/empate; lado Azul 59,48%, Azul 63,25% em 4×4; em 192 espelhos de time idêntico, Azul venceu 186. A comparação aponta o desempate de velocidade `team_id` que põe Azul à frente como fonte estrutural de viés.
- Intervalos Wilson são somente descritivos do conjunto determinístico/exaustivo. Resultados por espécie agregam a vitória do time e não isolam causalidade da criatura, sinergia, slot ou lado. Não foram feitos ajustes de atributos.
- Evidência `.agent/evidence/rpg-battle-balance-v1.md` e checkpoint `0088-rpg-battle-balance-baseline.md`. GATE-10 segue parcial.

## Equidade determinística da iniciativa RPG

- `content/rpg_rules.json` está em `0.5.0`. Em empates de velocidade, a primeira prioridade é derivada da paridade da seed e alterna entre lados a cada rodada; slots mantêm ordem crescente. Replay inclui versão/seed e reexecuta o mesmo estado.
- A matriz de 3.936 confrontos 1×1–4×4 em três ambientes foi repetida com digest `4f399efa6cf3b6e6e6ae2c14db7caad887a59d16a9b0074ca43cbef8b02a077a`. Sem timeout/empate; taxa Azul por tamanho: 50,00%, 49,07%, 50,58%, 49,42% (triagem operacional 45–55%). O baseline anterior permanece versionado em `rpg-battle-balance-v1.json`.
- Evidência `.agent/evidence/rpg-battle-side-fairness-v1.md`, checkpoint `0089-rpg-battle-side-fairness.md`. GATE-10 segue parcial; as diferenças de species/time ainda precisam de políticas variadas e parâmetros RPG separados antes de qualquer calibração.

## Modelo isolado de atributos RPG

- `content/rpg_fighter_profiles.json` define ataque/HP/velocidade por espécie em catálogo versionado, sem mudar atributos compartilhados do roster de arena. O motor exige cobertura exata, IDs únicos e limites; o validador Python aplica os mesmos contratos.
- O estado/hash de batalha e ledger schema 2 registram a versão do perfil. O benchmark agora estratifica por espécie × tamanho × campo/slot e fixa todas as versões relevantes.
- Matriz v3 de 3.936 confrontos repetida com digest idêntico `aaa419e452bda40e46628e0018402c1b50129da5ee8bc3388d69fc0c872f4fcd`; zero timeout/empate; nenhum atributo alterado. Evidência `.agent/evidence/rpg-species-profile-model-v1.md`, checkpoint `0090-rpg-species-profile-model.md`.
- GATE-10 continua parcial. A política única não basta para calibrar espécies; próxima unidade compara políticas de IA distintas em schedules pareados.

## Matriz de políticas táticas RPG

- `scripts/rpg_balance_benchmark.gd` agora executa três políticas determinísticas distintas (`balanced_v1`, `burst_v1`, `guardian_v1`), self-play estratificado e confrontos cruzados com orientações espelhadas usando seed pareada. Cada política está versionada; o relatório fixa também regras, sinergias, ambientes, roster e perfis.
- Matriz de 792 partidas nos quatro tamanhos, três campos e quatro espécies: 0 timeout/empate; 50.113 ações; 2.947 nocautes; média 17,4 rodadas. Taxa Azul por tamanho entre 48,48% e 51,01%. Duas execuções deram digest `85a33015a5a82dd759e59a1c03f1d8887b3954214b0227c2a2902d5c608d9b7a`.
- Resultados por espécie variam entre políticas e pareamentos, e três heurísticas fixas não representam jogo humano. Nenhum atributo foi alterado; evidência insuficiente para calibrar equilíbrio global. Consulte `.agent/evidence/rpg-ai-policy-balance-v1.md`, relatório `.agent/evidence/rpg-battle-balance-v4.json` e checkpoint `0091-rpg-ai-policy-balance-matrix.md`.
- `rpg_battle_balance_smoke`, `rpg_battle_smoke` (paridade de hash normal/rápido) e `make test` passaram. GATE-10 permanece parcial.

## Menu: créditos e apoio local

- O menu abre créditos com a versão real do Godot e proveniência do conteúdo do repositório; “Support the project” salva notas de feedback sob `user://community/feedback/`, sem conexão externa.
- `main_menu_smoke` valida painel, fechamento por Escape e gravação/leitura do texto; `make test` e captura 1280×720 passaram. Evidência `.agent/evidence/menu-credits-support-v1.md`, imagem `.agent/evidence/main-menu-credits-support-1280x720.png`, checkpoint `0092-menu-credits-support.md`.
- Esta unidade não encerra a seção 34: continuar/novo mundo, arena competitiva, laboratório e multiplayer/servidores comunitários permanecem pendentes.

## Continuar e Novo mundo

- `WorldSession` autoload usa save schema 1 para guardar geração, seed procedural, área e posição atual. Continue restaura seed/posição e fica desabilitado sem save válido. New World confirma a substituição do save e cria nova geração/seed sem tocar perfil, inventário ou XP.
- A seed dirige o hash espacial de Mosslight. Smokes de menu/exploração e `make test` passaram; captura revisada em `.agent/evidence/main-menu-continue-new-world-1280x720.png`. Evidência `.agent/evidence/continue-new-world-v1.md`, checkpoint `0093-menu-continue-new-world.md`.
- Limite: só há a região Mosslight atual e o checkpoint do jogador; não registrar este sistema como mundo aberto completo, persistência de NPCs/missões ou GATE-09/12 verificado.

## Entrada da Arena Competitiva pelo menu

- “Competitive Arena” define uma solicitação transitória no `GameState`; a arena abre diretamente o rascunho local normalizado existente, sem passar pelo modo rápido/casual. O smoke inicia o trial e verifica restauração ao sair; o smoke de loadout cobre simetria/normalização e combate.
- `main_menu_smoke`, `competitive_borrowed_loadout_smoke` e `make test` passaram; captura revisada `.agent/evidence/main-menu-competitive-arena-1280x720.png`. Evidência `.agent/evidence/competitive-arena-menu-entry-v1.md`, checkpoint `0094-menu-competitive-arena-entry.md`.
- Multiplayer e servidores ainda não existem como destinos jogáveis. GATE-07 segue sem aceitação global.

## Entrada do Combat Lab

- “Combat Lab” entra diretamente no Free Training já implementado, com dummy real, recuperação e HUD de treino; sai para exploração e menu. Nenhuma recompensa é concedida e o perfil permanece inalterado.
- `main_menu_smoke`, `team_arena_smoke`, `make test` e captura OpenGL revisada passaram. Evidência `.agent/evidence/combat-lab-entry-v1.md`, imagem `.agent/evidence/main-menu-combat-lab-1280x720.png`, checkpoint `0095-menu-combat-lab-entry.md`.
- A rota pública do treino está pronta; isso não conclui a automação integral da seção 25. Multiplayer e servidores comunitários continuam ausentes.

## Multiplayer local pelo menu

- “Multiplayer · Local Co-op” inicia a expedição já existente em Local Duo; P1 usa WASD/E e P2 setas/Enter. O tutorial fica visível antes de começar, e Escape mantém o retorno por exploração/menu.
- Smokes de menu e expedição, `make test` e captura OpenGL revisada passaram. Evidência `.agent/evidence/local-multiplayer-entry-v1.md`, captura `.agent/evidence/main-menu-local-multiplayer-1280x720.png`, checkpoint `0096-main-menu-local-multiplayer.md`.
- Entrega somente local; sala privada online, endereço, matchmaking, reconexão e servidores comunitários continuam ausentes. Não aprovar GATE-07.

## Contrato binário inicial de rede — `AW` v1

- Registrei ADR-001 após confrontar as seções 36, 37 e 41 da especificação: a primeira unidade só define o framing comum. O envelope contém magic `AW`, versão, kind, sequência não nula, comprimento big-endian e payload máximo de 1024 bytes. Go e GDScript validam o mesmo vetor literal `41570102000000010003616263`.
- A página oficial do Go forneceu o arquivo Linux x86-64 1.27.4 e SHA-256 `7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840`; o arquivo baixado passou `sha256sum -c`. Toolchain instalado fora do repositório em `/home/meada/.local/share/anima-wilds/toolchains/go1.27.4`.
- Testes focais Go e Godot passaram e `make test GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go` passou integralmente na repetição. A primeira execução terminou no aviso de recurso do `audio_effects_smoke`; o teste isolado e a segunda suíte completa passaram.
- Ao fim da unidade 0097 não havia transporte; a unidade 0098 implementa handshake WebSocket restrito a loopback. Autenticação, TLS, rate limit remoto, validação/autoridade de combate, snapshots, reconexão e persistência online permanecem ausentes. GATE-07 permanece parcial. Ver `.agent/evidence/network-protocol-contract-v1.md`.

## Lobby de sala apenas local — unidade 0098

- Adicionei `server/cmd/lobby` e `server/internal/lobby`, com endpoint `/ws` sobre WebSocket binário, `Hello/HelloAck`, `CreateRoom/JoinRoom`, `RoomReady`, `Error` e `Ping/Pong`. IDs são estáveis na vida da instância (`room-000001`); sessões usam ID aleatório efêmero. O servidor liga somente em loopback e rejeita `0.0.0.0`/endereços públicos.
- Limites configurados: 32 conexões, 64 salas, 8 sessões por sala, mensagem WebSocket <=1034 bytes, leitura 30 s e escrita 5 s. Desconexões removem a sessão e salas vazias. Godot só inicia `ws://127.0.0.1`, `ws://localhost` ou `[::1]`, limita buffers/filas e confere sequência e schemas de resposta.
- Dependência Go fixada em `github.com/coder/websocket v1.8.15`, com `go.sum`. `network_lobby_smoke.gd` usa dois peers Godot e um servidor Go real para completar o fluxo. Testes adversariais Go cobrem ID/Hello inválidos, sequência repetida, sala desconhecida, limite de 33ª conexão e bind wildcard.
- `go test -race -count=1 ./...`, `make network-lobby-smoke` e `make test GO=...` passaram. O smoke de áudio foi ajustado para liberar imediatamente o overlay de teste e a arena ao sair, sem alterar código de áudio de produção.
- Na unidade 0098, esse lobby era somente uma prova de transporte local, sem gameplay. A unidade 0099 acrescentou um minijogo cooperativo autoritativo independente, descrito abaixo; nenhum deles é servidor comunitário, pode ser exposto à rede ou aprova GATE-07.

## Recorte cooperativo autoritativo — unidade 0099

- `AW` v2 acrescenta Start/Input/Snapshot/Result mantendo o envelope e os kinds v1 do lobby. Go e GDScript validam versões e kinds por versão. A sala de gameplay exige dois participantes e sessão vinculada aos slots; IDs de input e sequências são monotônicos, ações e payloads inválidos são rejeitados.
- O servidor Go executa `coop-seed-grove-v1` a 60 Hz em tabuleiro 8×8, com seed aleatória por partida e geração xorshift64 reprodutível. Cada slot tem no máximo um input pendente por tick; a aplicação de slot 0 e slot 1 segue ordem fixa. Snapshots saem a 10 Hz, incluem estado e hash SHA-256 canônicos; replay da sequência de comandos reproduz o hash final. Vitória coleta quatro sementes com contribuição de ambos, o limite é 90 s e desconexão aborta.
- `network_lobby_smoke.gd` usa dois clientes Godot e o servidor Go real até resultado terminal. `network_coop_lab_smoke.gd` verifica a representação 2D dos snapshots/resultados. A interface de desenvolvimento está em `scenes/network_coop_lab.tscn`; não está no menu nem inicia um servidor empacotado. Não há XP, moeda ou alteração de perfil.
- Evidência: `.agent/evidence/network-authoritative-coop-v1.md`; checkpoint `.agent/checkpoints/0099-authoritative-coop.md`. `make test GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go` e `go test -race -count=1 ./...` passaram.
- Escopo ainda experimental e apenas loopback: não há combate/RPG autoritativo, matchmaking, sessão remota, TLS, autenticação, rate limit, reconexão, persistência de rede, menus/launcher ou integração de recompensa. GATE-07 e o minijogo cooperativo integral permanecem parciais.

## Menu e processo local empacotado — unidade 0100

- O menu abre `Network Co-op Lab · Local`. Ao entrar, o autoload identifica Linux x86-64 ou Windows x86-64, extrai o binário Go incluído para `user://network_server/`, marca-o executável em Unix e o inicia em `127.0.0.1` numa porta livre. Prontidão exige arquivo temporário de endereço e resposta HTTP 200 em `/healthz`; erros de extração/início/timeout ficam visíveis no laboratório e o processo escreve log local.
- Para sair do laboratório, o cliente faz POST local com bearer token aleatório de 256 bits; o Go compara o token em tempo constante e encerra o HTTP server/simulação. Timeout usa encerramento forçado de contingência. Nenhum endpoint de servidor público foi introduzido. `make test` agora constrói também os executáveis do servidor para Linux/Windows x86-64; o cliente não chama Go em runtime.
- Artefatos: `server/packaged/linux-amd64/anima-wilds-lobby.bin` e `server/packaged/windows-amd64/anima-wilds-lobby.exe`. Hashes SHA-256 em `.agent/evidence/network-coop-lab-menu-packaging-v1.md`.
- Menu, start/health/stop, co-op 2D, dois clientes e `make test` passaram. `go test -race -count=1 ./...` passou. Windows foi cross-compiled e identificado como PE x86-64; execução/integração nativa Windows ainda não foi verificada.
- Esta é uma ferramenta de desenvolvimento local para o primeiro minijogo. Não implementa jornada de autenticação/conexão remota/reconexão, arena ou RPG online, hospedagem comunitária, matchmaking, métricas de capacidade, SQLite, distribuição final do cliente ou GATE-07.

## Harness de falhas e reinício cooperativo — unidade 0101

- Um proxy WebSocket exclusivo dos testes injeta atrasos/jitter reproduzíveis derivados da sequência dos frames de input; um tick omite deliberadamente novas ações. O servidor aplica tick manualmente, e ambos os clientes observam tick 6, IDs `[2,2]` e o hash fixo `7fd1a834afb203a74ca32e1445aa00017d4ca291017f93d7755cb9c697b97463`.
- O caso fecha abruptamente o host e valida que o jogador restante recebe `Result(aborted)` com o hash terminal do servidor. Cada slot recebe no `Start` um token aleatório de uso único. Uma nova conexão pode recuperar o mesmo resultado terminal enquanto a sala ainda estiver viva; o replay do frame com sequência repetida encerra a conexão, e o replay do token numa sessão válida nova é rejeitado. Duas sessões novas criam sala e recebem o mesmo estado inicial de uma partida reiniciada.
- Dez repetições com seed e agenda fixas passaram. `go test ./...`, `go test -race ./...`, protocolo Godot e importação do projeto passaram. Os executáveis locais Linux/Windows foram reconstruídos; Windows segue sem teste nativo. A suíte integral `make test` passou depois da unidade 0102 e validou o estado combinado.
- Limite da prova: isto recupera somente o resultado terminal de aborto; não retoma partida ativa, estado/input em trânsito nem a identidade da mesma sessão. Atraso/jitter é aplicado a frames WebSocket no relay de teste; a ação omitida é uma perda no nível do input. TCP/WebSocket continua confiável e este teste não injeta perda de pacote IP, oscilação real de RTT, NAT ou competição em rede aberta. Não aprova GATE-07.

## Rate limit por sessão — unidade 0102

- Cada cliente de lobby/game tem token bucket isolado com burst de 180 mensagens e reposição de 120/s; input atual de até 60 Hz cabe no orçamento. Excesso recebe `Error(rate_limited)` e encerra a conexão. O timeout de leitura ociosa permanece em 30 s. O bind segue loopback-only.
- Testes determinísticos verificam burst, refill, limite máximo, isolamento, erro explícito/fechamento no WebSocket; o smoke de dois clientes confirma que lobby e partida normal continuam operacionais. `go test ./...`, `go test -race ./...`, rate-limit smoke repetido 10×, smoke Godot de dois clientes e reconstrução dos binários Linux/Windows passaram. Windows não foi executado nativamente.
- Após a integração do limitador, `make test GO=<Go 1.27.4> GODOT=<Godot 4.6.1>` passou integralmente: testes de rede, smokes do jogo, fluxo de cenas, validadores de assets/áudio/conteúdo e benchmark unit. Este limite protege o protótipo de loops/rajadas acidentais, sem autenticação de conta, TLS, quota global por IP, defesa contra distribuição de origem ou segurança de host público. Não aprova GATE-07. Evidência `.agent/evidence/network-session-rate-limits-v1.md`.

## Orientação de alvo do AI-only — unidade 0103

- O AI azul agora orienta o corpo pelo alvo ativo antes de avaliar hitbox/ataque; isso evita que a orientação de movimento anterior fique obsoleta depois de os atores se cruzarem. Smoke testa o alvo à esquerda e à direita.
- A matriz AI-only de seis pares × duas orientações foi refeita duas vezes com hash idêntico: 12/12 concluídas, sem timeout, 3 pares espelhados e 3 ainda com vitória vermelha em ambos os lados. A mesma matriz depois da correção teve JSON e resultados idênticos; portanto a orientação antiga não era a causa da assimetria principal.
- `ai_only_smoke` e `make test` integral passaram. Evidências `.agent/evidence/ai-mirror-matrix-v2.md` e `.agent/evidence/ai-mirror-matrix-v2.json`. O diagnóstico não aprova GATE-05; próximo passo é comparar o primeiro tick divergente por criatura e por fase de ataque antes de qualquer ajuste de atributos.

## Trace de divergência AI-only espelhada — unidade 0104

- A primeira coleta revelou que a IA vermelha aplicava o custo do especial antes da regeneração/atualização de cooldown daquele tick, enquanto o comando azul era aplicado depois. Em AI-only, o rival agora agenda esse especial e resolve a intenção no estágio pós-recursos/cooldowns.
- O novo trace roda três pares base espelhados lado a lado até o fim, compara estado canônico por criatura a cada tick e registra decisões/eventos em torno da primeira divergência. Duas execuções foram idênticas, SHA-256 `75c58dc858b0990d2c5b166877066f73c96cfa23fbe70527a546415218a7026f`.
- Primeiro estado divergente: Ember/River no tick 25 durante impacto/interrupção de especiais; Ember/Amber no tick 21 junto a especial de Amber e início do especial de Ember; River/Amber no tick 20 junto a especial de Amber e interrupção de River. `ai_only_smoke` passou.
- `make test GO=/tmp/anima-go/go/bin/go GODOT=/home/meada/.local/bin/godot` passou com saída 0 após a alteração. Nas três lutas pareadas, Red ainda vence ambas as orientações. O trace localiza a divergência, mas não demonstra a causa terminal nem equilíbrio. Sem ajuste de atributos e sem aprovação de GATE-05. Evidência `.agent/evidence/ai-mirror-divergence-trace-v1.md/json`; checkpoint `.agent/checkpoints/0104-ai-mirror-divergence-trace.md`.

## Paridade de efeitos especiais AI-only — unidade 0105

- Corrigi duas diferenças concretas entre os caminhos de especial por equipe: o status Vento `push` vermelho usava sinal oposto ao azul, e o azul excluía o limite exato de alcance enquanto o vermelho o incluía. Smokes agora comparam o deslocamento canônico de Ember Fox como alvo do especial de Amber Beetle e acertam o limite de alcance nos dois lados.
- A intenção do especial vermelho AI-only agora ativa após o consumo da intenção azul e antes do avanço das fases especiais. O custo/cooldown também usa os recursos já atualizados naquele tick.
- `ai_only_smoke` e `make test GO=/tmp/anima-go/go/bin/go GODOT=/home/meada/.local/bin/godot` passaram. Trace e matriz completa foram repetidos duas vezes. A matriz fechou 12/12 (zero unresolved), mas ainda tem três pares invariantes e três Red/Red; quantidade inalterada. SHA JSON `4df2d478b0987a5ebb5291de65f13d9fc33ca40880888c512c485f90ecbc7b08`.
- Em Ember/Amber e River/Amber, a primeira divergência de posição foi eliminada e resta divergência no estado de especial no tick de interrupção; Ember/River ainda diverge em múltiplos estados no impacto. O resultado terminal segue sem causa isolada e sem ajuste de atributos. Sem aprovação de GATE-05. Evidência `.agent/evidence/ai-special-mirror-parity-v1.md`, trace `.agent/evidence/ai-mirror-divergence-trace-v2.json`, matriz `.agent/evidence/ai-mirror-matrix-v3.json`, checkpoint `.agent/checkpoints/0105-ai-special-mirror-parity.md`.

## Ordem de interrupção simultânea AI-only — unidade 0106

- Trace temporal confirmou que o avanço Blue → Red permitia que o primeiro impacto cancelasse o especial adversário que também cruzava o impacto naquele tick. Isso retirava contato de uma das criaturas, portanto era uma diferença de resultado, não apenas de fase serializada.
- O caminho AI-only agora avança ambos os relógios e resolve ambos os impactos prontos no mesmo tick; esses impactos simultâneos não se interrompem entre si. Smokes testam as duas orientações Amber/Ember e ambos os acertos.
- `ai_only_smoke`, trace de três pares × duas repetições e matriz × duas repetições passaram com saídas idênticas. Matriz: 12/12 concluídas, 0 unresolved, 3 pares side-invariant e 3 ainda Red/Red. Não aprova equilíbrio nem GATE-05.
- A suíte `make test` integral não foi executada nesta unidade devido a processos Godot preexistentes de RPG balance e cliente de rede ainda ativos no workspace. Evidência `.agent/evidence/ai-mirror-special-interrupt-order-v1.md`, trace v3, matriz v4 e checkpoint 0106.

## HP primário autoritativo por combatente — unidade 0107

- O HP dos lutadores primários passou a ser armazenado no registro do combatente nas equipes. `player_hp` e `rival_hp` são propriedades de compatibilidade sincronizadas com esse registro; a consulta genérica `_combatant_hp` não distingue ator por nó Blue/Red.
- `team_arena_smoke`, `ai_only_smoke` e `arena_smoke` passaram via verificador Godot. Cobertura inclui sincronização bidirecional, reset, tamanhos locais e eliminação/rematch.
- A suíte completa não foi executada nesta unidade por processos Godot preexistentes ainda ativos. Esta alteração é parcial: outros estados seguem em aliases, e GATE-08 permanece aberto. Evidência `.agent/evidence/primary-health-team-state-v1.md`; checkpoint 0107.

## Energia primária autoritativa por combatente — unidade 0108

- As reservas dos combatentes primários agora são armazenadas nos registros de equipe; `player_energy`/`rival_energy` seguem como propriedades de compatibilidade. O hash canônico de equipe inclui energia por ator.
- `team_arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram via `tools/run-godot-check.sh` em Godot 4.6.1.
- `make test` integral permanece sem execução nesta unidade devido aos processos Godot RPG balance e network client que continuam ativos. Ataques, cooldowns e estados restantes ainda dependem de aliases; GATE-08 aberto. Evidência `.agent/evidence/primary-energy-team-state-v1.md`; checkpoint 0108.

## Cooldown de ataque primário em estado de equipe — unidade 0109

- O cooldown de ataque de cada primário agora é armazenado no registro do combatente (`attack_cooldown`); `player_attack_cd` e `rival_attack_cd` mantêm compatibilidade. O hash por equipe já cobre esse campo.
- Smokes de equipes, determinismo e AI-only passaram via verificador Godot 4.6.1, com logs preservados.
- Estados de fase de ataque e outros aliases continuam pendentes. `make test` integral não foi executado nesta unidade devido a processos Godot preexistentes; GATE-08 não aprovado. Evidência `.agent/evidence/primary-attack-cooldown-team-state-v1.md`; checkpoint 0109.

## Temporização primária de ataque em estado de equipe — unidade 0110

- Elapsed/duration dos ataques primários e startup/active azul agora vivem nos registros de combatente; aliases de compatibilidade preservam o acesso atual. A assinatura determinística por equipe contém os valores novos.
- Smokes de equipe, arena central, replay fixo e AI-only passaram via verificador Godot 4.6.1. Timings e fórmulas de combate foram preservados.
- Estados de ataque restantes ainda usam aliases por lado. A suíte integral não foi executada por processos Godot preexistentes ativos; GATE-08 continua aberto. Evidência `.agent/evidence/primary-attack-timing-team-state-v1.md`; checkpoint 0110.

## Flags, tipo e combo do ataque primário em estado de equipe — unidade 0111

- Flags `pending/resolved/connected`, tipo pesado e direção azul, escala de dano e passo de combo dos dois lados agora são gravados nos registros primários; aliases legados mantêm a interface de combate. A assinatura determinística inclui todos esses campos.
- `team_arena_smoke` comprovou escrita via alias e leitura via registro, leitura após escrita direta no registro, mudança no hash e valores após reset. Também passaram `arena_smoke`, `combat_determinism_smoke` (replays fixos 1v1/equipe/FFA/sobrevivência/boss/treino/co-op) e `ai_only_smoke` em Godot 4.6.1.
- Logs e hashes estão em `.agent/evidence/primary-attack-flags-*-smoke-v1.txt`. A suíte integral `make test` não foi executada enquanto processos Godot preexistentes permanecem ativos. Defesa/estados ainda não foram migrados; GATE-08 permanece aberto. Checkpoint `.agent/checkpoints/0111-primary-attack-flags-team-state.md`.

## Defesa, status e recuperação primários em estado de equipe — unidade 0112

- Guarda azul, dicionários de status dos dois primários, stagger, hitstun, knockdown e invulnerabilidade de recuperação agora são campos dos registros de combatente, acessíveis pelos aliases existentes. A assinatura da equipe registra guarda e stagger; os demais campos e statuses já eram representados e continuam cobertos.
- `team_arena_smoke` passou com sincronização nos dois sentidos, alteração de hash e reset. Também passaram `impact_state_smoke`, `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` em Godot 4.6.1.
- Uma tentativa inicial do smoke focal detectou indentação incorreta nos setters de status; a execução foi interrompida, o parse corrigido e o smoke repetido com PASS. A suíte integral `make test` não foi executada devido a processos Godot preexistentes. GATE-08 permanece aberto. Evidência `.agent/evidence/primary-defense-status-team-state-v1.md`; checkpoint `.agent/checkpoints/0112-primary-defense-status-team-state.md`.

## Fases e cooldown de especial primário em estado de equipe — unidade 0113

- Cooldown, elapsed/duration, janela azul de startup/active, pending e flash visual do especial azul, além de cooldown/fase/duration/pending do especial vermelho, agora são campos dos registros primários. Aliases existentes preservam chamadas de gameplay. A assinatura determinística inclui esses campos.
- `team_arena_smoke` verificou sincronização nos dois sentidos, hash e reset; `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram, incluindo resolução/interrupção dos especiais e lutas espelhadas.
- O primeiro smoke focal encontrou que o reset não zerava startup/active do especial; acrescentei os resets e a execução repetida passou. `make test` integral não executado enquanto há processos Godot preexistentes ativos. GATE-08 permanece aberto. Evidência `.agent/evidence/primary-special-team-state-v1.md`; checkpoint 0113.

## Dash e cooldown de projétil primários em estado de equipe — unidade 0114

- Cooldown/invulnerabilidade/elapsed/duração visual/direção/pêndencia do dash azul e cooldown de projétil dos dois lados agora vivem nos registros primários com aliases de compatibilidade. Estado vetorial e timers foram incluídos na assinatura de cada combatente; a lista dinâmica de projéteis continua na assinatura global já existente.
- `team_arena_smoke`, `arena_smoke` e `class_mechanics_smoke` passaram para estado/reset, deslocamento de dash e esquiva; `ai_only_smoke` passou com colisões reais de projéteis azuis/vermelhos; `combat_determinism_smoke` passou com replays fixos.
- A suíte `make test` integral não foi executada enquanto processos Godot preexistentes estão ativos. GATE-08 permanece aberto. Evidência `.agent/evidence/primary-movement-projectile-team-state-v1.md`; checkpoint 0114.

## Locomoção, salto e contra-ataque primários em estado de equipe — unidade 0115

- Estado ativo de corrida, altura/velocidade/gravidade de salto, aterrissagem, janela de contra e flash de contra agora vive no registro azul. Aliases preservam controles e HUD. A assinatura de equipe cobre esses valores.
- `team_arena_smoke` comprovou sincronização bidirecional, alteração do hash e reset; `arena_smoke` validou corrida, salto, ataques aéreos e counters; `combat_determinism_smoke` e `ai_only_smoke` passaram.
- `make test` integral não executado por processos Godot preexistentes ativos. GATE-08 permanece aberto. Evidência `.agent/evidence/primary-locomotion-team-state-v1.md`; checkpoint 0115.

## Orientação e animação dos primários em estado de equipe — unidade 0116

- Facing azul/vermelho, ataque restante, hit-flash/elapsed e estado/tempo de animação agora são aliases de campos primários. A assinatura inclui orientação, estado de animação e timers de combate/apresentação; `animation_time` fica no registro mas fora do hash simulado por avançar no relógio de renderização.
- `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram. O primeiro replay multirrate revelou dependência do frame rate ao hashear `animation_time`; removi esse campo do hash sem removê-lo do registro e as repetições 60/144 Hz passaram.
- `make test` integral não executado por processos Godot preexistentes. GATE-08 aberto. Evidência `.agent/evidence/primary-orientation-animation-team-state-v1.md`; checkpoint 0116.

## Relógios de dano contínuo primários em estado de equipe — unidade 0117

- Os acumuladores de tick de burn azul/vermelho agora pertencem aos registros primários; aliases e cadência/dano existentes foram mantidos. A assinatura de equipe já cobre `burn_tick`, agora preenchido para os primários.
- `team_arena_smoke` verificou sincronização/hash/reset e dano de 2 HP por lado ao acumular um segundo; `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` também passaram.
- A primeira execução do smoke encontrou variáveis de HP sem tipo explícito no teste; a anotação foi corrigida e a repetição passou. `make test` integral não executado por processos Godot preexistentes; GATE-08 aberto. Evidência `.agent/evidence/primary-status-damage-ticks-team-state-v1.md`; checkpoint 0117.

## Stacks de classe primárias em estado de equipe — unidade 0118

- Stacks de Berserker azul/vermelho agora são campos dos registros primários, com aliases compatíveis e inclusão na assinatura por equipe.
- `team_arena_smoke` verificou sincronização bidirecional, mudança de hash e reset; `class_mechanics_smoke` passou para as 12 classes e ganho de stack em impacto especial; arena, replay fixo e AI-only também passaram.
- `make test` integral continua sem execução devido a processos Godot preexistentes ativos. GATE-08 aberto. Evidência `.agent/evidence/primary-class-stacks-team-state-v1.md`; checkpoint 0118.

## Evolução e fusões primárias em estado de equipe — unidade 0119

- Flags `evolved` azul, `class_fused` e `element_fused` dos lados azul/vermelho agora são campos primários; aliases antigos e regras de fusão permanecem. A assinatura de equipe inclui a forma e fusões por combatente.
- `team_arena_smoke` verificou sync bidirecional/hash/reset; `arena_smoke`, `class_mechanics_smoke`, `combat_determinism_smoke` e `ai_only_smoke` passaram, cobrindo evolução e uso real de fusões.
- `make test` integral não executado por processos Godot preexistentes ativos. GATE-08 aberto. Evidência `.agent/evidence/primary-loadout-flags-team-state-v1.md`; checkpoint 0119.

## Espécie ativa e participação do primário em estado de equipe — unidade 0120

- `player_species_index` agora é um alias para `fighter_index` do combatente primário azul, com fallback durante o setup antes da criação da equipe. `player_has_engaged` agora é um alias para `engaged` no mesmo registro. A seleção e a participação entram na assinatura determinística.
- `team_arena_smoke` verificou fallback, sync nos dois sentidos, hash e reset. Também passaram `arena_smoke` (seleção/evolução, XP e registro de vitória), `combat_determinism_smoke`, `class_mechanics_smoke` e `ai_only_smoke` em Godot 4.6.1.
- O primeiro parse do smoke falhou por inferência de tipo no novo teste; o índice foi tipado explicitamente e a repetição passou. `make test` integral não executado com processos Godot preexistentes ativos. GATE-08 permanece aberto. Evidência `.agent/evidence/primary-species-engagement-team-state-v1.md`; checkpoint `.agent/checkpoints/0120-primary-species-engagement-team-state.md`.

## Inventário do estado de arena — unidade 0121

- Auditoria estática separou campos canônicos dos combatentes, entradas registradas por tick, simulação global compartilhada, sistemas de modo/orquestração e estado de apresentação/derivado.
- Candidato residual identificado: `guard_input_held` é uma trava persistente para detectar início de defesa e abrir contra; é atualizada antes do retorno por hitstop, limpa no reset e ainda não aparece na assinatura nem no registro do primário. A próxima unidade migra somente essa trava, mantendo a ordem existente.
- Sem alteração de gameplay ou aprovação de gate. Evidência `.agent/evidence/primary-runtime-state-inventory-v1.md`; checkpoint `.agent/checkpoints/0121-primary-runtime-state-inventory.md`. GATE-08 aberto.

## Latch de entrada de defesa primário em estado de equipe — unidade 0122

- `guard_input_held` agora é alias de campo do primário azul e integra a assinatura determinística; fallback anterior à equipe e reset foram preservados. A latch ainda é atualizada antes da saída antecipada durante hitstop.
- `team_arena_smoke` verificou sincronização bidirecional, hash e reset. `arena_smoke` cobriu hold durante hitstop sem contra duplicado, release e novo press; replay determinístico, classes e AI-only também passaram.
- `make test` integral não executado enquanto há processos Godot preexistentes ativos. GATE-08 permanece aberto. Evidência `.agent/evidence/primary-guard-input-latch-team-state-v1.md`; checkpoint `.agent/checkpoints/0122-primary-guard-input-latch-team-state.md`.

## Duelo de arena local P1/P2 — unidade 0123

- Novo botão `LOCAL 2P` inicia duelo offline 1x1. O P2 controla o lado vermelho por setas/J/K/L/I/U; P1 mantém as ações de arena e usa WASD para não compartilhar as setas. Movimento, defesa, ataques leve/pesado, especial e dash P2 passam pela simulação. O log de replay registra entrada/comandos P2 e o hash contém modo/estado local.
- O modo produz resultado Player 1/2 sem gravar XP single-player. Rematch mantém o modo. Defesa frontal reduz dano e bloqueia status/aplicações especiais.
- PASS: `team_arena_smoke`, `arena_smoke`, `combat_determinism_smoke` (replay local P1/P2 duas vezes), `class_mechanics_smoke` e `ai_only_smoke`. Captura 1280×720 inspecionada. Evidência `.agent/evidence/local-two-player-arena-v1.md`; checkpoint `.agent/checkpoints/0123-local-two-player-arena.md`.
- Limitações: teclado físico e gamepad P2 não validados; remapeamento conflitante não coberto. `make test` integral adiado por processo Godot de balanceamento preexistente. Multiplayer online, equipes mistas e o restante da matriz de modalidades continuam em aberto. GATE-08 permanece aberto.

## Equipes locais mistas P1/P2 + bots — unidade 0124

- O botão local agora percorre 1v1 humano, 2v2 local (P1 + bot contra P2 + bot) e saída para arena padrão. As ações humanas continuam independentes; os dois suportes usam agentes autônomos e permanecem parte do estado determinístico.
- `team_arena_smoke` cobriu a transição, entradas, atuação dos suportes, reset/rematch e ausência de recompensa single-player. `combat_determinism_smoke` repetiu o replay misto e comparou logs por tick/hash final. Ambos passaram. Captura OpenGL 1280×720 inspecionada.
- Ainda não há seleção arbitrária de vagas humanas/bots nem partida online mista. `make test` integral adiado por processo Godot preexistente PID 273373. GATE-08 continua aberto. Evidência `.agent/evidence/local-mixed-player-bot-teams-v1.md`; checkpoint `.agent/checkpoints/0124-local-mixed-player-bot-teams.md`.

## Núcleo autoritativo de arena no servidor — unidade 0125

- Novo pacote Go `server/internal/simulation/arena` implementa um ruleset 1v1 server-owned de 60 Hz com roster aprovado, sequência por sessão, um input por tick, movimento, ataques leves/pesados/especiais, guarda, dash, KO/timeout, snapshots hasheados e replay.
- O smoke verifica os perfis contra `content/arena_roster.json`; suíte Go completa, teste com race detector e `go vet` passaram.
- Trata-se de engine sem transporte: protocolo, lobby, integração Godot, desconexão/reconexão, regras avançadas e equipes ainda não estão ligados. Arena online não está entregue; GATE-08/GATE-09 abertos. Evidência `.agent/evidence/network-authoritative-arena-sim-v1.md`; checkpoint `.agent/checkpoints/0125-authoritative-arena-simulation.md`.

## Contrato AW v3 para arena — unidade 0126

- Adicionados framing/kinds AW v3 (13–16) e schemas de start, input, snapshot e resultado. Go e GDScript compartilham vetor golden; payloads de input rejeitam atributos enviados pelo cliente. `NetworkClient` tem métodos base para start e input de arena.
- PASS: suíte Go, `go vet`, `network_protocol_smoke` e smoke de regressão v2 com dois clientes.
- O lobby ainda não integra v3; a arena continua indisponível online e GATE-09 permanece aberto. Evidência `.agent/evidence/network-authoritative-arena-protocol-v3-v1.md`; checkpoint `.agent/checkpoints/0126-authoritative-arena-protocol-v3.md`.


## Arena online autoritativa — integração de sala v1

- O servidor Go liga AW v3 às salas locais: somente o host inicia uma partida 1v1, cada slot aceita inputs sequenciados do participante dono, o loop fixo de 60 Hz publica snapshots autoritativos e resultados, e a desconexão aborta explicitamente a luta. O host recebe agora uma atualização de lotação quando o segundo participante entra.
- `NetworkClient` envia Start/Input, reconhece IDs pelo snapshot, e valida eventos v3. O schema Godot aceita números JSON apenas quando representam valores integrais; os dois clientes reais do smoke loopback recebem o mesmo hash. A cooperação v2 manteve snapshot a cada seis ticks.
- `make network-arena-smoke` executa a regressão Go focada e dois clientes Godot contra lobby temporário em loopback. Go `test ./... -count=1 -v`, `test -race ./... -count=1`, `vet ./...`, `network_protocol_smoke`, arena v3 de dois clientes e lobby v2 passaram. Evidências em `.agent/evidence/network-authoritative-arena-lobby-*`.
- Limites: não existe ainda uma cena visual jogável para a arena online, conexão pública/Internet, identidade persistente, reconexão durante partida, modos mistos ou integração do moveset completo da arena local. GATE-08/GATE-09 não estão aprovados. A segurança de 1.0 foi ajustada por instrução do proprietário para um nível prático e proporcional a jogo de PC; proteções básicas continuam obrigatórias, sem auditoria independente/hardening empresarial.


## Cena de arena online 2D e ambiência Mosslight — unidade 0128

- Criada `scenes/network_arena.tscn` com lobby integrado, endereço local, criar/entrar em sala, host-start, controles WASD/setas + J/K/L/Shift/Space, status de conexão/erro, resultado autoritativo e interpolação visual entre snapshots. Ao iniciar, o foco sai dos controles de texto para que os comandos de luta funcionem. A rede permanece loopback-only nesta fatia.
- `scripts/network_arena_visual.gd` reutiliza o roster aprovado e as tiras de idle originais; a cena mostra Ember Fox/Moss Badger, arena florestal desenhada em 2D, HP/energia, facing e marcador do slot local. Captura OpenGL 1280×720 revisada; o snapshot da captura é sintético e serve só à composição visual.
- A rota `Network Arena · Local` está no menu principal. `make network-arena-smoke` valida a simulação/lobby, dois clientes Godot AW v3 (Start não-host rejeitado, inputs ACK, hash compartilhado, aborto por desconexão) e uma segunda vez com o servidor Linux empacotado iniciado automaticamente. Os binários Linux/Windows foram reconstruídos e a modalidade funciona com o servidor distribuído embutido.
- Em uma linha independente, foi gerada uma ambiência original Mosslight de 12 s por `tools/generate_audio.py --only`, registrada no manifesto e selecionada pela exploração através do bus Ambience. Hash repetido do WAV: `6608b1e20c6161260401658be6efdb057e09c02735e29cda9c2e62569233a848`. Validação do catálogo e smokes de entrada/saída/playback passaram; a unidade completa de áudio continua aberta para chuva/caverna/festival, mixagem e outras exigências da seção 42.
- Limites: cliente ainda aceita apenas loopback; faltam Internet/dedicado/comunitário, reconexão durante partida, matchmaking, bots, equipes, espectadores, replay e os demais requisitos da seção 36. O núcleo v1 de arena não contém ainda todo o moveset local. GATE-08/GATE-09/GATE-15 permanecem abertos. A suíte integral `make test` não foi executada porque PID 273373 (benchmark Godot preexistente) continua ativo.

## Arena local mista 3v3 e 4v4 — unidade 0129

- O fluxo local de P1/P2 agora avança de 1v1 para 2v2, 3v3 e 4v4; P1 e P2 controlam os combatentes primários e as vagas adicionais são preenchidas pelos agentes determinísticos de suporte já usados pela arena. Os rótulos acompanham o tamanho atual e o próximo tamanho.
- `team_arena_smoke` PASS cobre transições, quatro vagas por equipe, atribuição de IA a todos os suportes, controle independente P1/P2 em 4v4 e retorno ao modo padrão. `combat_determinism_smoke` PASS reproduz logs SHA-256 por tick e estado final em 3v3 e 4v4.
- Evidências: `.agent/evidence/local-mixed-player-bot-teams-3v3-4v4-smoke-v2.txt` e `.agent/evidence/local-mixed-player-bot-teams-3v3-4v4-determinism-v3.txt`.
- Escopo ainda parcial: dois jogadores humanos locais, com slots de suporte de IA; seleção arbitrária de slots e jogador local adicional não foram implementados. Arena online e a matriz completa da seção 14 seguem pendentes; GATE-08/GATE-09 continuam abertos. `make test` integral segue adiado enquanto PID preexistente 273373 executa o benchmark RPG.

## Regras Casual/Free com equipamento persistente — unidade 0130

- Arena agora carrega o inventário persistente. Casual compara a banda real de experiência, depois a raridade do equipamento equipado, a diferença de poder incluindo o modificador do item e o ID estável da criatura. Raridades e peso de poder são declarativos em `content/arena_matchmaking_rules.json`.
- Casual e Free aplicam os modificadores equipados aos atributos e efeitos de combate usando a diferença de capacidade da fonte, sem a projeção/pool de pontos do modo Competitivo. Isso cobre vida, energia/economia, força, velocidade, mobilidade, defesa, alcance, controle, recuperação, DPS, combo, invulnerabilidade, suporte, sinergias e passivas. A IA rival também usa seu perfil real nesses dois modos.
- HUD mostra a banda de equipamento no Casual e os charms de ambos os lados no Free. O aviso Free informa vantagem de progressão/equipamento não normalizados. Identidade, raridade, modificadores e loadout participam do hash determinístico. Inventário permanece salvo pelo sistema existente.
- Smokes PASS: `arena_ruleset_smoke`, `combat_determinism_smoke`, `arena_smoke`, `competitive_borrowed_loadout_smoke`, `equipment_inventory_smoke` e `tools/validate_content.py`. Evidência composta: `.agent/evidence/arena-casual-free-equipment-v1.md` e logs citados nela.
- Limites: o teste funcional usa uma composição de roster/charm e não constitui validação global de equilíbrio, matchmaking online ou conclusão da matriz. Suíte integral `make test` adiada pois PID 273373 preexistente continua ativo. `arena.competitive_casual_free_modes`, `equipment.pve_inventory_economy_v1` e GATE-08 seguem em andamento.

## Diagnóstico Casual/Free por progressão e charms — unidade 0131

- `tools/run_arena_pve_balance_matrix.gd` executa uma amostra 60 Hz com crescimento real e modificadores persistentes sem normalização competitiva. O alvo `make benchmark-arena-pve-balance` também gera a análise por estratos.
- Godot 4.6.1 concluiu 1.512/1.512 lutas (756 Casual, 756 Free), zero timeouts, em 174,84 s. A coleta inclui seis pares de espécies, níveis 1/31/61, seis charms em pares equipados-vs-vazio, três confrontos de estilos e lados espelhados. Smoke curto de oito partidas repetiu o SHA de registros.
- A amostra encontrou 948 vitórias vermelhas e 564 azuis (62,7% vermelho), consistente com alerta do benchmark AI-only de 100k. A análise não conclui equilíbrio humano nem justifica alteração de stats; investigar primeiro orientação/estado do simulador. Evidência `.agent/evidence/arena-pve-balance-matrix-v1.md` e checkpoint `.agent/checkpoints/0131-arena-pve-balance-matrix.md`.
- A auditoria dos 756 pares espelhados encontrou o mesmo lado vencedor em 208 pares (27,5%) e forte diferença por estilo. A IA azul e a vermelha ainda passam por métodos distintos de captura/ação/movimento; esse é o próximo alvo para replay de causa-raiz, sem presumir defeito.
- Unidade diagnóstica encerrada; `arena.competitive_casual_free_modes`, GATE-08 e o laboratório global permanecem abertos. A suíte `make test` integral foi adiada pois o processo preexistente PID 273373 segue ativo.

## Auditoria de viés lateral na IA da arena — unidade 0132

- Trace pareado agora aceita espécie, estilo, regra Casual/Free, nível, equipamento e seed, preservando a configuração competitiva padrão. O estado canônico inclui perfil/progressão, decisões por tick, RNG, eventos e combo.
- A reprodução revelou ataque AI-only vermelho iniciado um tick antes do equivalente azul. O comando agora entra na fila e começa após redução de cooldown. O rival para durante animações de ataque, impactos AI-only simultâneos resolvem por ID estável, e alcance de follow-up é compartilhado pelos dois lados.
- Smokes focados v2 de AI-only/combo, determinismo, ruleset, loadout Competitivo e arena passaram (`arena-pve-side-fix-*-smoke-v2.txt`). O hitstun do tick 46 foi isolado e corrigido na unidade 0133; ainda havia divergência residual de posição no tick 80.
- Matriz repetida: 1.512/1.512 concluídas, 0 timeouts, 182,32 s. Azul 800, vermelho 712 (47,1%), contra 948 vermelhas (62,7%) na v1. Mesmo lado vencedor em 188/756 pares espelhados (24,9%), contra 208/756 (27,5%) na v1. Diagnóstico AI-only, sem aprovação de equilíbrio humano/global ou do GATE-08. Evidências: `.agent/evidence/arena-pve-balance-analysis-v2.md` e `.agent/evidence/arena-pve-mirror-trace-casual-v5.json`.
- PID 273373 e demais processos preexistentes foram preservados. `make test` integral segue adiado; `arena.competitive_casual_free_modes` e GATE-08 continuam abertos.

## Paridade de hitstun no combo AI-only — unidade 0133

- O trace v5 isolou que o River Otter aplicava hitstun de combo pela escala de ataque no caminho azul, mas não no vermelho: segundo golpe com fator 0,72 resultava em 0,1152 s contra 0,160 s.
- `_resolve_rival_melee_impact` agora multiplica o hitstun por `rival_attack_damage_scale`, igualando `_resolve_player_melee_impact`. O trace canônico registra a escala. Trace v6 confirmou hitstun igual e deslocou a primeira diferença para posição no tick 80; a paridade integral de movimento ainda não foi demonstrada.
- `ai_only_smoke`, `combat_determinism_smoke`, `arena_ruleset_smoke` e `arena_smoke` passaram. Matriz v3: 1.512/1.512, 0 timeouts, 178,90 s; vermelho 46,8%, azul 53,2%; pares espelhados no mesmo lado 156/756 (20,6%). Diagnóstico AI-only, sem aprovação de equilíbrio global/humano.
- Ajustada interpretação direcional do analisador; relatórios v1-v3 regenerados. GATE-08 continua aberto e `make test` integral segue adiado pelo PID 273373.

## Experimento de follow-ups AI-only encerrado — unidade 0134

- Traces adicionais mostraram estados residuais de combo e falta de recuperação automática do rival. As alterações de gameplay experimentais provocaram falha no smoke de dano bilateral (no primeiro caso: azul 99,08, vermelho 0; três inícios de ataque vermelho sem hit) e foram revertidas.
- O baseline voltou ao SHA da arena registrado na matriz v3; confronto isolado baseline mediu 10/5 hits e 99,28/48,64 dano. Aumentar regras de recuperação e reset sem teste mais delimitado não foi vantajoso. A instrumentação de trace foi mantida, sem mudar gameplay.
- A falha, as variantes e a decisão estão em `.agent/evidence/arena-ai-mirror-followup-experiment-v1.md`. Unidade encerrada como experimento revertido; nenhuma correção ou aprovação de balanceamento é alegada. GATE-08 continua aberto.

## Benchmark AI-only no baseline atual — unidade 0135 (em andamento)

- O resultado de 100.224 partidas v1 foi produzido com um SHA antigo de `scripts/arena.gd` e não verifica as correções atuais. Foi iniciado um benchmark separado de 100.000 partidas sob `.agent/evidence/ai-combat-benchmark-100k-v2-progress.json`, preservando integralmente v1.
- Primeiro lote seed 2026: 432/432 partidas concluídas em 57,3 s. Processo segue ativo e o manifesto grava resultados por seed. A unidade está em andamento; não há gate/balanceamento aprovado.
- Enquanto roda, não modificar arquivos de entrada hashados pelo runner. PID 273373 e outras tarefas preexistentes permanecem preservados.
- Varredura parcial `.agent/reports/ai-combat-benchmark-v2-interim-anomaly-scan.md`: ao chegar a 4.752 jogos (11 lotes), lado azul/vermelho estava quase simétrico, mas algumas classes e elementos exibiam sinais marginais grandes. São hipóteses parciais, sem correção por comparações múltiplas e sem calibração; revisar os estratos e matchups após a coleta de 100k.

## Destinos do menu visíveis em 1280×720 — unidade 0136

- A captura antiga mostrava somente sete destinos porque o cartão organizava quinze ações em uma coluna. Reorganizei os mesmos botões em duas colunas, sem remover nem renomear rotas.
- `main_menu_smoke.gd` agora verifica duas colunas e que todos os quinze destinos estão contidos no cartão. Smoke passou em 1,3 s. A captura OpenGL 1280×720 foi inspecionada: todos os botões aparecem legíveis; a coleção permanece acessível. Captura atual `.agent/evidence/main-menu-1280x720.png`; versão anterior preservada como `main-menu-1280x720-v1.png`.
- O uso de `--headless` não serve para essa captura: o renderizador dummy retorna textura nula. A ferramenta concluiu corretamente com OpenGL; não foi necessário alterar o código do capturador.
- A tarefa ampla de acesso ao menu continua aberta por destinos/serviços ainda ausentes, incluindo servidores comunitários; esta unidade valida visibilidade e layout, não aprova a seção 34.

## Folha de ataque da Ember Fox — unidade 0137

- Criada uma mordida animal de quatro quadros em PNG RGBA, registrada em `assets/art/animation-provenance.json` com origem, layout e hash. Foi importada pelo pipeline oficial do Godot. Um primeiro refinamento opaco foi descartado antes de integrar.
- Novo adaptador exclusivamente visual na cena da arena seleciona antecipação, lançamento, impacto e recuperação durante o golpe e volta à tira idle depois. Não escreve dados de combate. As demais espécies preservam seus recursos atuais.
- Smoke focado passou verificando as quatro fases, restauração, fallback de não-raposa e hash de simulação idêntico. Captura OpenGL inspecionada; `tools/validate_assets.py` passou com validação genérica de grid, alpha genuíno e quadro não vazio.
- Implementação artística de uma espécie concluída; `arena.vertical_slice` continua aberta para as outras espécies e estados, qualidade geral e verificação integral. Checkpoint `.agent/checkpoints/0137-ember-fox-bite-animation.md`.
- Nota de recuperação operacional do benchmark: o teste headless de asset foi iniciado antes da importação do PNG, fazendo o seed 2045 falhar. Após `godot --headless --path . --import`, o mesmo seed e manifesto foram retomados e completados sem perder os 8.208 jogos anteriores. Processo completo retomado; `.agent/evidence/ai-combat-benchmark-v2-recovery-v1.md`.

## Ataque básico autoral para quatro espécies — unidade 0138

- Adicionadas folhas de investida do texugo, varrida d'água da lontra e estocada de chifres do besouro. `arena_attack_visuals.gd` agora seleciona cada folha por espécie e mapeia os quatro momentos do golpe; idle original restaura no fim. Não toca `scripts/arena.gd` nem qualquer regra/estado de simulação.
- Smoke cobre 4 espécies × 4 quadros, recuperação idle, uso no rival e hash de simulação inalterado. Capturas OpenGL de impacto de cada espécie foram inspecionadas. Validador de arte passa para oito folhas transparentes integradas e checagem genérica de grade.
- Primeiro foram importados os três novos PNGs em um lote Godot e só depois referenciados pelo renderer; isso evita repetir a falha de preload da unidade anterior. Evidências e limites no checkpoint `.agent/checkpoints/0138-roster-attack-animations.md`.
- Ainda faltam visuais próprios para outros golpes/estados/arquétipos, áudio e revisão audiovisual final; fatia da arena e gates continuam abertos.


## Endereço remoto TLS para arena — unidade 0139

- A cena online pode receber endpoint `wss://` remoto; `ws://` fica restrito a loopback. URLs com credenciais embutidas são recusadas. O cliente local continua funcionando pelo wrapper anterior.
- PASS: smoke de política e `tools/run_network_arena_smoke.sh` (lobby temporário, duas cenas, servidor local empacotado). Comandos e limites em `.agent/evidence/network-arena-remote-endpoint-v1.md`; checkpoint `.agent/checkpoints/0139-remote-arena-endpoint.md`.
- Nenhum servidor externo foi contatado. O bind loopback, ausência de diretório comunitário e falta de validação de deployment deixam a tarefa de multiplayer remoto e GATE-09 abertos.

## Fuga adaptativa na borda — unidade 0141

- Corrigida a oscilação da IA adaptativa junto à borda: quando fugir está bloqueado durante o ataque rival, ela segura posição em vez de alternar um passo de avanço e outro de fuga. Com espaço disponível, mantém o recuo; no bloqueio, pode contra-atacar.
- `make ai-adaptive-boundary-smoke` passou em dois confrontos reproduzidos. A matriz diagnóstica do seed 2056 completou 432/432 com zero empates e cobertura de 72 pareamentos de estilo, 48 pares classe/elemento e 66 fusões de classe e elemento.
- Coleta oficial foi reiniciada em manifesto separado v4, com os hashes atuais. Primeiro lote: seed 2026, 432/432, zero timeout, 60,48 s. Execução rumo a 100.000 partidas permanece em andamento; GATE-07 aberto.
- Reproduzido oficialmente o antigo seed travado: seed 2056 concluiu 432/432 em 62,875 s sem timeout. V4 alcançou 13.392/100.000 partidas; ainda não fecha a cobertura de 100k nem GATE-07.
- Detalhes, limites e evidências: `.agent/checkpoints/0141-adaptive-retreat-edge-stall.md`. A matriz seed 2056 e os dois smokes não substituem a coleta e revisão completas.

## Cobertura nominal de cues de minigame e chefe — unidade de áudio

- O manifesto agora declara `category`, `event` e `context` para os cues estáticos dos doze minigames e para `warning`/`impact` do Rootback. O gerador preserva esses campos quando reconstrói o manifesto; não houve regeneração de WAVs.
- O validador e o smoke focal verificam contexto, caminho exato, SHA-256 e formato PCM16 mono 22.050 Hz. PASS: 16 faixas, 32 SFX, 6 loops de ambiente, 12 contextos de minigame e 2 cues de chefe; os 80 WAVs mantiveram seus hashes.
- Esta unidade não prova mixagem, audição ou playback em cena; chuva/caverna/festival aguardam seus contextos de bioma/evento. GATE-15 e `audio.full_catalog_v1` continuam abertos. Evidências `.agent/checkpoints/audio-scene-cue-manifest-coverage-v1.md` e `.agent/evidence/audio-scene-cue-manifest-coverage-v1.txt`.

## Diretório manual de servidores comunitários — menu

- Adicionada a rota **Community Servers** ao menu principal. A lista salva até 24 endereços locais e permite abrir a arena com o endereço escolhido preenchido; o jogador ainda clica Connect.
- O armazenamento reutiliza a política atual de endpoints (`ws://` somente em loopback; remoto via `wss://`) e impede URL com credenciais, duplicata e entradas inválidas. Testes de persistência e fluxo de menu passaram; nenhum servidor externo foi contatado.
- `scene_flow_smoke` agora exige que a exploração restaure `ambience_mosslight.wav` após a corrida aquática. O diretório cobre acesso manual por endereço, não descoberta ou matchmaking. Seção 34 e GATE-09 seguem em andamento. Evidências `.agent/checkpoints/community-server-directory-manual-v1.md` e `.agent/evidence/community-server-directory-manual-v1.txt`.

## Descoberta local de salas públicas — AW v1

`CreateRoom` continua criando sala privada quando o cliente envia `{}`; o campo opcional `visibility:"public"` permite entrada na descoberta local. Kinds 8/9 consultam e retornam até 16 salas públicas com vaga no servidor conectado, em ordem por ID. A cena da arena expõe o toggle Public, Browse e seleção antes de Join. Não lista salas privadas, cheias ou com partida iniciada. `network.public_room_discovery_v1` tem evidência de teste Go, cliente de dois jogadores e smoke visual com servidor Linux empacotado em `.agent/evidence/network-public-room-discovery-v1.txt`. Limite: descoberta somente no servidor conectado; nenhum matchmaking global/automático ou servidor remoto foi verificado; GATE-09 continua aberto.

## Reconexão de partida ativa — arena AW v3

Cada slot recebe token aleatório de reconexão no ArenaStart. Se um jogador cair, a arena pausa por até 30 segundos; o peer recebe aviso. Kind 18 retoma a sessão e kind 19 devolve snapshot/slot com token rotacionado e atualiza o estado do peer. A biblioteca Go reatribui o ID de sessão ao mesmo fighter, preservando tick e sequência; após expiração o servidor aborta a partida e rejeita o token. O cliente oferece Reconnect e retoma automaticamente após Hello. `network.active_arena_reconnect_v1` passou testes de estado, sequência, replay, expiração, dois clientes e cena com servidor Linux empacotado; evidência `.agent/evidence/network-active-match-reconnect-v1.txt`. Escopo ainda volátil/loopback: reconexão de coop v2, persistência pós-restart e GATE-09 continuam em aberto.

## Reconexão de co-op ativo — AW v2

A unidade `network.active_coop_reconnect_v1` implementa retomada da partida cooperativa em memória. A desconexão mantém o slot, pausa a simulação por até 30 s, avisa o peer e permite rebind da sessão preservando tick, estado e sequência aceita de inputs. O kind 13 solicita a retomada e o kind 14 retorna snapshot e token rotacionado; o peer recebe o snapshot autoritativo. Expiração aborta com snapshot/resultado terminal, preservando a recuperação terminal de kind 12.

Verificações focadas: Go protocol/simulation e testes de lobby co-op passaram; o smoke Godot de protocolo passou; dois clientes Godot retomaram a sessão, continuaram a partida e receberam hash terminal igual. Um `go test` amplo do lobby falhou uma vez por timeout de input numa prova de arena preexistente sob contenção do benchmark; a execução focada das provas co-op passou. Evidência `.agent/checkpoints/network-coop-active-reconnect-v1.md` e `.agent/evidence/network-coop-active-reconnect-v1.txt`. GATE-09 permanece aberto para demais modalidades, hosting e critérios da seção 36.

## Matchmaking FIFO de arena — AW v1

A cena da arena agora oferece Quick Match. O cliente entra numa fila FIFO do lobby local; o primeiro jogador vira host, o segundo recebe o mesmo identificador de sala privada, e ambos seguem pelo fluxo de arena autoritativa AW v3 já existente. O host inicia a partida. Kind 12 cancela enquanto ainda está na fila; desconexão remove a entrada pendente. O matchmaking não usa rating, fila cross-server ou bots.

Verificação: protocolo Go completo, testes Go de pareamento/cancelamento/desconexão repetidos 10 vezes, smoke Godot de protocolo, smoke E2E de duas cenas da arena, smoke da arena empacotada e smoke do co-op com retomada passaram. Os pacotes Linux/Windows foram reconstruídos; o ciclo de vida Linux passou, Windows não foi executado. GATE-09 permanece aberto para bot fill, equipes, espectadores, replay, matchmaking completo, hosting remoto e demais critérios.


## Matchmaking com bot de preenchimento

Após 15 segundos sem par humano, o primeiro jogador FIFO recebe uma sala privada de arena 1v1 contra `moss_badger`; o AW v3 inicia automaticamente e recebe inputs do bot pelo mesmo caminho autoritativo dos jogadores. A heurística usa distância, dash/cooldown, energia e ataques; não é balanceada. `network.arena_matchmaking_bot_fill_v1` passou testes Go repetidos 10 vezes, E2E Godot de duas cenas, reconstrução do servidor Linux/Windows e smoke de processo Linux empacotado. Evidências `.agent/checkpoints/network-arena-bot-fill-v1.md` e `.agent/evidence/network-arena-bot-fill-v1.txt`. O atraso de 15 s é coberto deterministamente no Go com relógio de teste em zero; Windows foi só cross-compiled. Times, espectadores, replay, cross-server e hosting remoto seguem pendentes; GATE-09 não foi aprovado.


## Espectadores de arenas online

O protocolo AW v1 aceita `JoinActiveSpectator` (kind 13) por ID de sala; a arena ativa responde com papel de espectador e entrega o snapshot AW v3 atual e seguintes. Até seis observadores por sala recebem snapshots, aviso de pausa/reconexão e resultado terminal. Eles não ocupam slots de lutador, não recebem token de reconexão e inputs são rejeitados; a UI Watch exibe os dois animais sem permitir comandos. `network.spectator_smoke` cobre três cenas, tick/hash compartilhado, tentativa de input e remoção sem abortar a partida; Go repete testes 10 vezes, incluindo resultado de abort da arena. Protocolo Godot, smokes online, arena empacotada Linux, ciclo de vida Linux e builds do servidor Linux/Windows passaram. Windows permanece cross-compiled, não runtime. Evidências `.agent/checkpoints/network-live-arena-spectators-v1.md` e `.agent/evidence/network-live-arena-spectators-v1.txt`. Este recorte é espectador ao vivo de arena 1v1 no servidor conectado. Replay básico AW v3 foi adicionado na unidade seguinte; espectadores de times/RPG, hosting remoto e aceitação integral de GATE-09 seguem pendentes.

## Replay online de arena AW v3 — recorte verificado

- Arena concluída armazena snapshots no tick 0, a cada seis ticks (10 Hz) e no terminal; comandos aceitos são reexecutados no servidor e o artefato só é liberado se snapshot e resultado finais coincidirem, inclusive abortos.
- AW v1 kinds 15–18 oferecem manifesto e páginas dinâmicas de frames/comandos, cada payload sob 1 KiB. O cliente Godot consome páginas ordenadas (smoke de paginação usa transporte simulado; `network_replay_download_smoke.gd` verifica o download real), apresenta playback com seek e 0,5×/1×/2×, e exporta JSON local.
- `make network-replay-smoke` passou em Go/protocolo, paginação/seek/playback Godot e E2E real de dois clientes Godot baixando replay pelo lobby WebSocket. `network-arena-smoke` também passou após correção de validação por versão/kind. O smoke atual de reconexão e cena empacotada passou. Evidência `.agent/evidence/network-online-arena-replay-v1.txt`.
- Replay é apenas 1v1 AW v3, membro-only e volátil com a sala. GATE-09 continua `IN_PROGRESS`; times, hosting remoto e replay persistente permanecem obrigatórios.


## Guia de hospedagem comunitária — documentação

- `NETWORK_HOSTING.md` agora fornece o procedimento com binário standalone, bind loopback, proxy Caddy/TLS para WSS, health check e endpoint do diretório comunitário. Mantém claros os limites: salas/replays voláteis e ausência de catálogo global, operação externa, NAT traversal ou runtime Windows verificados.
- `local-lobby-server-smoke` passou no binário Linux empacotado (health/readiness, lifecycle). Isto prova o artefato local, não hosting externo nem GATE-09. Evidência `.agent/checkpoints/community-hosting-guide-v1.md`.

## Núcleo autoritativo de equipe online — simulação v1

`server/internal/simulation/arena/team.go` adiciona um ruleset separado `arena-team-authority-v1`: quatro slots fixos, um dono por sessão, times 0–1/2–3, inputs por slot com sequência estrita, resolução simultânea, alvo estável, KO/timeout por equipe e replay determinístico com hash. O duelo AW v3 continua em suas estruturas anteriores. `go test -count=1 ./internal/simulation/arena` passou; logs e critérios em `.agent/checkpoints/network-team-arena-sim-v1.md`. Esta é somente a camada de simulação: protocolo, lobby, clientes Godot e E2E 2v2 ainda não existem; GATE-09 segue aberto.

## Envelope AW v4 de equipes — contrato inicial

Go `protocol.Frame` agora aceita a versão 4 apenas com kinds 20–26, reservados a start/start result/input/snapshot/result/resume/error do ruleset `arena-team-authority-v1`. AW v1/v2/v3 permanecem com seus intervalos; testes de fronteira e colisões de par versão-kind passaram. `NETWORK_SPEC.md` deixa claro que os schemas payload, lobby e cliente Godot ainda não foram integrados. Evidência `.agent/checkpoints/network-team-arena-protocol-v1.md`; não há claim E2E nem aprovação de GATE-09.

## Contrato cliente Godot da arena em equipe v1

`NetworkProtocol` aceita AW v4 e valida schemas estritos de quatro lutadores/equipes; `NetworkClient` expõe start, input e retomada tipados e recebe eventos v4 com slot/equipe/token. `make network-protocol-smoke` passou em Godot 4.6.1 mantendo cobertura v1–v3. O lobby ainda não roteia versão 4 nem oferece sala 2v2 real. Checkpoint `.agent/checkpoints/network-team-arena-godot-contract-v1.md`; GATE-09 continua aberto.


## Arena online 2v2 AW v4 — slice integrado

- O lobby Go agora roteia a simulação `arena-team-authority-v1` por AW v4. Quatro participantes recebem slots estáveis pela ordem de entrada; cada um só envia comandos para seu lutador. O host inicia, o servidor valida sequência/slot, simula e emite snapshots/resultados com hash. AW v3 1v1 e os fluxos AW v1/v2 existentes passaram regressão.
- Retomada AW v4 pausa até 30 s e gira token ao restaurar o mesmo slot. Espectadores AW v1 recebem o stream de snapshots/resultados v4. Reexecução e verificação do replay terminal são feitas pelo servidor; a transferência/playback de replay de equipe ainda não está implementada.
- Cliente e cena Godot renderizam quatro criaturas, indicam equipe/slot local, iniciam 2v2 pelo host e permitem espectar. `make network-team-arena-smoke` passou: Go focado, quatro clientes NetworkClient sobre WebSocket, quatro cenas de arena mais espectador e resultado/hash terminal comum. `go test ./...`, regressão `make network-arena-smoke`, `make local-lobby-server-smoke` e importação do projeto passaram. Linux empacotado foi executado; Windows apenas cross-compiled.
- Evidências reproduzíveis e limites em `.agent/checkpoints/network-online-team-arena-v1.md` e `.agent/evidence/network-online-team-arena-v1.txt`. Isto conclui a fatia de 2v2, não a seção 36 nem GATE-09: hospedagem remota, replay v4 transferível, balanceamento/persistência de loadout e outras exigências online continuam abertas.


## Especiais animados para as quatro espécies-base

- Quatro strips especiais 4×1 foram criadas a partir das referências animais existentes: Ember Fox (fireburst), Moss Badger (rootwave), River Otter (water ring) e Amber Beetle (amber pulse). O adaptador visual troca para a tira do especial durante a sequência de carga/lançamento/impacto/recuperação, tanto no lado do jogador quanto no rival, depois restaura a idle. A camada é de apresentação: smoke compara o hash autoritativo antes/depois de cada escolha de frame.
- `make arena-special-visual-smoke`, `make capture-special-visuals`, regressão `arena_attack_visual_smoke` e `python3 tools/validate_assets.py` passaram. As quatro capturas de impacto foram inspecionadas; proveniência, alpha, grid e hashes em `assets/art/animation-provenance.json`. Evidência `.agent/checkpoints/0142-authored-special-attack-roster.md`.
- Lacunas restantes: evoluções e demais criaturas/estados, mistura classe/elemento/fusão, revisão de animação em combate completo e aceitação global de arte/arena. GATE-02/03/08 seguem abertos.

## Reações visuais de impacto para o roster-base

Quatro strips 4×1 RGBA adicionam respostas próprias de Ember Fox, Moss Badger, River Otter e Amber Beetle. `arena_attack_visuals.gd` usa a janela de hit existente para selecionar quatro quadros com prioridade temporária sobre ataque/especial e restaurar a apresentação anterior. O adapter não altera o estado de combate. Smokes focal de hit, especiais e ataques, quatro capturas OpenGL revistas e `tools/validate_assets.py` passaram; agora 16 tiras estão integradas e com proveniência/hash válidos. Checkpoint `.agent/checkpoints/0143-authored-hit-reactions-roster.md`; evidência `.agent/evidence/arena-authored-hit-reactions-roster-v1.txt`. A verificação não cobre evoluções nem fecha GATE-02/03/08.

## Configurações do menu principal — som e controles

A entrada `Settings · Sound + Controls` abre um hub no menu principal. Dali, o jogador abre o mixer independente de som existente ou a lista completa dos 17 bindings de teclado/gamepad. É possível solicitar remapeamento, cancelar com Escape, ver colisões rejeitadas e retornar; defaults ficam acessíveis. `main_menu_smoke` passou junto das rotas já cobertas, sem alterar os bindings persistidos do usuário. Capturas OpenGL de entrada/hub/controles foram revistas em 1280×720; veja `.agent/checkpoints/0144-main-menu-settings-controls.md`. Acessibilidade global e outras interfaces da seção 34 continuam pendentes.

## Contact sheet de auditoria do roster animado

`tools/build_animation_contact_sheet.py` gera um painel reproduzível lendo `animation-provenance.json` e exige cobertura exata de quatro animais-base por quatro estados já integrados: idle, ataque básico, especial e hit reaction. A imagem inclui fundo contrastante e é acompanhada de sidecar com os 16 hashes de origem e hash do resultado. `make animation-contact-sheet` foi repetido com saída byte-idêntica; inspectei a grade visualmente. É panorama de QA parcial, não aceitação da seção 12. Evidência `.agent/checkpoints/0145-animation-roster-contact-sheet.md`.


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

## Ambiente Codex Cloud e compilação no GitHub Actions

- `tools/setup_godot_4_6_1.sh` instala de forma idempotente o editor Godot 4.6.1 stable e o template Linux/X11 x86_64 do preset existente. `.codex/CLOUD_ENVIRONMENT.md` especifica o Install script, o Start skill e os domínios necessários para preparar/publicar um ambiente reutilizável na interface Codex Cloud.
- `.github/workflows/build-linux-debug.yml` compila e executa o binário empacotado por 120 frames headless e via Xvfb/OpenGL em cada push a `main`, pull request ou execução manual. O executável, checksum e manifesto ficam nos artefatos da execução por 30 dias.
- A implementação local foi validada por parse YAML, `bash -n`, execução idempotente do instalador, `git diff --check` e smoke do executável. A execução Actions `47558923128` passou e publicou um artefato verificável; a publicação do ambiente Codex Cloud segue pendente na interface da conta. O artefato não é release público nem aprovação global do jogo. Checkpoint `.agent/checkpoints/0151-cloud-and-github-actions-build.md`.
