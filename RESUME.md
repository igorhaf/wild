# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`.
2. Verificar `git status` e preservar alterações existentes, em especial o arquivo vazio `goal` preexistente.
3. Rodar `make test` antes de continuar.
4. Unidade concluída mais recente: `arena.combat_action_phases` — ataques temporizados por perfil de espécie, fases de dash e recuo de dano; `make test` e seis capturas OpenGL passaram/revisadas.
5. Continuar `arena.vertical_slice`: animar habilidades especiais e ataques por espécie, melhorar efeitos/áudio e revisar cenas contra os critérios artísticos. Depois avançar evolução ramificada e maestria, mundo procedural e demais sistemas especificados.
6. Atualizar testes, capturas, estado, evidências e checkpoint local; seguir o roadmap sem desativar o Goal.

O Goal permanece ativo. Não aprovar gates até que seus critérios completos em `PROJECT_SPEC.md` tenham evidências reproduzíveis.
