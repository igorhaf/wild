# Matriz AI-only de estilos v2

Data: 2026-12-04
Implementação: `06adf55`
Relatório: `ai-style-matrix-v1.json`
SHA-256: `336be00be6485cb291b061aa959047f30dbbee6e17a19e57ba4e130eb3d88ba8`

## Escopo e resultado

O runner usa a cena de arena em simulação headless fixa a 60 Hz. Percorre os seis pares não ordenados do elenco-base (`ember_fox`, `moss_badger`, `river_otter`, `amber_beetle`), em ambas as posições, para cada um dos 12 estilos listados em `PROJECT_SPEC.md`: agressivo, defensivo, oportunista, técnico, longa distância, corpo a corpo, suporte, controle, especialista em combos, iniciante simulado, adaptativo e aleatório controlado. Isso gera 72 pares espelhados e 144 combates, cada um limitado a 7.200 ticks.

Resultado: 144/144 partidas completas, sem timeout. 58/72 pares foram invariantes à troca de lado; 14 divergiram. Vitórias observadas: Amber Beetle 66, Ember Fox 47, River Otter 28, Moss Badger 3. Esses números são um sinal de desequilíbrio na amostra diagnóstica, sem calibração para persegui-los.

O runner reutiliza uma instância da arena e oferece `combat_benchmark_fast_mode`, que pula trace por tick, áudio, HUD e partículas e desativa gravação de telemetria em disco. O smoke comparou duelo normal e rápido e confirmou telemetria/resultados e hash final iguais. A política `combo_specialist` usa janela de cadeia conectada nos dois lados; smoke confirma pelo menos uma cadeia real azul e vermelha.

## Reprodutibilidade e verificação

- Duas execuções consecutivas de `make benchmark-styles`: 144/144 completas em ambas, JSON byte-idêntico; SHA-256 acima.
- `ai_only_smoke`: os 12 estilos terminam o duelo real contra o agressivo; verifica identificação na telemetria, replays determinísticos já cobertos, equivalência do modo rápido e combo conectado em ambos os lados.
- `make test`: PASS — import Godot, onze smokes de gameplay e validadores de ativos/proveniência e conteúdo.

## Limites obrigatórios ainda abertos

Esta matriz não conclui `arena.combat_lab` nem aprova gate. Ela só usa quatro criaturas-base e carga padrão, sem estratificação por classe, elemento, fusão ou progressão; não executa 100.000 partidas, intervalos de confiança ou relatório completo de anomalias. Não há ações de suporte em equipe ligadas à observação `ally_needs_support`; o estilo longa distância ainda não dispõe de ataque de projétil próprio. Os estilos técnico/controle/adaptativo são heurísticas iniciais, não políticas validadas como contrajogadas. A amostra mostra forte diferença entre criaturas e 14/72 divergências laterais; causa e balanceamento continuam abertos.
