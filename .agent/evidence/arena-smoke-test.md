# Evidência — fundação e arena inicial

- Data: 2026-12-03.
- Godot: `4.6.1.stable.official.14d19694e`.
- Ambiente: Ubuntu 24.04.4 LTS, x86_64; AMD Ryzen 5 PRO 5675U with Radeon Graphics (12 CPUs); AMD Radeon Graphics via Mesa 25.2.8; RAM reportada pelo sistema: 11 GiB total.
- Templates encontrados: Linux x86_64 release e Windows x86_64 release do Godot 4.6.1.

## Comandos e resultados

| Comando/atividade | Resultado |
| --- | --- |
| `godot --headless --editor --path . --quit` | PASS — projeto e recursos importados sem erros. |
| `godot --headless --path . --script res://tests/arena_smoke.gd` | PASS — quatro criaturas, perseguição/ataque da IA, esquiva/imunidade, hitboxes por alcance/direção/profundidade, estados idle/move/attack/dash/hit/KO, habilidade, fim e revanche. Encerramento limpo. |
| `python3 tools/validate_assets.py` | PASS — hashes do PNG-fonte, pipeline, quatro sprites e dois recursos de áudio. |
| `make test` | PASS — importação, smoke test e auditoria de recursos; exit code 0. |
| Regerar arte e áudio localmente | PASS — nove fontes/derivações/manifests verificados novamente; todos permaneceram byte a byte iguais. |
| Capturas com Godot/OpenGL em X11 | PASS — 960×540, 1280×720 e 1920×1080; arquivos inspecionados visualmente. |

## Capturas

| Resolução | Arquivo | SHA-256 |
| --- | --- | --- |
| 960×540 | `arena-960x540.png` | `62578df7bf07969f2631f8160311e152a5834138f8922b79f2dd3257cf62c50a` |
| 1280×720 | `arena-1280x720.png` | `22eb1fbec95a7699c90c7d6dde4852da27b73890d98661a781e41371683324ee` |
| 1920×1080 | `arena-1920x1080.png` | `6bfc397de00da6b2dc01e90476243ce086322e9ded1b83234492549894b9e037` |

As imagens confirmam legibilidade do HUD e silhuetas distintas nos três tamanhos testados. A arena e animações ainda são uma fatia inicial, não o acabamento final requerido.

## Recursos artísticos e sonoros

- PNG-base original: `assets/art/concepts/creature-quartet-source.png`, 1254×1254 RGBA, SHA-256 `2021d9950545b112fdc5aa5bff2829653cd97482e89ce22d0a0711251856e3e9`.
- Quatro sprites-base: ember fox, moss badger, river otter e amber beetle. A raposa e o texugo estão integrados à arena.
- Dois WAVs sintetizados e reproduzíveis localmente: ambiência em loop e impacto de combate.
- Modelo exato da ferramenta de imagem não foi informado pela resposta do gerador; proveniência e prompt estão persistidos ao lado da arte.

## Limitações e status

- Nenhum benchmark de 60 FPS, memória de sessão prolongada, capacidade de servidor ou multiplayer foi executado.
- O encerramento imediato usado pelo modo de captura de vídeo escreve um aviso de stream de áudio ainda referenciado. O smoke test, que libera os players e aguarda a mistura de áudio, encerra limpo; o aviso da captura não é tratado como prova de limpeza de shutdown normal.
- Um erro transitório de sintaxe ocorreu ao inserir o atalho de seleção; após correção, `make test` passou integralmente.
- A injeção sintética de tecla não ativou movimento no modo headless; o teste passou a controlar o estado de movimento da simulação.
- As animações são transforms procedurais sobre sprites únicos. Frames desenhados, colisores de física, progressão e evolução jogáveis continuam pendentes; catálogos e efeitos representativos de classe/elemento foram integrados no complemento abaixo.
- Gate 01 continua em progresso até validar builds reproduzíveis num ambiente limpo; Gate 02 está em progresso. Nenhum outro gate foi aprovado.

## Complemento — catálogo e efeitos de fusão (2026-12-03)

