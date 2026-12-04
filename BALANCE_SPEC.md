# Plano de balanceamento

Balanceamento será orientado por simulações reproduzíveis e métricas, mantendo telemetria e versão de regras. Registrar composição, duração, resultados, uso de habilidades, dano, controle e desigualdade entre opções. Nenhum resultado é presumido nesta fase. Critérios detalhados de combate, fusões, progressão e normalização seguem `PROJECT_SPEC.md`.
# Progressão local inicial

A implementação inicial concede 25 XP por luta com ação do jogador e 100 XP extras por vitória ativa, com nível até 100. Esses valores são protótipos, não aprovados como balanceamento: ainda precisam ser medidos por duração, diferença de poder, participação, repetição e abandono. O multiplayer deverá usar autoridade de servidor e controles contra abuso antes de reutilizar recompensas.

As 12 classes agora têm efeitos especiais funcionais, e fusões de classe ativam os efeitos de ambas as classes componentes. Os valores e interações são protótipos: ainda não foram submetidos a simulações, análise de partidas, testes competitivos ou validação de telemetria. Isso não significa que as 66 fusões de classe ou as 66 fusões elementais tenham comportamentos completos.


A curva configurável agora segue a referência integral da especificação em `content/progression_rules.json`: `round(75 + 25L + 8L²)`, até o nível 100. A fórmula e os limiares exatos são testados. Recompensas por atividade, ritmo de progressão, abusos e equilíbrio entre PvE/PvP continuam sem avaliação e sem aprovação. Evidência: `.agent/evidence/progression-xp-curve-v1.md`.

## Orçamentos parciais de capacidade — protótipo de laboratório

O laboratório AI-only possui um orçamento de 15 pontos para os cinco ratings de classe e outro de 12 para dano base/especial, velocidade e alcance do perfil de criatura. A projeção é determinística e preserva as somas. Element Burst também usa energia de runtime, mas não a contabiliza no orçamento. O sistema permanece experimental: HP configurável, orçamento integrado, recuperação, combos, invulnerabilidade, passivos e sinergias ainda faltam. A matriz atual segue desequilibrada (179–109 em duelos e 95–49 em equipe, lado vermelho); não aprovar ou publicar regras competitivas a partir dessa amostra.

## Capacidade parcial e economia de energia (2026-12-04)

O laboratório acrescentou orçamento parcial de 15 pontos para os ratings de classe e 12 pontos para dano base/especial, velocidade e alcance da criatura; ambos usam bounded water-filling e ainda são somente AI-only. Element Burst ganhou energia de runtime: 100 máximo, 5/s e custo-base 30, com multiplicador de fusão, gasto bilateral, bloqueio por saldo, HUD e hash. A energia ainda não faz parte do orçamento total competitivo.

A matriz ampliada e repetida teve 432/432 partidas completas, zero timeout e SHA-256 idêntico `e379509a7190ced9cf2d77d27b902d5e33ce3c765943e128bf7a23e5b55f5e91`. O placar diagnóstico permaneceu 179–109 em duelos e 95–49 em equipe para o vermelho; 41/144 espelhos divergiram. É evidência de execução, não de equilíbrio. HP/orçamento de energia, recuperação, DPS/combo, invulnerabilidade, cura, passivos/sinergias, modo competitivo do cliente e 100.000 combates continuam pendentes. Não aprovar ou publicar regras competitivas a partir desta amostra.

## Vida no perfil de criatura (2026-12-04)

`max_hp` passou a ser dado explícito no roster e rating dentro do orçamento de perfil de criatura, agora 15 pontos distribuídos entre vida, dano base/especial, velocidade e alcance. HP inicial, HP máximo do rival/equipe e teto de cura usam o valor ativo; jogo normal preserva 100 HP no roster atual, laboratório aplica perfil normalizado. Duas matrizes reproduzíveis: SHA-256 `b571fe1ef32f61da12cda1d3899a7aaeefc47fdc1c80a0c69b9c5fb7bfe70994`, 432/432 completas, zero timeout; duelo azul 168–120, equipe vermelho 95–49, 34 espelhos divergentes e 26 ICs de classe fora de 50%. Sinais mistos, gate não aprovado. O orçamento continua dividido e parcial.

## Recuperação e combo no perfil de capacidade (2026-12-04)

O perfil de criatura chegou a sete dimensões/21 pontos, incluindo recuperação calculada do intervalo pós-impacto (menor duração é maior rating) e potencial de combo (soma de dano escalado e janela). O runtime AI-only usa o rating para a duração do ataque e o dano dos hits posteriores. Duas matrizes: 432/432 completas, zero timeout, hash `1b83db4c868601083653c4858c5e562f71d663cca08748da2b469549e3597c97`; duelo vermelho 171–117, equipe vermelha 90–54, 39 espelhos divergentes. Resultado diagnóstico mantém viés e não aprova regra competitiva. Pools classe/criatura ainda separados; DPS/invulnerabilidade/cura/sinergias/passivos e modo competitivo real pendentes.

