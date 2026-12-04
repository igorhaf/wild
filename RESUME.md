# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`.
2. Verificar `git status` e preservar alterações existentes, em especial o arquivo vazio `goal` preexistente.
3. Rodar `make test` antes de continuar.
4. Unidade concluída mais recente: `arena.controls_remapping` em `8b8fdf4` — 15 ações com padrões remapeáveis de teclado/gamepad, persistência, painel e teste; `make test` passou.
5. Continuar `arena.vertical_slice`: implementar corrida, salto com altura virtual, golpes aéreos e contra-ataques temporizados no tick fixo; depois seguir para os demais gates. Avançar também a evolução ramificada e maestria, mundo procedural e demais sistemas especificados.
6. Atualizar testes, capturas, estado, evidências e checkpoint local; seguir o roadmap sem desativar o Goal.

O Goal permanece ativo. Não aprovar gates até que seus critérios completos em `PROJECT_SPEC.md` tenham evidências reproduzíveis.
