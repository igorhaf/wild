# Equipamento e progressão no loadout competitivo

Data: 2026-12-04 · Ruleset trial v0.2.0 · Matriz v21 SHA-256 `6327a081164d3f65778b91d25fb62bbb5e1b9e498f41ff05a4d768e621fe028c` · fontes SHA-256 `a54bbfb57bf24469513a0aedfc696dfddd0794c39f628604784d89b87b730fc8` · captura SHA-256 `b87d27289280566065b33a85493db80d4c00a2d5d9bd7789902bfba68f600cc3`

## Implementação

O ruleset local empresta seis amuletos compatíveis com criaturas em um slot de foco. Equipamento contribui modificadores nos 15 ratings antes de bounded water-filling. O nível real da criatura selecionada escolhe uma faixa determinística: sprout 1–10, trail 11–30, adept 31–60 ou elder 61–100. A faixa e o amuleto são copiados para o adversário local, mantendo as duas fichas no orçamento de 45. Fontes, faixas e ratings efetivos entram no estado simulado e no hash. Partidas competitivas não concedem XP nem alteram o perfil.

O catálogo atual é um loadout competitivo emprestado. Inventário persistente, economia, troca e obtenção PvE de equipamentos ainda não foram implementados. Valores de amuletos e faixas são provisórios e não aprovados para equilíbrio.

## Verificação

O smoke usa um perfil isolado nível 25, confirma equipamento e faixa espelhados, efeito sobre a alocação, fronteiras de nível, bounds e soma 45, combate real e perfil sem mutação. `make test` e o validador de conteúdo passaram. Duas matrizes byte-idênticas: 432/432 completas, incluindo 288 duelos e 144 lutas de equipe; cobrem 28 pareamentos item/faixa espelhados. Duelos: azul 123, vermelho 165; equipes: azul 53, vermelho 91; espelhos 31/144 divergentes. SHA `6327a081164d3f65778b91d25fb62bbb5e1b9e498f41ff05a4d768e621fe028c`. O relatório por estrato registra amostras pequenas (8–12 duelos e 4–6 equipes por pareamento), portanto não comprova equilíbrio.

## Limites

Faltam inventário/economia persistentes e integração PvE, modalidades casual/livre/online e servidor autoritativo, amostragem de 100.000 partidas, equilíbrio estatístico e os demais gates da especificação. Nenhum gate foi aprovado.