- `make test` passou após integração dos catálogos: importação Godot, `arena_smoke`, validação de ativos e validação de conteúdo.
- O smoke test verifica seleção, ataque escalado pelos atributos de classe/elemento, ativação F/G, nomes de fusão, custo/recuperação da fusão de classe, efeitos Magma (queimadura e desequilíbrio) e Névoa (lentidão e empurrão), IA, esquiva, colisores, animações e revanche.
- `tools/validate_content.py` confirmou 12 classes, 12 elementos, 66 fusões de classes, 66 fusões elementais e quatro perfis de arena.
- Captura de jogo executada no Godot/OpenGL a 1280×720 e inspecionada: `.agent/evidence/arena-content-1280x720.png` (SHA-256 `fd6c2c7cd39a334dac9f7b7012853a50055dd6c7e029760ec9afe4d2948791a3`). A composição do HUD está legível; a imagem confirma a estética de protótipo, não o padrão final requerido.
- Catálogo completo não equivale a mecânicas completas: apenas efeitos ligados às combinações do elenco e dois conjuntos representativos estão demonstrados. Evoluções jogáveis, exploração e balanceamento seguem pendentes.

## Complemento — formas de evolução visuais (2026-12-03)

- Cindercrest e Bramblefort foram gerados a partir das artes-base da raposa e do texugo. As imagens-fonte, prompts e referências são preservados em `assets/art/evolution_sources/` e `assets/art/evolution-provenance.json`.
- `make regenerate-evolution-art` processa alpha, recorta a área visível e normaliza os PNGs RGBA para 512×512. Duas execuções produziram hashes idênticos (`cindercrest.png`: `1848a73d581e32d38840fd10acb7ae48943b02becb829bee6eacc54b9776dfc5`; `bramblefort.png`: `654ebebeabe9e9702f32762a3287fe44c6e615d211160552640f87678dd01eda`).
- A tecla V pré-visualiza as duas formas na arena e retorna à forma-base. `make test` confirma os sprites e nomes e `validate_assets.py` verifica proveniência, alpha e pipeline.
- Capturas reais OpenGL em 1280×720 foram inspecionadas: Cindercrest é legível ao lado da raposa-base; Bramblefort preserva a silhueta larga do texugo e mostra a nova manta de raiz/pedra e coroa de galhos. Os ajustes de escala aproximam ambas as evoluções da escala do elenco-base.
- Na captura visual inicial, V era uma prévia sem progressão. O complemento posterior abaixo registra o sistema de XP, bloqueio no nível 10 e perfil que foram implementados em seguida.

## Complemento — XP, nível e perfil local (2026-12-03)

- Cada criatura tem nível de 1 a 100, XP atual/acumulado, partidas e vitórias em `user://anima_wilds_profile.json` (schema 1). A gravação usa arquivo temporário e substituição; dados lidos são limitados a intervalos válidos.
- Participação ativa concede 25 XP por luta; vitória ativa acrescenta 100 XP. São valores preliminares fixos, ainda sem normalização por duração, dificuldade e desempenho.
- As duas formas visuais tornam-se selecionáveis no nível 10, conforme a progressão inicial descrita no Goal. O jogador decide quando usar V; não há transformação forçada.
- O smoke test usa `user://arena_smoke_profile.json`, confere bloqueio antes do requisito, evolução depois do nível 10, gravação de partida/vitória e recarga em uma segunda instância do store; apaga o arquivo temporário no encerramento.
- Capturas 1280×720 revisadas após adicionar o HUD de nível/XP: os indicadores ficam no céu livre e não encobrem as criaturas.
- Permanecem pendentes: evolução ramificada e suas escolhas, condições por maestria/afinidade, efeitos funcionais de atributos evoluídos, níveis 5–100 completos e anti-abuso de recompensas online.

## Complemento — bosque explorável (2026-12-03)

