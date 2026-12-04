# Retomada — recuo de IA de longa distância

- Última unidade `arena.ai_ranged_disengage_v1`, implementação `1e9884d`: líder vermelho pode recuar abaixo do alcance mínimo mesmo dentro da hitbox corpo a corpo. Trace decisional repetido e matriz repetida; 432/432 partidas completas, SHA-256 matriz `bd173e66533b691fa18a07814fb0fec7d4b05b0785c140edcc279aed44928118`; recuos verificados 89/67 em duas orientações. O viés global vermelho ainda é 96–48; nenhuma aprovação de balanceamento. `make test` passou. Evidência nos relatórios AI matrix e target trace.
- Próximo: ampliar o trace a múltiplos estilos/pares e localizar o restante da assimetria; estratificar XP/níveis sob teto PvP; continuar laboratório até pelo menos 100.000 partidas completas.
- Goal nativo ativo, separado de Orbit. Preservar `goal`; sem publicação/distribuição.

# Retomada — trace 2v2

- Última unidade `arena.team_target_trace_v1`, ferramenta `42c5034`: trace determinístico do par long-range Ember/Otter em duas orientações. Azul venceu ambas; líderes dispararam 12 vs 2 e 12 vs 7; alvo vermelho chegou a 142,32 unidades, abaixo do alcance de projétil 145. Duas execuções byte-idênticas (SHA-256 `973dcda956ba3d82d6adaff835141a0c3ecd2a6b705a16e69e4e86b3e2a57333`). A intenção de movimento não está no trace, então a causa não foi provada. Evidência `.agent/evidence/ai-team-nearest-target-trace-v1.md/json`.
- Próximo: registrar decisão/intenção por tick, reproduzir com outros pares/estilos e caracterizar o viés antes de qualquer ajuste; estratificar níveis/XP, contrajogo e subir o laboratório para 100.000 lutas. Nenhum gate de equilíbrio aprovado.
- Goal nativo ativo, separado de Orbit. Preservar `goal`; sem publicação/distribuição.

# Retomada — assimetria 2v2

- Unidade atual `arena.ai_team_nearest_target_v1`, implementação `6429f73`: ambos os líderes AI-only consideram o oponente ativo mais próximo. Benchmark repetido: 432/432 completos, zero timeout, SHA-256 `ce891e76f7d6068f98750ae139d74a97e3f24f6fe823db74ccb33203164541c9`; `make test` passou. Viés 2v2 agora vermelho 95–49 (a matriz anterior tinha viés azul 102–42), 43/72 espelhos trocaram lado. É uma anomalia, sem gate aprovado. Evidência `.agent/evidence/ai-style-matrix-v1.md/json`.
- Próximo: gravar traces de equipe para localizar origem do viés; estratificar níveis/XP sob teto competitivo; investigar divergências e contrajogo de projéteis; avançar para 100.000 combates completos reproduzíveis.
- Goal nativo ativo, separado de Orbit. Preservar `goal`; sem publicação/distribuição.

# Retomada — laboratório AI 2v2

- Unidade atual `arena.team_support_matrix_v1`, implementação `3149946`: benchmark simula suportes autônomos em equipe. Duas execuções de `make benchmark-styles` foram byte-idênticas (432/432 partidas, SHA-256 `f88a71646b4837993a617ed9317514f562884887ad23aba9e2e1f87d3e55b76c`); `make test` passou. 2v2 teve 102 vitórias azuis/42 vermelhas; anomalia ainda sem causa. Evidência em `.agent/evidence/ai-style-matrix-v1.md/json`.
- Próximo: incluir progressão/níveis estratificados com teto PvP explícito; analisar traces da assimetria 2v2 e espelhos existentes, obter contrajogo e mais amostras de projéteis, então alcançar 100.000 combates completos. Nenhum gate de equilíbrio aprovado.
- Goal nativo ativo e separado de Orbit. Preservar `goal`; não publicar/distribuir externamente.

# Retomada — unidade atual

- Última unidade: agente autônomo de suporte 2v2 (`arena.team_support_agent_v1`), commit `55d3eda`. Cura/protege aliado ferido ou afetado, procura o aliado, aplica cooldown; telemetria/hashes incluem ações de suporte. `make test` passou; evidência `.agent/evidence/team-support-agent-v1.md`.
- Próximo: ligar cenários reais de equipes ao laboratório AI, estratificar progressão sem crescimento competitivo ilimitado, investigar as 29 divergências de espelho e a taxa diagnóstica de 98,1% do projétil, depois executar ≥100.000 combates completos reproduzíveis. Nenhum gate de equilíbrio está aprovado.
- O Goal nativo permanece ativo e separado de Orbit. Preservar o arquivo `goal` preexistente; não publicar/distribuir.

# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`; verificar `git status` e preservar o arquivo `goal` preexistente.
2. Última unidade: runner determinístico percorreu os seis pares do elenco-base nos dois lados (12 partidas completas, zero timeout); repetição byte-idêntica. Cinco pares passaram o espelho e Ember Fox × Amber Beetle não passou. Evidências `.agent/evidence/ai-mirror-matrix-v1.md` e `.json`; `make test` passou.
3. Próximo: investigar a exceção Ember/Amber (snapshot/fila compartilhada e trace por tick não a resolveram) e ampliar agentes/classes/fusions; construir o laboratório headless estratificado e completar 100.000 combates. Depois implementar arenas casual, competitiva normalizada por orçamento e livre com aviso. Nenhum gate de balanceamento aprovado.
4. Permanecem obrigatórios os demais modos/regras, bots/equipes e multiplayer humano, outros 15 chefes e chefes de exploração, RPG estratégico 4x4, mundo aberto/NPCs, minigames/ferramentas comunitárias, replays completos, fases 2–10, todos os gates e builds de PC finais.
5. Atualizar implementação, progresso, estado, evidências e checkpoint por unidade. O torneio é protótipo local não ranqueado; nenhum gate está aprovado. Não publicar nem distribuir externamente.

