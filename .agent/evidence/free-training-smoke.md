# Evidência — treinamento livre

Data: 2026-12-04
Escopo: subunidade `arena.free_training`, parte de `arena.multifighter_modes`.

## Implementação

- O ciclo de modo segue FFA → sobrevivência → chefe → treinamento livre → 1v1.
- O texugo Brambleback serve como alvo passivo de anatomia animal; não persegue nem ataca.
- O jogador não recebe dano e o modo não encerra em KO. O alvo fica em recuperação por 1 s, então volta com HP cheio.
- HUD registra dano causado na sessão e melhor tamanho de combo; Enter reinicia posições, vida, recargas e métricas.
- A sessão é fixa e local; não muda recompensas/XP.

## Verificação reproduzível

- `team_arena_smoke`: PASS; transição do chefe, dummy imóvel, invulnerabilidade, KO/recovery, contagem de dano, preservação durante recovery, reset por Enter e saída para duelo.
- `combat_determinism_smoke`: PASS; duas repetições de 90 ticks com dano/recuperação produziram logs e hashes finais iguais.
- `make test`: PASS; import Godot, todos os smokes, validação de assets/proveniência e conteúdo.
- Logs: `.agent/logs/team-arena-smoke.log`, `.agent/logs/combat-determinism-smoke.log` e logs do `make test`.

## Inspeção visual

- Captura OpenGL via `xvfb-run -a godot --path . --script res://tools/capture_team_arena.gd`, 1280×720: `arena-free-training-1280x720.png`.
- SHA-256: `0d09a84770ae3ece1336598b9c9a9d1eb4b7645f47233f9d2dffc7997649e98b`.
- Revisei rótulo TRAINING, vida do dummy, métricas e posição relativa das duas criaturas.

## Limites

Não há opções de alvo/dificuldade, gravação/comparação de strings de combo, visualização de hitboxes, frame data, reset individual de cooldown, sandbox de fusões ou export de replay. A matriz completa de modos e os gates do Goal permanecem abertos.
