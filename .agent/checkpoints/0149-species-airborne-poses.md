# Checkpoint — poses aéreas por espécie

- Data: 2026-12-05
- Tarefa: `arena.species_airborne_visuals_v1`
- Dependências: `arena.species_locomotion_profiles`, `arena.run_jump_counter`.

## Alterações

- A apresentação do combatente controlado agora diferencia salto, queda e aterrissagem para Ember Fox, Moss Badger, River Otter e Amber Beetle, com perfis separados de escala, apoio e inclinação.
- Normalização usa o pico individual de cada perfil (v²/2g), atualmente entre 54,88 e 69,68 px; smoke/capturas usam 85% do pico no salto e 20% na queda. Assim cada altura fica dentro da própria trajetória física e mantém o animal no enquadramento.
- A unidade só apresenta o lutador do jogador: o oponente/slot local ainda não possui ação de salto no contrato atual. A camada continua sem mutar a simulação.

## Verificação

- `make arena-airborne-visual-smoke`: PASS; quatro espécies × três estados com perfis distintos e `_simulation_state_hash()` invariável.
- `make capture-airborne-visuals`: PASS; 12 capturas OpenGL 1280×720 revisadas, com anatomias dentro da tela.
- Regressão focada após a alteração do adaptador: smokes de airborne, heavy, guard/dodge, attack, special e hit reaction passaram.
- Hashes por imagem e evidências de execução: `.agent/evidence/arena-airborne-visuals-v1.txt`.

## Limites

Cobertura visual paramétrica de três estados apenas no lutador controlado; ainda não há tiras autorais específicas de salto/queda/aterrissagem, nem salto implementado para o rival. Natação/voo e demais estados da seção 12 seguem pendentes. GATE-02/03/08 permanecem abertos.
