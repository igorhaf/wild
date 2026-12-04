# Evidência — tamanhos locais de equipe

Data: 2026-12-04  
Escopo: subunidade `arena.local_team_sizes`, parte de `arena.multifighter_modes`.

## Implementação

- A arena permite selecionar 1v1, 2v2, 3v3 e 4v4 no botão `MODE`; a troca recria os aliados, reinicia a partida e atualiza o HUD.
- Cada lado usa até quatro criaturas distintas da coleção atual, com companheiros IA, alvos independentes e vida agregada proporcional ao tamanho.
- O layout de batalha e os indicadores compactam em equipes grandes para preservar a leitura da luta e do HUD.

## Verificação reproduzível

`make test` passou com Godot 4.6.1.

- `team_arena_smoke` instancia cada tamanho, verifica capacidade de vida, executa reset, troca 2v2→4v4→1v1 e cobre ataque autônomo, dano ao combatente correto, eliminação de equipe e revanche em 2v2.
- Replay determinístico, demais smokes, importação Godot e validadores de conteúdo/ativos passaram na mesma suíte.
- Log: `.agent/logs/team-arena-smoke.log`.

## Inspeção visual

- OpenGL 1280×720: `arena-team-2v2-1280x720.png`, SHA-256 `1351ab4561d19559c3f68e5a6e2f69afe265fa739739cecd2bf72ded4e687187`.
- OpenGL 1280×720: `arena-team-4v4-1280x720.png`, SHA-256 `0ddc48adca847b173701b88728e4e1ab98f8086e5c40411d48ff4300760f4e65`.
- Ambas as capturas foram revisadas; a de 4v4 mantém os oito animais distinguíveis, vida de 400 por lado e rótulo do modo visíveis.

## Limites

Isso verifica tamanhos de equipes locais com IA. Permanecem pendentes regras de todos-contra-todos, sobrevivência, chefes, treinamento, torneios, cooperação, filtros competitivos/casual/livre, batalha IA-only, composição mista selecionável, bots para vagas vazias, online e remoção integral dos aliases legados `player`/`rival`. Nenhum gate foi aprovado.
