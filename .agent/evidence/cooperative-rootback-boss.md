# Evidência — primeiro chefe cooperativo local

Data: 2026-12-04
Escopo: subunidade `arena.cooperative_rootback_boss_slice` de `arena.multifighter_modes`.

## Implementação

- Crowned Rootback agora aceita uma equipe local de duas criaturas contra o chefe; a segunda vaga é um companheiro controlado pela IA.
- O chefe escolhe o combatente inimigo ativo mais próximo, persegue o alvo e resolve Root Sweep/Moss Quake contra esse alvo. O teste cobre tanto o alvo humano quanto o companheiro.
- Derrotar o companheiro não encerra a partida; revanche restaura equipe e chefe. A vitória cooperativa concede 350 XP adicionais.
- O estado da variante cooperativa entra no hash determinístico. O rótulo identifica `YOU + AI` e o modo `CO-OP BOSS`.

## Verificação reproduzível

- `team_arena_smoke`: PASS; entrada no modo, equipe 2 contra 1, HP aumentado do chefe, ataque da IA ao chefe, seleção/alvo de ataque do chefe contra aliado, KO não terminal, revanche e saída para 1v1.
- `combat_determinism_smoke`: PASS; duas repetições com os mesmos 90 ticks produzem logs e hashes finais idênticos.
- `make test`: PASS; import Godot, oito smokes de gameplay, validação de assets/proveniência e validação de conteúdo.
- Logs: `.agent/logs/team-arena-smoke.log`, `.agent/logs/combat-determinism-smoke.log`, `.agent/logs/editor-import.log` e os demais logs referenciados pelo `make test`.

## Inspeção visual

- Captura OpenGL via `xvfb-run -a godot --path . --script res://tools/capture_team_arena.gd`, 1280×720: `.agent/evidence/arena-coop-boss-1280x720.png`.
- SHA-256: `35b51b97934f4cdf844418ceb3feedfd67957956478134c116411a05e24748d3`.
- Revisei equipe e chefe em tela, HP agregado, rótulos, Root Sweep e área de perigo.
- A captura 2v2 regenerada pelo mesmo helper também foi revista: `.agent/evidence/arena-team-2v2-1280x720.png`, SHA-256 `8a92d48b08dd5281c4995220f72d1dd9e079ba599fb2ef8cd600d23a7af5e1b9`.

## Limites

Isto é um encontro local de um jogador humano acompanhado por IA; não implementa dois jogadores humanos, rede, matchmaking, chefes adicionais, chefes de exploração, regras de torneio nem balanceamento global. Não aprova gates do Goal nem conclui `arena.multifighter_modes`.
