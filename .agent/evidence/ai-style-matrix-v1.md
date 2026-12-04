# Matriz de laboratório de combate v3

Data: 2026-12-04
Implementação: `1831bc5`
Relatório: `ai-style-matrix-v1.json`
SHA-256: `6546b63a145ff68d17626e9ae241703ff38c0e7f64b0518efcef3783c91f0508`

## Carga e amostragem

A arena headless roda em simulação fixa de 60 Hz com limite de 7.200 ticks por partida. A matriz cruza os 12 estilos de agente com seis pares não ordenados das quatro criaturas-base e ambos os lados: **144 partidas completas, zero timeouts**. A seleção cíclica inclui as 12 classes e 12 elementos-base. Cada classe e cada elemento aparece em 24 partidas; 48 combinações classe-elemento são cobertas, com seis partidas cada. Os resultados têm intervalo de Wilson de 95% por estilo, classe, elemento e combinação classe-elemento.

A execução foi repetida duas vezes após a integração e o JSON foi idêntico byte a byte (SHA-256 acima). `make test` passou: import Godot, onze smokes de gameplay, validação de ativos/proveniência e validação de conteúdo.

## Mudanças verificadas

- O agente vermelho agora pode iniciar especiais com resolução e efeitos de classe/elemento; telemetria registra inícios, acertos, interrupções e cura dos dois lados.
- Efeitos de status relevantes para a arena AI-only alteram ações, movimento, dano e cura; fast benchmark continua sem efeitos de apresentação e sem escrita de telemetria.
- `ai_only_smoke` verifica as doze políticas, especial conectado pelo azul, especial vermelho acertado ou interrompido e equivalência de resultado/hash entre execução normal e rápida.
- Classes e elementos foram distribuídos por amostragem cíclica determinística, sem enumerar todo o espaço de loadouts.

## Leitura dos dados

Na amostra de 24 partidas por classe, as vitórias variam de 10 a 14. Por elemento, variam de 10 a 14. Cada combinação classe-elemento tem somente seis partidas; seus intervalos são amplos e não suportam conclusões de equilíbrio. O espelho lateral preservou o vencedor em 57 de 72 comparações; 15 divergem. Essa matriz é diagnóstica e indica que as diferenças de classe/elemento e de resolução ainda precisam de investigação antes de calibrar valores.

## Limites e próxima unidade

Ainda não há loadouts fundidos, progressão/nível estratificado, combinações de equipe nem implementação funcional de aliado para a política `support`; `long_range` ainda não possui projétil dedicado. A coleta de anomalias não está completa. Foram rodadas 144, não 100.000 partidas. Portanto, `arena.combat_lab` segue em progresso, não há gate de balanceamento aprovado e a próxima unidade deve adicionar cenários de fusão/progressão/equipe e métricas de anomalia antes de escalar o lote para pelo menos 100.000 partidas completas.