- Foi adicionada a cena 2D `Mosslight Grove`, acessível com T a partir da arena. WASD/setas movem a criatura e a câmera; Q alterna elenco; Enter atravessa o portal próximo; T inicia a arena rápida.
- Um autoload leve mantém a criatura selecionada ao alternar cenas. O bosque usa tiles gerados por seed/coordenadas na área visível, desenha árvores e trilha de entrada, e inclui um texugo que escolhe direção e velocidade de caminhada de forma autônoma.
- `exploration_smoke` verifica seed repetível, deslocamento da criatura, seleção compartilhada, alcance do portal e movimento do NPC.
- `scene_flow_smoke` troca efetivamente da arena para o bosque e retorna pelo portal, confirmando que `GameState` preserva a criatura escolhida.
- Captura de jogo OpenGL em 1280×720 revisada: `.agent/evidence/exploration-mosslight-1280x720.png` (SHA-256 `6b94e9004c217879ceb61798e8a0f9202decba5d5c72a73db5d4ba8d4949d19f`). A leitura do portal, caminho, criatura, NPC e instruções está clara; o bosque ainda não é cenário de produção.
- Limites desta fatia: não há chunks com streaming e persistência, biomas múltiplos, colisão de obstáculos, coleta, missões ou mapa completo.

## Complemento — mecânicas especiais de classe (2026-12-03)

- `make test` passou integralmente: importação Godot, arena, teste dedicado das classes, exploração, fluxo de cenas, validação de ativos/proveniência e validação do conteúdo.
- `tests/class_mechanics_smoke.gd` verificou 12 identificadores especiais únicos; os efeitos Warrior, Guardian, Assassin, Mystic, Healer, Summoner, Berserker, Illusionist, Controller e Shapeshifter; e o alcance combinado Elementalist+Sharpshooter. O especial de cada classe também alimenta suas fusões por componentes.
- O efeito `elemental_wave` multiplica área e `aiming_arc` combina alcance com redução de dano. O teste confirma esses dois efeitos no par Elementalist+Sharpshooter.
- Isso comprova execução funcional do conjunto de protótipo, não equilíbrio, qualidade final de animação/efeitos, nem comportamento de todas as 66 fusões de classe e 66 elementais.

## Complemento — primeira tira de animação integrada (2026-12-03)

- A raposa tem quatro quadros authored de respiração ociosa em uma linha RGBA (2172×724, 543×724 por quadro); manifest e prompt estão registrados em `assets/art/animation-provenance.json`. SHA-256 do sprite: `00fbf59732e8e4e451aa506e70fa97347bb37a31eb8f4b6245887f9610aa6ff5`.
- `arena_smoke` verifica 4 quadros, wrap para o primeiro, fallback single-frame das criaturas sem animação e não recortar o sprite evoluído. `validate_assets.py` confere dimensões, alpha, hash e referência-base. `make test`: PASS.
- Captura renderizada em execução Godot/OpenGL, 1280×720: `.agent/evidence/arena-fox-idle-1280x720.png`, SHA-256 `5ec78232245a51904f96e675262fcbeec8b350c784c6fd8d856b0fd73e985f13`. Inspecionada: a raposa mantém alinhamento ao chão e proporção compatível com o texugo; a animação tem movimento sutil e não altera a legibilidade do HUD.
- A tira é somente uma amostra para a raposa ociosa. Animações por espécie/família e todos os outros estados listados na especificação continuam pendentes.

## Complemento — segundo idle de espécie (2026-12-03)

- Brambleback agora usa sua própria tira de quatro quadros no rival da arena. Escala diferente preserva a silhueta larga; raposa e texugo alternam quadros independentemente conforme o próprio estado/tempo. Lontra e besouro continuam sem tiras e mantêm textura estática.
- `arena_smoke` verifica o frame ocioso do texugo, os quadros de respiração da raposa, retorno ao frame 0 e troca entre os personagens animados e estáticos. `make test`: PASS.
- Captura real Godot/OpenGL a 1280×720: `.agent/evidence/arena-dual-species-animation-1280x720.png`, SHA-256 `72cb1b6ff4f6eadd5b234363bf9c725305fdde8f49d1851235b5508eb7dcb0da`; inspeção confirma leitura das duas silhuetas e escala do texugo junto ao HUD.
- Na primeira integração, as tiras cobriam somente raposa e texugo. O complemento mais recente abaixo cobre as quatro espécies durante Idle; locomoção/ataque por espécie e os demais estados obrigatórios continuam pendentes.

