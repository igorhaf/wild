# Evidência — auditoria AI-only espelhada v2

Data: 2026-12-05. Escopo: seis pares não ordenados do roster base, ambos os lados, simulação real a 60 Hz. Inclui especiais e perfis atuais; é diagnóstico de matchup, não aprovação de equilíbrio.

## Resultado

- 12/12 partidas concluídas, zero timeouts.
- Três dos seis pares preservaram espécie vencedora e inverteram lado ao espelhar.
- Três pares continuam favorecendo o lado vermelho nas duas orientações: Ember Fox × River Otter, Ember Fox × Amber Beetle e River Otter × Amber Beetle. A amostra contém 9 vitórias vermelhas e 3 azuis; não permite inferência de equilíbrio global.
- Duas execuções consecutivas do runner produziram JSON idêntico, SHA-256 `ae6d721a50c839ac0788d22bd1b110c80d0a48380c80f5ce9f6d98867dafa77f`. `.agent/evidence/ai-mirror-matrix-v2.json` preserva telemetria e traços do par Ember/Amber.

## Correção focal

O AI azul agora atualiza a orientação para o alvo atual antes de avaliar alcance e ataque, inclusive após os atores se cruzarem. `ai_only_smoke` verifica o alvo atravessando nos dois sentidos. A matriz repetida depois da alteração manteve o mesmo SHA-256/resultados; a correção resolve o caso de orientação obsoleta, mas não explica nem reduz a assimetria medida.

## Verificações

- `ai_only_smoke` — PASS, incluindo a checagem nova de orientação bilateral, replay, estilos, especiais e ausência de recompensa.
- Runner `tools/run_ai_mirror_matrix.gd` — PASS duas vezes antes e duas vezes depois da alteração; outputs byte a byte idênticos (`ae6d…a77f`).
- `make test GO=<Go 1.27.4> GODOT=<Godot 4.6.1>` — PASS, saída 0: suíte Godot completa, Go, fluxo de cenas, validadores de assets/áudio/conteúdo e benchmark unitário.

## Próxima investigação

O defeito de orientação ficou coberto, mas não causava a vantagem vermelha. O próximo trace deve executar os dois lados espelhados lado a lado e comparar, por criatura, as primeiras decisões, início de golpe, hitbox ativa, interrupção, cooldown e estado pós-tick para localizar a primeira divergência causal. Não ajustar atributos antes desse diagnóstico. `arena.multifighter_modes`, laboratório de combate e GATE-05 continuam em progresso.
