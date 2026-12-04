# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`.
2. Verificar `git status` e preservar alterações existentes, em especial o arquivo vazio `goal` preexistente.
3. Rodar `make test` antes de continuar.
4. Unidade concluída mais recente: `arena.hitstop_knockdown_recovery` em `8e47a43` — hitstop por golpe, stagger/queda e recuperação com proteção/inputs; `make test` passou.
5. Continuar `arena.vertical_slice`: refatorar atores/equipes e montar uma primeira arena local 2v2 determinística, sem tratar esse protótipo como cobertura de toda a matriz; depois cooperação, modos online e demais gates. Avançar também a evolução ramificada e maestria, mundo procedural e demais sistemas especificados.
6. Atualizar testes, capturas, estado, evidências e checkpoint local; seguir o roadmap sem desativar o Goal.

O Goal permanece ativo. Não aprovar gates até que seus critérios completos em `PROJECT_SPEC.md` tenham evidências reproduzíveis.