## Complemento — Idle para as quatro espécies jogáveis (2026-12-03)

- Foram acrescentadas tiras RGBA independentes para Rill (lontra) e Gilt (besouro); o registro de proveniência passou a validar os quatro recursos e seus sprites-base. Escala própria permanece para cada criatura, e `arena_smoke` seleciona as quatro folhas de animação sem afetar sprites de evolução.
- `make test`: PASS (importação, quatro smoke tests, hash/alpha/dimensão/proveniência das quatro folhas, validação de conteúdo).
- Capturas reais Godot/OpenGL 1280×720, revisadas por espécie: `arena-ember_fox-idle-1280x720.png` (`e09e4d32f2e4f990397719741726886fd609ce50f786b3a3c5b4a0da3621bfce`), `arena-moss_badger-idle-1280x720.png` (`fc0ab057cac8c1457a4cc552fa5378d8d2912d961fe65db175a8d0864128e6d4`), `arena-river_otter-idle-1280x720.png` (`7cf179184e03c992dd8975adc95dd2f2fb90cfc0aaf4f40020027112718e9bc7`) e `arena-amber_beetle-idle-1280x720.png` (`a19e7d54853bdbd8d769c75ae7caa71be9d7c5cc2744e0bf990210c05f4bcc57`).
- A inspeção mostra o elenco inteiro integrado e reconhecível. Os quadros respiratórios continuam discretos e não há frames produzidos para corrida, ataque, defesa, esquiva ou outros estados requeridos.

## Complemento — perfis de locomoção por espécie (2026-12-03)

- Cada criatura tem parâmetros de passada, balanço, compressão e inclinação em `movement_profile`; a execução desses dados adapta o estado Move ao elenco animal. `arena_smoke` comprova quatro assinaturas visuais distintas no mesmo instante de simulação, e `validate_content.py` valida chaves, limites e unicidade.
- `make test`: PASS. Capturas Godot/OpenGL 1280×720 revistas: raposa `arena-ember_fox-move-1280x720.png` (SHA-256 `76d6468c3d5d9f2df7fce1a886155868220751582c03de882a205f3d2c2c0e36`), texugo `arena-moss_badger-move-1280x720.png` (`ef729859647b1b9e57964632b12a4512fc2a41d7a16f223e0ac169a7b70a5c38`), lontra `arena-river_otter-move-1280x720.png` (`c91476b5c85029b00cbf0c0015830acf9dc493886abb47b942da0a08a6cd8095`) e besouro `arena-amber_beetle-move-1280x720.png` (`60fe284bca7d4ebf888ccee697f64e0eb7b345b1421e4a1f247149be52c7c2c5`).
- As diferenças preservam silhuetas/legibilidade, mas são movimentos procedurais de fase única. Corrida desenhada, antecipação e recuperação de ataques, outras ações e avaliação de acabamento ainda faltam.


## Complemento — fases temporizadas de ataque e esquiva (2026-12-03)

- `make test` passou integralmente em Godot 4.6.1: importação de recursos; `arena_smoke`, `class_mechanics_smoke`, `exploration_smoke`, `scene_flow_smoke`; `validate_assets.py` e `validate_content.py`.
- O smoke verifica que golpe do jogador não causa dano no windup, resolve no quadro ativo e entra em recuperação; a IA também espera seu windup. Dash começa na pose de carga, só avança e ganha imunidade durante o burst, e o recuo de hit decai. Perfis de golpe distintos por criatura são checados pelo validador.
- Capturas Godot/OpenGL, 1280×720, renderizadas pelo script de fases e inspecionadas: antecipação (`arena-fox-anticipation-1280x720.png`, SHA-256 `2ca39cc3cbaca13f48fc65e46193c20746df1da0ed3a348c2aa412fcf266425f`); impacto (`arena-fox-impact-1280x720.png`, `cbd797bd2b7365cf64a3fad7115d638d79885da19fe43f12c8577e691e616209`); recuperação (`arena-fox-recovery-1280x720.png`, `291c94083bab821be898e50dab3bf657944048ee7fd3f023c2be442ae91e34e9`); carga do dash (`arena-fox-dash-load-1280x720.png`, `86170ba4e8e6cb06db67655ddfe4132c1a2251bf5ba9d0bd161397418387e58d`); burst (`arena-fox-dash-burst-1280x720.png`, `ddf29c05307de6a7b516cfb81ad79ebc353b8513955a63ebfc0d066d1e63f041`); recuo (`arena-fox-hit-recoil-1280x720.png`, `10408d78e61018ec5da35c60ba5fd6609adcf926d700e2a5992b37530c4f6808`).
- As capturas isolam fases de pose na arena executada; o burst avança a posição pelo próprio timer de dash. A cobertura visual é da raposa. Outros perfis e o agendamento têm cobertura automatizada, mas ainda faltam efeitos especiais animados, tiras de ataque por espécie e avaliação de qualidade final.


