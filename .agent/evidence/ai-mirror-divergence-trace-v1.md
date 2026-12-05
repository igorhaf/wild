# Evidência — primeira divergência de AI-only espelhado v1

Data: 2026-12-05. Godot 4.6.1. Este diagnóstico não aprova equilíbrio nem GATE-05.

## Método

- `tools/trace_ai_mirror_divergence.gd` executa lado a lado as duas orientações de Ember Fox × River Otter, Ember Fox × Amber Beetle e River Otter × Amber Beetle, com estilo agressivo, seed 2026 e simulação fixa a 60 Hz.
- O estado é comparado por criatura depois de cada tick, refletindo X e orientação horizontal conforme o lado. São registrados decisões, eventos de combate, estado de ataques/especiais, HP, energia, estados, RNG e hash terminal. As seis lutas foram executadas até resultado terminal.
- Duas execuções produziram o mesmo JSON, SHA-256 `75c58dc858b0990d2c5b166877066f73c96cfa23fbe70527a546415218a7026f`.

## Primeira divergência observada

| Par | Tick | Campos que divergem primeiro | Evento no tick | Resultado forward / reverse |
| --- | ---: | --- | --- | --- |
| Ember Fox × River Otter | 25 | HP, posição, especial, impacto, estados e métricas dos dois | Forward: especial de Ember acerta e interrompe River. Reverse: especial de River acerta e interrompe Ember. | Red / Red; 459 / 477 ticks |
| Ember Fox × Amber Beetle | 21 | posição e estado especial de Ember | Especial de Amber acerta e interrompe Ember; Ember inicia especial no mesmo tick. | Red / Red; 196 / 343 ticks |
| River Otter × Amber Beetle | 20 | posição e estado especial de River | Especial de Amber acerta e interrompe River. | Red / Red; 264 / 433 ticks |

O trace identifica o primeiro passo em que os estados deixam de ser equivalentes. Esses eventos coincidem com impactos/interrupções de especiais; não isolam ainda por que as lutas completas acabam favorecendo Red. O JSON mantém quatro ticks anteriores e até três posteriores ao primeiro desvio para reprodução e inspeção.

## Ajuste focal e verificações

- A coleta inicial revelou ordem desigual para o especial do rival AI-only: custo e cooldown eram aplicados antes da regeneração/cooldown daquele tick, enquanto o comando azul era resolvido depois. O rival agora registra a intenção e aplica custo/cooldown após a atualização dos recursos e cooldowns, antes do avanço das fases de ataque/especial.
- O trace tem uma asserção de regressão: energia não pode ser o primeiro campo divergente nos três pares escolhidos. A primeira divergência registrada passou a ocorrer durante os eventos de especial mostrados na tabela.
- `ai_only_smoke` — PASS após o ajuste, incluindo replay, estilos, fusões, métricas, recompensa e orientação do alvo.
- `trace-ai-mirror-divergence` e duas execuções diretas do mesmo runner — PASS; hashes/resultados terminais idênticos.
- `make test GO=/tmp/anima-go/go/bin/go GODOT=/home/meada/.local/bin/godot` — PASS, saída 0; suíte de gameplay/RPG/menu/minigames/rede, fluxo de cenas, validadores de assets/áudio/conteúdo e benchmark unitário.

## Limites

Os três pares ainda terminam com vitória de Red nas duas orientações. A matriz base permanece em 3/6 pares com essa condição. Este resultado localiza o primeiro estado divergente, mas não comprova causalidade para o resultado terminal, equilíbrio global, 4×4, modos com loadout ou aprovação do gate. Não foram alterados atributos de criatura. A próxima investigação deve comparar a aplicação de impacto/interrupção de especiais e os estados imediatamente antes da resolução, mantendo GATE-05 e `arena.multifighter_modes` abertos.
