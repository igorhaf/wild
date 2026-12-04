# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`.
2. Verificar `git status` e preservar alterações existentes, em especial o arquivo vazio `goal` preexistente.
3. Rodar `make test` antes de continuar.
4. Subunidade concluída mais recente: `arena.local_team_sizes` — seleção local de 1v1 a 4v4, HP dimensionado, troca/reset e smokes para todos os tamanhos. Evidência `.agent/evidence/local-team-sizes.md`; última suíte `make test` passou.
5. Continuar `arena.multifighter_modes`: próximo modo é todos-contra-todos para até oito participantes, removendo a suposição de apenas duas equipes no direcionamento, vitória e HUD. Ainda faltam ondas, chefes, treinamento, torneios, cooperação, filtros competitivo/casual/livre, combate IA-only, composição mista, vagas com bots e multiplayer. Depois seguir as fases restantes do Goal.
6. Atualizar testes, capturas, estado, evidências e checkpoint local; seguir o roadmap sem desativar o Goal.

O Goal permanece ativo. Não aprovar gates até que seus critérios completos em `PROJECT_SPEC.md` tenham evidências reproduzíveis.
