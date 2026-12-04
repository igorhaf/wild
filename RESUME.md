# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`.
2. Verificar `git status` e preservar alterações existentes, em especial o arquivo vazio `goal` preexistente.
3. Rodar `make test` antes de continuar.
4. Unidade concluída mais recente: `arena.run_jump_counter` em `e7878c7` — corrida/salto por espécie, golpes aéreos, janela de contra-ataque e smoke/replay determinísticos; `make test` passou.
5. Continuar `arena.vertical_slice`: implementar hitstop, derrubada e recuperação; depois modos coletivos/cooperativos, áudio e os demais gates da especificação. Avançar também a evolução ramificada e maestria, mundo procedural e demais sistemas especificados.
6. Atualizar testes, capturas, estado, evidências e checkpoint local; seguir o roadmap sem desativar o Goal.

O Goal permanece ativo. Não aprovar gates até que seus critérios completos em `PROJECT_SPEC.md` tenham evidências reproduzíveis.
