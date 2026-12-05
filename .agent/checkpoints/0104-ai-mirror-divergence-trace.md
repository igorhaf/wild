# Checkpoint 0104 — trace de divergência AI-only espelhada

- Tarefa: `arena.ai_mirror_actor_schedule_trace_v1`.
- Alteração de runtime: o especial da IA vermelha em AI-only guarda intenção e aplica energia/cooldown após regen e atualização de cooldowns do tick, no mesmo estágio lógico do comando azul.
- Instrumentação: `tools/trace_ai_mirror_divergence.gd` e alvo `make trace-ai-mirror-divergence`; compara snapshots canônicos por criatura em três pares espelhados até o fim da luta e registra decisões/eventos no entorno da primeira divergência.
- Verificação: `ai_only_smoke` PASS; trace PASS em duas execuções byte idênticas, SHA-256 JSON `75c58dc858b0990d2c5b166877066f73c96cfa23fbe70527a546415218a7026f`; `make test GO=/tmp/anima-go/go/bin/go GODOT=/home/meada/.local/bin/godot` PASS, saída 0.
- Achado: primeiras divergências nos ticks 25 (Ember/River), 21 (Ember/Amber), 20 (River/Amber), junto a impactos/interrupções de especiais; ainda não explica causalmente a vitória final de Red.
- Estado: tarefa de trace completa; matriz lateral, balanceamento, modos multifighter integrais e GATE-05 continuam abertos.