## Atualização de capacidade (2026-12-04)

O protótipo experimental de criatura AI-only agora projeta 27 pontos entre nove ratings: `max_hp`, `strength`, `special_damage`, `speed`, `reach`, `recovery`, `combo_potential`, `dps` e `invulnerability`. DPS é estimado com dano base/duração mais dano especial por ciclo de energia; invulnerabilidade combina duração de dash e proteção pós-recuperação. Multiplicadores limitados atuam no combate de ambos os lados. Este modelo ainda não é o orçamento único da especificação: ratings de classe somam outros 15 pontos, energia não está incluída, e cura, sinergias e passivos faltam. A matriz de 432 partidas deixou viés vermelho (duelos 167–121, equipes 83–61), com 35 pares laterais divergentes; nenhum gate de balanceamento foi aprovado. Evidência `.agent/evidence/competitive-dps-invulnerability-capacity-v1.md` e matriz v15.

## Energia como rating parcial (2026-12-04)

`max_energy` agora é dado por espécie e está no pool parcial de criatura (30 pontos/10 dimensões). O rating define a reserva e o teto efetivos, além de modular regeneração/custo do especial com limites. Na matriz reproduzida (432 partidas) houve viés vermelho: duelos 168–120, equipes 85–59 e 36/144 divergências laterais. Sem aprovação de balanceamento. Ainda não existe orçamento unificado; classe e criatura usam pools separados, com cura, sinergias e passivos faltando. Matriz v16 e evidência `.agent/evidence/competitive-energy-capacity-v1.md`.

## Projeção unificada — schema ainda sem runtime

Foi definido um schema experimental com exatamente as 15 dimensões do §24, intervalos/bindings/efeitos e orçamento 45, derivado de rating neutro 3 × 15 dimensões. O mesmo projetor bounded water-filling agora serve aos dois normalizadores existentes. O schema de 15 dimensões ainda não está integrado aos loadouts; os pools parciais classe 15 e criatura 30 continuam sendo os usados pela matriz. Nenhum valor é aprovado para PvP: 432 partidas diagnósticas seguem enviesadas para vermelho. Evidência `.agent/evidence/unified-capacity-projection-v1.md/json`.


## Capacidade unificada ligada ao laboratório (2026-12-04)

O laboratório AI-only passou a usar um único vetor de 45 pontos nas 15 dimensões configuradas; espécie, classe, elemento e fusões alimentam as fontes. Cura, sinergias, passivos, energia/economia e os demais efeitos entram no runtime. Os antigos pools separados estão desativados nesse laboratório. A matriz repetida terminou 432/432, com SHA-256 `5dd3fb1656968b124fe8f4733ae6636d1f2b2e2391ea1f1609b0a351bbb2af0e`; duelos 168–120 e equipe 92–52 para vermelho, com 32/144 espelhos divergentes. Continua evidência diagnóstica: nenhum valor competitivo nem gate foi aprovado. Fontes de equipamentos/progressão, estratificação ampla, análise estatística exigida e 100.000 combates ainda faltam.


## Draft local de capacidades emprestadas (2026-12-04)

Uma fatia local permite experimentar quatro animais iniciais e 12 classes/elementos emprestados num duelo humano contra bot, com vetor unificado de 45 pontos por lado e sem XP/perfil. Isso melhora acesso para novos jogadores, mas é ruleset de protótipo não ranqueado; fusions, equipamentos e progressão ainda não estão no draft. A matriz do laboratório segue com vantagem vermelha e 32 espelhos divergentes de 144. Sem aprovação de balanceamento ou gate competitivo.


## Diagnóstico após draft emprestado com fusões (2026-12-04)

Matriz v20 repetida byte a byte: 432/432 partidas, SHA-256 `5cb8156f1412c036413d869c6e1b2997e8b07d2677fdc2074e0706d3e718b29c`. Duelos 168–120 e equipes 92–52 favorecem o vermelho; 32 de 144 espelhos divergiram. A regra de loadout local agora inclui 66 fusões por catálogo, sem alterar o laboratório de amostragem. Evidência diagnóstica apenas; nenhum valor, ranking ou gate foi aprovado.


## Fontes emprestadas por equipamento e nível — matriz v21 (2026-12-04)

Seis amuletos e quatro estratos foram espelhados em 432 partidas; 28 pares de fonte/faixa cobertos. SHA-256 repetido `6327a081164d3f65778b91d25fb62bbb5e1b9e498f41ff05a4d768e621fe028c`. Vitórias: duelos vermelho 165–123; equipe vermelho 91–53; 31 divergências em 144 espelhos. Os pares têm somente 8–12 duelos e 4–6 lutas de equipe; esses dados não demonstram equilíbrio por item ou progressão. Continuam provisórios, sem gate aprovado. Evidências `.agent/evidence/ai-style-matrix-v21.md/json` e `.agent/evidence/competitive-loadout-source-analysis-v1.json`.