## Complemento — golpe pesado e guarda direcional (2026-12-03)

- `make test` passou integralmente após a mudança (Godot import, smoke de arena/classes/exploração/fluxo, validação de arte e conteúdo). `arena_smoke` confirma windup pesado prolongado, dano aumentado, comprometimento até a recuperação, mitigação frontal de 75% e vulnerabilidade pelas costas.
- Alt executa golpe pesado: alcance +18, dano ×1,7 e recuperação alongada. Ctrl segura guarda, reduz movimento e mitiga golpes apenas na direção frontal. O feedback visual é uma postura defensiva e arco verde.
- Capturas OpenGL em 1280×720 inspecionadas: impacto pesado (`arena-fox-heavy-impact-1280x720.png`, SHA-256 `ad42c977e9ec47fcae8272a929a6dd9ab265ee5f3beb34a88ba7121977fdc882`) e guarda (`arena-fox-guard-1280x720.png`, `8b369883bd29d51558b13bd7fa972246bab2f52e94dd288c799470b54fd7e0a5`). As seis capturas anteriores de ação foram atualizadas para incluir os novos controles do HUD; seus hashes foram reconciliados no estado.
- Valores são protótipos, ainda sem laboratório de balanceamento. Contra-ataques/perfect parry e bloqueio com custo de recurso não foram implementados.


## Complemento — golpes direcionais por pista (2026-12-03)

- Espaço ataca a pista neutra; W/↑+Espaço seleciona pista superior e S/↓+Espaço seleciona pista inferior. Alt combina golpe pesado com a direção. Hitbox vertical não deriva do tamanho da arte.
- `arena_smoke` verifica alvo na pista superior atingido, alvo na pista inferior fora do golpe neutro, e acerto com golpe para baixo. `make test` passou integralmente após alterar colisão e pose.
- Capturas OpenGL 1280×720 revisadas: golpe para cima (`arena-fox-strike-up-1280x720.png`, SHA-256 `4f799f3b886ff56a63bc05a2077950351a6b2ffd44be83356c8411d1113962d1`) e golpe para baixo (`arena-fox-strike-down-1280x720.png`, `38a90c399a022c2ab98df1542cb6bad28540e2694c96591a79fbfad16dae9986`).
- A direção dos golpes básicos está implementada; ataques pesados direcionais reutilizam as hitboxes. O jogo ainda não possui corrida/salto, comandos remapeáveis, gamepad, combos ou contra-ataques.


## Complemento — canalização temporizada da habilidade (2026-12-03)

- Element Burst começa ao pressionar E, prende a criatura e aguarda 0,24 s antes de resolver dano/status em uma janela ativa de 0,09 s. O estado visual persiste até 0,76 s e passa pela recuperação. Um acerto recebido durante a canalização interrompe a execução pendente.
- `arena_smoke` verifica que o rival não perde vida antes do ativo, que dano/status de classe e elementos são aplicados no impacto, que o jogador entra em `CHANNELING` e que dano pode interromper o cast. O fixture limpa status herdado; `make test` passou integralmente.
- Capturas reais Godot/OpenGL, 1280×720, inspecionadas: canalização (`arena-fox-special-charge-1280x720.png`, SHA-256 `d45d0c598732fa4c8f1af4378a633a9c0190af957ae5c072649b2cba8c24c1ec`); impacto sem preenchimento que esconda a raposa (`arena-fox-special-impact-1280x720.png`, `cc4898913dacf7c6475af0b380847f3cf2790e984dba41d87fcfee103edc6217`); recuperação (`arena-fox-special-recovery-1280x720.png`, `7b0c17ff21587bef30cd8abe2ecd295402560290107d99f0e3fa56f93b4e7f30`).
- Limites: duração fixa para todas as criaturas, sem custo de energia, ultimate ou variações por classe; recarga é consumida mesmo se o cast for interrompido.


