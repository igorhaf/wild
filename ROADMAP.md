# Roadmap do Goal único

Ordem obrigatória resumida de `PROJECT_SPEC.md`:

0. Fundação e ambiente reproduzível.
1. Arena jogável (primeira prioridade de produto).
2. Produção artística e inspeção visual.
3. Progressão.
4. Classes e poderes.
5. Balanceamento.
6. Arenas completas.
7. Multiplayer.
8. RPG estratégico 4×4.
9–12. Mundo aberto e vivo, minigames, comunidade.
13–15. Polimento, validação integral e distribuição.

Fases não encerram nem substituem o Goal persistente.

## Snapshot de execução

- O projeto inicia numa tela de título 2D com entradas funcionais para exploração, arena rápida, corrida terrestre, áudio e saída. A experiência completa da seção 34 ainda está pendente; ver `.agent/evidence/main-menu-entry-v1.md`.

- GATE-14 tem 12/12 minigames funcionais com evidência individual, smokes na suíte `make test` e integração de cena. Estado `VERIFIED` no pacote `.agent/reports/gate-14-minigames-acceptance-v1.md`; snapshot `.agent/evidence/gate-progress-audit-v14.md`.
- GATE-15 está sob auditoria: 16 composições em 15 categorias, buses independentes, 5 camas ambientais e 32 cues sintetizados (inclui 12 elementos, fusões separadas, contra-ataque temporal e esquiva vertical). Permanecem a integração contextual de chuva/caverna/festival, integração das camas restantes, revisão auditiva de timbres/mix/emendas e auditoria formal do gate. Evidências recentes: `.agent/evidence/audio-elemental-cue-palette-v1.md`, `.agent/evidence/audio-fusion-cues-v1.md` e `.agent/evidence/audio-defense-dodge-variants-v1.md`.
- As demais fases e gates da especificação integral permanecem ativos; executáveis e aceitação final ainda não estão concluídos.

- Atualização 2026-12-05: foi congelado e testado o envelope `AW` binário v1 em Go/GDScript, com checksum oficial verificado para o toolchain local. ADR-001 adia WebSocket de arena até benchmark; não há transporte online nem aprovação do GATE-07. Evidência `.agent/evidence/network-protocol-contract-v1.md`.
- Atualização 2026-12-05: um segundo incremento faz handshake Go/Godot por WebSocket binário em loopback, com sala local, duas conexões reais, limites, validação e limpeza. Nenhum combate é sincronizado; serviço remoto continua desligado e GATE-07 permanece parcial. Evidência `.agent/evidence/network-local-lobby-v1.md`.
- Atualização 2026-12-05: terceiro incremento implementa um minijogo de sementes cooperativo em Go com tick fixo 60 Hz, protocolo `AW` v2, snapshots/resultados e replay hash, exercitado por dois clientes Godot e uma cena 2D independente. Sem entrada no menu/launcher empacotado, autoridade dos modos principais, segurança de rede remota ou serviço comunitário; GATE-07 permanece parcial. Evidência `.agent/evidence/network-authoritative-coop-v1.md`.
- Atualização 2026-12-05: quarto incremento conecta o laboratório ao menu e inicia/encerra uma cópia local empacotada para Linux/Windows amd64 sem exigir Go no runtime. Smoke testa health/start/stop e fluxo de menu; Windows não foi executado nativamente. Autenticação de rede remota, reconexão, autoridade de combate, servidor público/comunitário e distribuição final do cliente seguem pendentes; GATE-07 continua parcial. Evidência `.agent/evidence/network-coop-lab-menu-packaging-v1.md`.


- Atualização 2026-12-04: o menu oferece hub local para os doze minigames existentes (unidade 0080, `.agent/evidence/minigames-hub-v1.md`). Isso não conclui a seção 34 nem outros gates.


- Atualização 2026-12-04: após o hub de minigames, o menu também abre a coleção local do elenco atual (4 espécies), com seleção e progressão persistida (`.agent/evidence/creature-collection-v1.md`). Isto não completa o bestiário integral ou a seção 34.


- Atualização 2026-12-04: GATE-10 iniciou com um motor determinístico headless 1×1–4×4, ainda sem apresentação e profundidade tática completa (`.agent/evidence/rpg-turn-engine-core-v1.md`). Próxima unidade adiciona posições e interações de equipe.


