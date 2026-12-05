# Checkpoint — perfis visuais de guarda e esquiva por espécie

- Data: 2026-12-05
- Tarefa: `arena.guard_dodge_visual_profiles_v1`
- Dependências: `arena.vertical_slice`, `quality.animation_roster_contact_sheet_v1`.

## Alterações

- `scripts/arena_attack_visuals.gd` agora aplica perfis paramétricos próprios para guarda e esquiva do Ember Fox, Moss Badger, River Otter e Amber Beetle. Guarda varia compressão/apoio/inclinação; esquiva varia alongamento e inclinação pelo pulso de dash.
- A camada é somente de apresentação, aplicada depois da pose base. Não altera simulação, propriedades de combate, hitboxes ou hurtboxes.
- O smoke cobre as quatro espécies nos dois times, exige quatro poses distintas por estado/lado e confere invariância de `_simulation_state_hash()`.

## Verificação

- `make arena-guard-dodge-visual-smoke`: PASS para os oito perfis por time; hash de simulação inalterado.
- `make capture-guard-dodge-visuals`: PASS; oito capturas de runtime OpenGL a 1280×720 foram inspecionadas visualmente.
- Evidência e hashes: `.agent/evidence/arena-guard-dodge-visual-profiles-v1.txt`; log de teste `.agent/logs/arena-guard-dodge-visual-smoke.log`; capturas listadas no arquivo de evidência.

## Limites

Só completa variação de apresentação para guarda e esquiva nas quatro criaturas-base. O catálogo da seção 12 ainda precisa de caminhada/corrida/salto/queda/aterrissagem, pesado/à distância, estados de controle, nocaute/vitória/derrota, canalização/transformação/evolução/interação/descanso e natação/voo aplicáveis. GATE-02, GATE-03 e GATE-08 permanecem abertos; a arena vertical slice segue em progresso.
