# Plano de balanceamento

Balanceamento será orientado por simulações reproduzíveis e métricas, mantendo telemetria e versão de regras. Registrar composição, duração, resultados, uso de habilidades, dano, controle e desigualdade entre opções. Nenhum resultado é presumido nesta fase. Critérios detalhados de combate, fusões, progressão e normalização seguem `PROJECT_SPEC.md`.
# Progressão local inicial

A implementação inicial concede 25 XP por luta com ação do jogador e 100 XP extras por vitória ativa, com nível até 100. Esses valores são protótipos, não aprovados como balanceamento: ainda precisam ser medidos por duração, diferença de poder, participação, repetição e abandono. O multiplayer deverá usar autoridade de servidor e controles contra abuso antes de reutilizar recompensas.

As 12 classes agora têm efeitos especiais funcionais, e fusões de classe ativam os efeitos de ambas as classes componentes. Os valores e interações são protótipos: ainda não foram submetidos a simulações, análise de partidas, testes competitivos ou validação de telemetria. Isso não significa que as 66 fusões de classe ou as 66 fusões elementais tenham comportamentos completos.


A curva configurável agora segue a referência integral da especificação em `content/progression_rules.json`: `round(75 + 25L + 8L²)`, até o nível 100. A fórmula e os limiares exatos são testados. Recompensas por atividade, ritmo de progressão, abusos e equilíbrio entre PvE/PvP continuam sem avaliação e sem aprovação. Evidência: `.agent/evidence/progression-xp-curve-v1.md`.

## Orçamento parcial de classe — protótipo de laboratório

O laboratório AI-only possui um experimento versionado de 15 pontos totais para ataque, defesa, mobilidade, controle e suporte, com ratings em 1–5. A projeção é determinística e preserva a soma. Essa sub-regra não constitui o orçamento competitivo da especificação: não cobre perfil de espécie/HP/dano/alcance, energia, recuperação, combos, invulnerabilidade, passivos ou sinergias. A matriz segue desequilibrada (168–120 em duelos e 91–53 em equipe, lado vermelho); não aprovar ou publicar regras competitivas a partir dessa amostra.