- Atualização 2026-12-04: motor de RPG agora contém formação tática 2×2, bloqueio de retaguarda, ataque de alcance, proteção de aliado e troca de posição, ainda sem estados/sinergias/UI (`.agent/evidence/rpg-formation-protection-v1.md`). GATE-10 permanece em progresso.


- Atualização 2026-12-04: motor do RPG adicionou receitas declarativas e dois efeitos de estado com replay determinístico; ainda faltam ambiente, ações conjuntas, IA, interface, persistência e aceitação GATE-10 (`.agent/evidence/rpg-status-synergy-v1.md`).

- Atualização 2026-12-04: o RPG agora aplica três ambientes versionados e sinergias com dois contribuidores, custos para ambos, slots legais, proteção/guarda, resolução terminal e replay determinístico (`.agent/evidence/rpg-environment-joint-actions-v1.md`). GATE-10 permanece em progresso: IA tática, UI, seleção/persistência, balanceamento e evidência integral seguem pendentes.

- Atualização 2026-12-04: fluxo local do RPG está acessível pelo menu, oferece seleção de equipes e campo, combate tático 2D 1×1–4×4, IA determinística e grava XP/vitórias no perfil (`.agent/evidence/rpg-playable-battle-flow-v1.md`). GATE-10 continua em progresso; registro de replay completo, balanceamento e expansão de conteúdo permanecem pendentes.

- Atualização 2026-12-05: o fluxo RPG registra partidas táticas em ledger versionado, valida conteúdo e integridade, recarrega registros e reexecuta ações até o hash terminal; recompensas por partida/criatura são idempotentes entre recargas (`.agent/evidence/rpg-battle-ledger-v1.md`). GATE-10 permanece parcial; próximo é medir e balancear resultados antes de declarar qualquer aceitação.

- Atualização 2026-12-05: benchmark pareado reproduzível do RPG executou as 3.936 composições/formações do roster atual em três campos. Duas execuções idênticas apontam viés do lado Azul (59,48%; 186/192 espelhos idênticos), associado ao desempate de iniciativa por team ID. Baseline e lacunas em `.agent/evidence/rpg-battle-balance-v1.md`; corrigir equidade de lado antes de calibrar espécies. GATE-10 permanece parcial.

- Atualização 2026-12-05: a versão RPG 0.5.0 remove o desempate permanente para Blue e alterna prioridade lateral por seed/rodada. Matriz pareada repetida: 3.936 partidas, 0 timeout/empate e 49,90% de vitórias Azuis; todos os tamanhos passam a triagem 45–55%. Evidência `.agent/evidence/rpg-battle-side-fairness-v1.md`; GATE-10 continua parcial.

- Atualização 2026-12-05: atributos táticos foram isolados em `content/rpg_fighter_profiles.json`; motor/replay registram a versão, e relatórios agora estratificam espécie × tamanho × ambiente. Valores ainda são cópias do baseline. Matriz v3 repetida e determinística; evidência `.agent/evidence/rpg-species-profile-model-v1.md`. Antes de calibrar, comparar políticas distintas; GATE-10 permanece parcial.

- Atualização 2026-12-05: matriz RPG com três políticas determinísticas, self-play e confrontos cruzados com seeds pareadas e lados espelhados. Repetição de 792 partidas idêntica, sem timeout/empate; espécies/outliers variam com política e pairing, sem calibração de atributos. Evidência `.agent/evidence/rpg-ai-policy-balance-v1.md`; GATE-10 parcial, aceitação integral ainda requer validar balanceamento e os demais critérios da especificação.

- Atualização 2026-12-05: seção 34 recebeu painel de créditos e apoio local com gravação de feedback. Acessibilidade visual e smoke/captura verificados; destinos Continuar/Novo mundo, arena competitiva, laboratório, multiplayer e servidores comunitários seguem na sequência da tarefa `phase1.main_menu_full_access` (`.agent/evidence/menu-credits-support-v1.md`).

- Atualização 2026-12-05: Continue/New World já validam sessão schema 1, seed e posição persistidas, confirmação antes de substituir mundo e preservação do perfil de criaturas (`.agent/evidence/continue-new-world-v1.md`). Isso não satisfaz mundo aberto integral; próxima peça de menu será arena competitiva apoiada pelo motor de torneio.

