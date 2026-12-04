# Evidência — duelo local IA contra IA

Data: 2026-12-04
Escopo: subunidade `arena.ai_only_duel` da matriz `arena.multifighter_modes`.

## Implementação

- O ciclo local inclui `AI ONLY`, um duelo 1x1 de observação usando duas espécies diferentes do roster. O lado azul executa movimento, aproximação, ataques, habilidade especial, defesa/contra e recuperação por comandos determinísticos; o rival usa o controlador de arena existente e o perfil de espécie selecionado.
- Entrada humana de combate é ignorada durante a partida. O usuário ainda pode sair pelo botão de modo.
- A modalidade não altera XP, vitórias ou partidas do perfil local. O hash de simulação inclui o estado AI-only e o log registra os comandos e hashes por tick.

## Verificação reproduzível

- `ai_only_smoke`: PASS; dois duelos completos com mesma espécie/seed de cenário geram o mesmo log e hash final, resolvem resultado, ignoram tecla de ataque humana, não alteram perfil e retornam a 1v1 pelo botão.
- `team_arena_smoke`: PASS; cobre ciclo CO-OP BOSS → AI ONLY → 1v1 e restauração do rival padrão.
- `make test`: PASS; import Godot, dez smokes de gameplay, validadores de arte/proveniência e conteúdo.
- Log: `.agent/logs/ai-only-smoke.log`; restante dos logs na pasta `.agent/logs/`.

## Inspeção visual

- Captura OpenGL 1280×720 pelo helper `res://tools/capture_team_arena.gd`: `.agent/evidence/arena-ai-only-1280x720.png`.
- SHA-256: `1e4b992e6b2b940cb4c2a88e40d24672dd5cf7a50fffad382423aef96572905a`.
- Revisei rótulo AI ONLY, nomes e posicionamento das criaturas, equipes e barras de vida.
- A captura 2v2 regenerada e revista é `.agent/evidence/arena-team-2v2-1280x720.png` (SHA-256 `1351ab4561d19559c3f68e5a6e2f69afe265fa739739cecd2bf72ded4e687187`).

## Limites

O modo cobre somente duelo local 1x1 de observação. Não implementa simulações AI-only em equipes, controle de habilidade configurável, torneios completos/execução da chave, telemetria de balanceamento ou partidas online. A tarefa ampla `arena.multifighter_modes`, os demais modos e os gates do Goal permanecem abertos.
