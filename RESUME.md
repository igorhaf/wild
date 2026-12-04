# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`.
2. Verificar `git status` e preservar alterações existentes, em especial o arquivo vazio `goal` preexistente.
3. Rodar `make test` antes de continuar.
4. Unidade concluída mais recente: `arena.special_cast_phases` — Element Burst temporizado e interrompível, com três fases; `make test` e capturas OpenGL revisadas.
5. Continuar `arena.vertical_slice`: implementar combos limitados com hitstun/interrupção e dados explícitos de golpe; depois corrida/salto/gamepad, som/feedback, variação de IA e revisão da fatia antes dos gates seguintes. Depois avançar evolução ramificada e maestria, mundo procedural e demais sistemas especificados.
6. Atualizar testes, capturas, estado, evidências e checkpoint local; seguir o roadmap sem desativar o Goal.

O Goal permanece ativo. Não aprovar gates até que seus critérios completos em `PROJECT_SPEC.md` tenham evidências reproduzíveis.
