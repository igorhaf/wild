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