## Complemento — combo limitado e hitstun (2026-12-03)

- Cada espécie possui `combo_profile` próprio: `max_hits` 3, janela de cancelamento de 0,15–0,22 s, escalas de dano estritamente decrescentes e hitstun de 0,16–0,22 s. O validador confere limites, cardinalidade e monotonicidade.
- O jogador só cancela a recuperação após impacto conectado. A cadeia 2/3 aplica as escalas do catálogo; whiff não abre cadeia, golpe pesado não combina e hit 4 é bloqueado. Hitstun imobiliza o rival e limpa ataque pendente; dano no jogador limpa combo e bloqueia nova ação durante a janela.
- `arena_smoke` verifica sequência de três impactos, dano progressivo, interrupção do rival, tentativa inválida de hit 4, whiff, hitstun do jogador e HUD com a contagem/escala. `make test` passou integralmente.
- Capturas OpenGL 1280×720: hit 2 (`arena-fox-combo-two-1280x720.png`, SHA-256 `8a41c15cdc4792950c8dbc54b381f6b28d05a455e47037fead3275140ff4aa51`); hit 3 (`arena-fox-combo-three-1280x720.png`, `8ee196b8aa7eb8bc4015332f1e4c73cbe5487ce36c455bb117fe9d958cd3cddd`). HUD mostra a escala reduzida.
- O motor ainda usa delta variável e não produz replay/hash determinístico; o próximo item prioriza tick fixo de 60 Hz.

## Complemento — controles remapeáveis para teclado e gamepad (2026-12-04)

- `ControlSettings` registra 15 ações de jogo, com defaults de teclado e gamepad (D-pad, analógico esquerdo, botões, shoulder e triggers). Movimento combina os quatro eixos nomeados em um snapshot fixo por tick. A arena despacha ataques, esquiva, guarda, troca de criatura/fusões/evolução, exploração e revanche pelas ações nomeadas.
- O painel CONTROLS permite selecionar uma ação, capturar tecla/botão/eixo, rejeita conflito com outras ações, preserva o conjunto do outro dispositivo e salva bindings no `user://anima_wilds_controls.cfg`. Há restauração dos padrões. Enquanto está aberto, os ticks de combate pausam.
- `control_settings_smoke` verifica os 15 defaults, combinação de movimento, substituição e persistência independentes de teclado/gamepad, conflito, captura pelo painel, pausa e entrada remapeada chegando à fila de comandos.
- `make test`: PASS — arena, determinismo de 60 Hz, controles, classes, exploração, fluxo de cenas, proveniência e catálogos.
- Captura OpenGL 1280×720 do painel revisada: `.agent/evidence/arena-controls-panel-1280x720.png` (SHA-256 `83b672274953cd5430709c54f406f34414556ca2b55f96fa6e2a6a6b580e3ef3`). O painel é rolável para o conjunto completo de ações; os rótulos exibem teclas, eixos e botões compactamente.
- Cobertura verifica mapa de entradas e captura sintetizada; ainda não foi feita validação com hardware físico de diferentes modelos de controle, nem validação competitiva/UX de conflito entre layouts.

## Complemento — corrida, salto e contra-ataque (2026-12-04)

