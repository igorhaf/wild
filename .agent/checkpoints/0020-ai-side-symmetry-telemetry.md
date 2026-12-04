# Checkpoint 0020 — baseline de simetria lateral e telemetria local

Date: 2026-12-04
Implementation commit: `90ffbb3`

## Entregue

- Controladores azul/vermelho de AI-only usam a mesma aproximação por hitbox, corrida, ataque leve, duração, dano e modificador de classe.
- Ambos usam mobilidade declarada e, para Berserker, acumulam o mesmo impulso por acerto. O hash da simulação inclui esses estados.
- Especiais/guarda sem contraparte estão desativados para os dois agentes neste baseline.
- Cada partida concluída é anexada a `user://telemetry/arena-matches.jsonl` em schema 1, sem inputs crus ou dados do perfil.
- `ai_only_smoke` valida repetição determinística, presença dos dois lados na telemetria e um confronto com os lados trocados.

## Verificação

- `make test`: PASS — import Godot, onze smokes de gameplay, validadores de ativos/proveniência e conteúdo.
- No par Ember Fox × Moss Badger, Ember venceu tanto azul quanto vermelho quando a posição foi trocada. A amostra mostra a espécie vencedora preservada ao inverter lados.
- Captura e limites numéricos registrados em `.agent/evidence/ai-side-symmetry-telemetry.md`; log focado `.agent/logs/ai-only-smoke.log`.

## Limites

Um único par-base não prova equilíbrio geral. Não foram medidos todos os confrontos, classes, estilos de agente, fusions, evoluções ou progressão; especiais e guarda não participam do baseline espelhado. O motor headless em lote, matriz estratificada de classes/poderes, 100.000 combates e modos casual/competitivo/livre continuam obrigatórios. Nenhum gate foi aprovado; `arena.multifighter_modes` e o Goal único continuam ativos.