- Atualização 2026-12-05: menu da Arena Competitiva agora abre diretamente a seleção de loadout/tentativa normalizada e inicia partida local real; captura e suíte revisadas (`.agent/evidence/competitive-arena-menu-entry-v1.md`). Laboratório comunitário, multiplayer e servidores continuam ausentes; seção 34 permanece aberta.

- Atualização 2026-12-05: “Combat Lab” abre treino livre local com dummy, sem recompensa, e rota de retorno; smoke e suíte completa aprovados (`.agent/evidence/combat-lab-entry-v1.md`). Isso cobre a entrada lúdica, não a totalidade do laboratório automatizado da seção 25. Multiplayer/Servidores ainda sem rota funcional.

- Atualização 2026-12-05: o menu agora oferece multiplayer local explícito na expedição P1/P2, testado com controles/tutorial/retorno (`.agent/evidence/local-multiplayer-entry-v1.md`). A seção 36 ainda exige rede privada/pública e servidores dedicados/comunitários; não aceitar o gate por esta modalidade isolada.

- Atualização 2026-12-05: AW v1 agora mantém sala privada como padrão e permite opt-in público; a cena de arena lista, seleciona e abre salas com vaga dentro do servidor conectado. `network.public_room_discovery_v1` passou testes de privacidade/capacidade, cliente de dois jogadores e integração com servidor Linux empacotado (`.agent/evidence/network-public-room-discovery-v1.txt`). O servidor ainda é loopback-only; matchmaking, reconexão ativa, bots, equipes, espectadores, replays, hosting remoto e o restante de GATE-09 permanecem na sequência.

- Atualização 2026-12-05: GATE-09 recebeu reconexão de arena 1v1 durante partida: servidor pausa ticks por 30 s, autentica retomada por token rotativo, restaura o mesmo fighter/slot e aborta após expiração. Go e Godot verificaram estado/inputs, UX de reconnect, cliente de dois jogadores e servidor Linux empacotado (`.agent/evidence/network-active-match-reconnect-v1.txt`). Ainda falta reconexão coop, matchmaking/bot fill, equipes, espectadores, replay online, hosting remoto e o restante da seção 36.
- Atualização 2026-12-05: reconexão durante co-op AW v2 agora pausa o tick por 30 s, reata sessão no mesmo slot preservando sequência/estado, rotaciona token e sincroniza o peer. Expiração gera aborto; recuperação terminal preexistente permanece. Go e dois clientes Godot passaram; GATE-09 segue aberto para matchmaking, bots, equipes, espectadores, replay, hosting e demais critérios.
- Atualização 2026-12-05: matchmaking básico de arena AW v1 já combina FIFO dois clientes no servidor conectado, cria sala privada, define host, permite cancelar e limpa entradas desconectadas; Quick Match foi conectado à cena e ao início da arena autoritativa AW v3. Smokes Go/Godot e pacote Linux passaram. Sem bot fill, rating, cross-server ou hosting remoto; GATE-09 continua aberto.

- 2026-12-05 — Seção 36: preenchimento básico de matchmaking contra bot concluído. Permanece pendente balanceamento/dificuldade, times online, espectadores, replay, cross-server e hosting remoto. Isso é progresso parcial de GATE-09, sem gate aprovado.

- 2026-12-05 — Seção 36: observação ao vivo de arena 1v1 concluída para até seis espectadores no servidor conectado, com snapshots e resultados read-only. Ainda faltam times, replay, cross-server e hosting remoto; GATE-09 continua parcial.
- Atualização 2026-12-05 — replay pós-partida AW v3 1v1 agora tem verificação determinística no servidor, snapshots 10 Hz, comandos e páginas ≤1 KiB; UI Godot inclui playback/seek/export. Continuação parcial da seção 36; ainda faltam E2E de download no cliente Godot, equipes online, hosting remoto e histórico. Regressão de reconnect Godot falhou sob carga concorrente, portanto não foi aprovada; GATE-09 segue `IN_PROGRESS`.

- Atualização 2026-12-05 — replay online AW v3 agora tem E2E real de dois clientes Godot contra lobby Go, com download paginado e exportação JSON; veja `.agent/checkpoints/network-online-arena-replay-v1.md`. Foi escrito `NETWORK_HOSTING.md` e o binário Linux passa lifecycle local; nenhuma rede externa foi publicada/testada. GATE-09 continua aberto para equipes online, implantação/conectividade real e aceitação restante.