- As quatro espécies têm `run_multiplier` e `jump_profile` únicos e validados. Corrida aumenta velocidade conforme o perfil; salto usa altura e velocidade vertical virtuais no tick de 60 Hz, com gravidade, queda e recuperação de aterrissagem. A sombra encolhe/clareia com a altura projetada.
- Golpes leves na altura virtual ajustam o retângulo de ataque ao plano do chão e recebem multiplicador aéreo controlado; a hitbox terrestre do rival não acerta quando o jogador está acima do limiar de 36 unidades. Jump/Fall/Land e Run têm estados visuais identificáveis.
- Guarda recém-pressionada abre 0,14 s de janela: se golpe frontal conecta nesse período, o jogador evita dano, interrompe o golpe e pune com 13 de dano e 0,32 s de hitstun. Guarda fora da janela continua mitigando parcialmente sem contra-ataque.
- `arena_smoke` verifica multiplicador específico, salto ascendente, altura de pico, queda/aterrissagem, animações, acerto aéreo, esquiva vertical, contra-ataque e bloqueio tardio. `combat_determinism_smoke` também inclui salto e corrida no replay de 90 ticks entre cadências de render distintas.
- `validate_content.py` limita os valores de corrida e altura do salto, e requer perfis diferentes para as quatro espécies. `make test`: PASS integral (todos os smokes, import, validadores de ativos e conteúdo).
- Capturas reais Godot/OpenGL 1280×720 foram inspecionadas: corrida `arena-fox-run` (`b5187662fce565d4ab406a55643bd24179dfed0a92cfeede1ff40f28b5019746`), salto `arena-fox-jump` (`8f8b542282a4bb6bfff7f217f13ab78ece61284e4430797ec906a58e16b481a2`), queda `arena-fox-fall` (`2115f11fbbd4924255535fe55ba8950cc90a0a32b28244ca2fcead123b9f9848`) e contra-ataque `arena-fox-counter` (`a1d93be81b9c9808d76c397222b2d4dc00566f0a625851c84b32447ffe1066d5`).
- Valores e geometria permanecem protótipos sem balanceamento competitivo; animações de locomoção ainda são proceduralmente adaptadas a sprites Idle.

## Complemento — hitstop, stagger, derrubada e recuperação (2026-12-04)

- Regras em `content/combat_tuning.json`: hitstop de 3/5/4/6/2 ticks para light/heavy/aerial/counter/blocked; stagger threshold 36, decay 2/s, derrubada 0,72 s e invulnerabilidade de recuperação 0,24 s. O validador limita esses valores.
- O hitstop congela simulação, timers, partículas/poses e mantém ações na fila; cada tick congelado é registrado sem consumir comandos. Após terminar, comandos pendentes executam na ordem original. Hitstop e estados de impacto integram o SHA-256 por tick.
- Dano acumulado aumenta o stagger meter. Ao cruzar o threshold, interrompe ações, coloca a criatura no chão e bloqueia dano repetido. Durante knockdown, jogador pode apertar light/jump para reduzir timer; término natural ou acelerado habilita recuperação com invulnerabilidade por tempo fixo. A pose caída e o anel ciano identificam os estados.
- `impact_state_smoke` cobre hitstop leve/pesado/aéreo/especial/contra/guardado, congelamento dos timers, fila/log após hitstop, threshold, interrupção, imunidade down, input de recuperação de ambos os fluxos e expiração da invulnerabilidade. `arena_smoke` sobe o threshold e zera hitstop apenas no fixture amplo para que cenários anteriores de golpes permaneçam isolados; valores de produção são exercitados no smoke dedicado.
- `make test`: PASS integral — import, arena, replay determinístico, impacto, controles, classes, exploração, fluxo de cenas, arte/proveniência e conteúdo.
- Capturas OpenGL 1280×720 inspecionadas: texugo derrubado (`arena-badger-knocked-down-1280x720.png`, SHA-256 `a3db14201389fb685bbd038c0bb0dc1599d9e400a68c741d5c1f6bba9f29d726`) e recuperação (`arena-badger-recovery-1280x720.png`, `a4e9f2933ff0112a7965c6fe12789475c3c351f0723ed684b639e8f2016b8601`).
- Valores ainda não foram balanceados por simulação competitiva prolongada; hitstop e derrubada estão comprovados apenas em testes locais determinísticos, não em rede/autoritativos.