O Goal nativo permanece ativo.

- Nova subunidade do laboratório: cinco estilos de agente determinísticos ligados à arena e matriz com 5 estilos × 6 pares do elenco-base × 2 lados = 60 partidas completas, sem timeouts. Duas execuções geraram JSON byte-idêntico (SHA-256 `c0d5dcf4bc03235399b7cb0e711c0b1f2c243f936e36e52bc33d3d6fbcc434c3`). 27/30 pares espelhados passaram; três seguem divergentes. `make test` passou. Evidência `.agent/evidence/ai-style-matrix-v1.md`. Isto não é gate de balanceamento: faltam sete estilos requeridos, estratificação por classes/elementos/fusões, intervalos/análise de anomalias e 100.000 partidas completas. Retomar em `arena.combat_lab`; modo casual/competitivo/livre e todo o restante da especificação permanecem pendentes.

- Última unidade: doze políticas de agente nominalmente cobertas, com combo especialista implementado dos dois lados, e benchmark rápido que preserva hash/resultado. `make benchmark-styles` repetido: 144/144 completo, zero timeout, JSON idêntico (SHA-256 `336be00be6485cb291b061aa959047f30dbbee6e17a19e57ba4e130eb3d88ba8`). Só 58/72 pares espelhados mantêm vencedor; vitórias Amber 66, Ember 47, River 28, Moss 3. `make test` passou. Isso mostra viés, não equilíbrio. A matriz ainda não varia classes/elementos/fusões/nível nem atinge 100.000. `support` sem função em equipe e `long_range` sem projétil permanecem limitações explícitas. Próximo: instrumento de cenários/loadouts estratificados, intervalos/anomalias e execução real de 100.000 partidas; manter casual/competitivo/livre e o restante do Goal abertos.


- Último checkpoint de implementação: `1831bc5` (`feat(arena): stratify combat lab loadouts`). A unidade v3 adicionou especiais/status/telemetria red-side e matriz com 12 estilos, classes e elementos: 144/144 completos, zero timeout; 48 pares classe-elemento × 6 amostras; espelho 57/72. Repetida duas vezes com JSON igual (`6546b63a145ff68d17626e9ae241703ff38c0e7f64b0518efcef3783c91f0508`). `make test` passou. Evidência `.agent/evidence/ai-style-matrix-v1.md`.
- Retomar em `arena.combat_lab`: incluir loadouts de fusão, níveis/progressão e suporte em equipe, corrigir divergências/anomalias, criar projétil de longa distância e rodar pelo menos 100.000 combates completos. Não aprovar balanceamento: n=6 por combinação classe-elemento é insuficiente. Depois seguem casual/competitivo/livre e todos os requisitos restantes.


- Checkpoint mais recente de implementação: `a9a4577`, matriz de combate com fusões. 288/288 partidas completas, sem timeout; classes e elementos base mantêm 24 partidas por ID e 48 pares classe-elemento têm n=6; as 66 fusões de cada catálogo foram cobertas com n=4 ou 6. 113/144 espelhos invariantes, 31 divergentes. Repetição byte-idêntica, SHA-256 `ab4cf9845741569372f4b2273d01b671ded618e5262a46470df531e079d94257`; `make test` passou. Evidência `.agent/evidence/ai-style-matrix-v1.md`.
- Próximo: acrescentar níveis/progressão e equipes, suporte aliado real e projéteis; investigar divergências e sinais do detector sem presumir balanceamento; preparar execução de no mínimo 100.000 partidas completas. Este laboratório não aprova gate. Casual/competitivo/livre e todo o restante de PROJECT_SPEC.md continuam pendentes.


- Unidade adjacente de progressão concluída no commit `8e85ee0`: curva de XP externa/configurável alinhada à fórmula da especificação (`75 + 25L + 8L²`, arredondada), com validação de arquivo e fallback, testes de limites/transições/save e `make test` aprovado. Evidência `.agent/evidence/progression-xp-curve-v1.md`. Recompensas e balanço entre fontes ainda não foram medidos. Próxima ação principal permanece completar laboratório AI-only com níveis e equipes, suporte/projéteis e 100.000 simulações.


- Checkpoint mais recente de implementação: `85b133f`. `long_range` executa projéteis reais na simulação AI-only, nos dois lados; `ai_only_smoke` valida impactos, replay e fast-mode parity. `make test` passou. Benchmark regenerado duas vezes: 288/288 completos, zero timeout; 115/144 espelhos invariantes, 29 divergentes; 66 fusões de classe e 66 elementais cobertas. Long range: 419 lançamentos/411 hits em 24 partidas (98,1%), apenas diagnóstico. JSON SHA-256 `38d73471bfd00f722dbff63920b2d7d4ec96d3c41bb3630a90ce3f56ea3d4fe1`. Evidência `.agent/evidence/ai-style-matrix-v1.md`.
- Retomar `arena.combat_lab`: adicionar equipes e suporte funcional, progressão estratificada sem crescimento PvP ilimitado, contrajogo e investigação de divergências; executar pelo menos 100.000 combates completos. O gate continua aberto; depois seguem casual/competitivo/livre e o restante de PROJECT_SPEC.md.
