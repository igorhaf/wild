# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`.
2. Verificar `git status` e preservar alterações existentes, em especial o arquivo vazio `goal` preexistente.
3. Rodar `make test` antes de continuar.
4. Subitem concluído mais recente: `arena.multifighter_2v2_slice` — protótipo local com dois aliados autônomos, hitboxes/vida individuais, eliminação de equipe e revanche. Evidência `.agent/evidence/team-arena-smoke.md`; última suíte `make test` passou.
5. Continuar `arena.multifighter_modes`: migrar progressivamente as referências principais para o modelo de equipes e cobrir a matriz local/online exigida; o protótipo 2v2 ainda não representa todos os modos. Depois, evolução ramificada/maestria, mundo procedural e demais sistemas especificados.
6. Atualizar testes, capturas, estado, evidências e checkpoint local; seguir o roadmap sem desativar o Goal.

O Goal permanece ativo. Não aprovar gates até que seus critérios completos em `PROJECT_SPEC.md` tenham evidências reproduzíveis.
