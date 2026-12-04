# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`.
2. Verificar `git status` e preservar alterações existentes, em especial o arquivo vazio `goal` preexistente.
3. Rodar `make test` antes de continuar.
4. Subunidade concluída mais recente: `arena.survival_waves` — progressão de ondas, carry-over de HP, escala de inimigos, derrota/revanche e replay determinístico. Evidência `.agent/evidence/survival-waves-smoke.md`; última suíte `make test` passou.
5. Continuar `arena.multifighter_modes`: próximo modo é desafio contra chefe, depois treinamento livre. Permanecem torneios, cooperação, filtros competitivo/casual/livre, combate IA-only, equipes mistas, bots para vagas, multiplayer e remoção dos aliases legados do núcleo. Depois seguir as demais fases do Goal.
6. Atualizar testes, capturas, estado, evidências e checkpoint local; seguir o roadmap sem desativar o Goal.

O Goal permanece ativo. Não aprovar gates até que seus critérios completos em `PROJECT_SPEC.md` tenham evidências reproduzíveis.
