# Laboratório AI-only com fusões v4

Data: 2026-12-04
Implementação: `a9a4577`
Relatório: `ai-style-matrix-v1.json`
SHA-256: `ab4cf9845741569372f4b2273d01b671ded618e5262a46470df531e079d94257`

## Carga e amostragem

A arena Godot roda headless em simulação fixa de 60 Hz, com limite de 7.200 ticks por partida. A matriz cobre 12 estilos, os seis pares não ordenados das quatro criaturas-base e ambos os lados. Para cada combinação estilo/par executa loadouts base e loadouts com fusão de classe e elemento: **288/288 partidas completas, zero timeouts**.

No bloco base, cada uma das 12 classes e dos 12 elementos aparece em 24 partidas; 48 combinações classe-elemento aparecem em seis partidas cada. No bloco fundido, a amostragem cíclica cobre as 66 fusões de classe e as 66 fusões elementais, todas com amostra observada de quatro ou seis partidas. Não cobre a combinação cartesiana de fusões. Há intervalos de Wilson de 95% para cada resumo de loadout.

Duas execuções consecutivas produziram JSON idêntico, SHA-256 `ab4cf9845741569372f4b2273d01b671ded618e5262a46470df531e079d94257`. `make test` passou: import Godot, onze smokes de gameplay, validadores de ativos/proveniência e conteúdo. `ai_only_smoke` também repetiu um duelo com a mesma fusão nos dois lados e comparou telemetria e hash final.

## Mudanças verificadas

- O agente vermelho usa estatísticas, custos/recarga, alcance, mecânicas de classe e efeitos elementais de loadout fundido, de modo equivalente ao lado azul.
- O hash por tick agora inclui IDs de classes/elementos primários e parceiros e as flags de fusão dos dois combatentes. A telemetria final registra classe, elemento e IDs das fusões de cada lado.
- O runner seleciona pares de fusão de forma determinística e amostrada; os resumos separam a matriz base da matriz fundida.
- O relatório aponta divergências de espelhamento, partidas não resolvidas e intervalos marginais de Wilson que não contêm 50%.

## Sinais observados

Foram invariantes 113 de 144 comparações espelhadas; 31 divergiram. Não houve partidas não resolvidas. O detector listou 28 casos de loadout com intervalo de Wilson não ajustado que exclui 50%. Esses alertas são exploratórios: as amostras por fusão têm n=4 ou n=6, combinações e resultados não são independentes, e não foi aplicada correção para múltiplas comparações. Eles servem para priorizar novas simulações, não sustentam tuning ou aprovação de equilíbrio.

## Limites e próxima etapa

O benchmark ainda não varia nível/experiência ou composições de equipe. A política `support` não executa comportamento de aliado, e `long_range` não tem projétil dedicado. A amostragem não é um ensaio representativo de todos os loadouts e executou 288, não as 100.000 partidas completas exigidas. `arena.combat_lab` permanece em progresso e nenhum gate está aprovado.

Próximo: incluir progressão e cenários de equipe; ligar suporte a necessidades reais dos aliados e adicionar ação de projétil; completar detecção de anomalias e investigação das 31 divergências; escalar a execução determinística para pelo menos 100.000 combates completos. O restante do Goal e os executáveis de PC continuam obrigatórios.
