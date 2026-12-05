# Checkpoint — poses de ataque pesado por espécie

- Data: 2026-12-05
- Tarefa: `arena.species_heavy_attack_visuals_v1`
- Dependências: `arena.authored_attack_animation_roster_v1`, `arena.guard_dodge_visual_profiles_v1`.

## Alterações

- A apresentação de ataques pesados agora aplica perfis específicos para Ember Fox, Moss Badger, River Otter e Amber Beetle: antecipação, avanço no impacto e recuperação. As poses leves e pesadas ficam visualmente distintas nos dois lados.
- A animação utiliza as tiras de ataque básico autorais já integradas e acrescenta transformações paramétricas; ainda não existem tiras desenhadas separadas para ataque pesado.
- Efeito limitado à apresentação: sem mudanças de dano, timing, hitboxes, hurtboxes ou regras de combate.

## Verificação

- `make arena-heavy-attack-visual-smoke`: PASS; compara leve/pesado em quatro espécies para Blue/Red e confirma `_simulation_state_hash()` invariável após o adaptador.
- `make capture-heavy-attack-visuals`: PASS; quatro capturas OpenGL 1280×720 revisadas visualmente.
- SHA-256 das imagens e logs: `.agent/evidence/arena-heavy-attack-visuals-v1.txt`.

## Limites

É cobertura paramétrica do ataque pesado na arena vertical slice, não uma tira autoral nova. Estados e famílias anatômicas restantes da seção 12 continuam pendentes; GATE-02/03/08 seguem abertos.