- Atualização 2026-12-05 — AW v4 agora integra arena autoritativa 2v2 local: quatro clientes/sessões, slot estável por cliente, reconexão, espectadores read-only e replay terminal verificado pelo servidor; E2E Godot com quatro cenas animais passou. Preserva duelo AW v3. Não há download/playback de replay v4 nem hosting remoto; GATE-09 permanece parcial. Evidência `.agent/checkpoints/network-online-team-arena-v1.md`.

- Atualização 2026-12-05 — A apresentação da arena agora possui strips autorais de ataque básico e especial para as quatro criaturas-base; especiais exibem carga, impacto e recuperação, sem afetar hash de combate. Quatro capturas conferidas e validador de proveniência PASS. Não fecha GATE-02/03/08: variedade de criaturas/evoluções/estados, fusões e QA integral permanecem na sequência. Ver `.agent/checkpoints/0142-authored-special-attack-roster.md`.

- Atualização 2026-12-05 — Reações de impacto animadas adicionadas para as quatro criaturas-base: strips distintos 4×1, quatro quadros temporizados, prioridade visual a hit e recuperação automática, sem mutação de hash de combate. Smokes de hit/especial/ataque, capturas OpenGL revisadas e validação de assets passaram (16 tiras integradas). Reações de evoluções e estados completos permanecem pendentes; não aprova GATE-02/03/08. Checkpoint `.agent/checkpoints/0143-authored-hit-reactions-roster.md`.

- Atualização 2026-12-05 — O destino Settings no menu principal agora abre mixer de som e painel rolável com os 17 controles remapeáveis. Smokes e captura visual passaram; reset padrão está exposto e não foi ativado em teste para preservar preferências locais. Acessibilidade global e outras interfaces seção 34 permanecem pendentes. `.agent/checkpoints/0144-main-menu-settings-controls.md`.

- Atualização 2026-12-05 — Pipeline agora produz contact sheet reproduzível das 16 tiras do roster-base e sidecar com hashes de entrada/saída. Captura revista; arte/evoluções/estados restantes ainda necessários, nenhum gate global aprovado. `.agent/checkpoints/0145-animation-roster-contact-sheet.md`.

- Atualização 2026-12-05 — benchmark de combate AI-only v4 analisado: 100.224 partidas, 232 seeds sem lacunas, zero timeout, SHA dos 11 inputs íntegros e reprodução do seed 2257 byte-idêntica. O relatório estratificado sinaliza desvios que exigem análise causal; GATE-07 fica aberto. `.agent/checkpoints/0146-ai-combat-benchmark-v4-analysis.md`.

- Atualização 2026-12-05 — guarda e esquiva agora usam perfis visuais por espécie nas quatro criaturas-base; smoke em dois lados/hash invariável e oito capturas OpenGL revisadas. Restam estados da seção 12 e aceitação integral de arena. `.agent/checkpoints/0147-species-guard-dodge-poses.md`.

- Atualização 2026-12-05 — ataques pesados agora têm poses paramétricas distintas por espécie nos quatro animais-base; smoke leve/pesado em ambos os lados mantém hash inalterado e quatro capturas OpenGL revisadas. Ainda usam strips de ataque básico; estados restantes e GATE-02/03/08 pendentes. `.agent/checkpoints/0148-species-heavy-attack-poses.md`.

- Atualização 2026-12-05 — salto/queda/aterrissagem têm perfis paramétricos próprios para as quatro criaturas-base no controle do jogador; smoke de hash invariável, regressão visual e 12 capturas OpenGL dentro do arco físico. Rival sem ação de salto e strips aéreos dedicados continuam pendentes; GATE-02/03/08 abertos. `.agent/checkpoints/0149-species-airborne-poses.md`.

- Atualização 2026-12-05 — primeiro executável local Linux/X11 x86_64 de depuração compilado; runtime headless e gráfico passaram 120 frames. Marco de pausa solicitado pelo proprietário, não conclusão do produto: release/1.0, requisitos e gates permanecem abertos. `.agent/checkpoints/0150-local-linux-debug-build.md`.
