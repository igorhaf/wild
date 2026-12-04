# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`.
2. Verificar `git status` e preservar alterações existentes, em especial o arquivo vazio `goal` preexistente.
3. Rodar `make test` antes de continuar.
4. Subunidade concluída mais recente: `arena.free_training` — alvo animal passivo, invulnerabilidade, recuperação após KO, contador de dano/combos e reset por Enter. Evidência `.agent/evidence/free-training-smoke.md`; última suíte `make test` passou.
5. Continuar `arena.multifighter_modes`: torneios e variantes cooperativas/competitivas ainda faltam. A especificação também exige 15 chefes adicionais, chefes de exploração e cooperação. Permanecem filtros casual/livre, combate IA-only, equipes mistas, bots para vagas, multiplayer e remoção dos aliases legados. Depois seguir todas as fases do Goal.
6. Atualizar testes, capturas, estado, evidências e checkpoint local; seguir o roadmap sem desativar o Goal.

O Goal permanece ativo. Não aprovar gates até que seus critérios completos em `PROJECT_SPEC.md` tenham evidências reproduzíveis.
