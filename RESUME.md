# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`.
2. Verificar `git status` e preservar alterações existentes, em especial o arquivo vazio `goal` preexistente.
3. Rodar `make test` antes de continuar.
4. Unidade concluída mais recente: `arena.combo_chains_hitstun` — cadeias de três hits com redução de dano, hitstun e HUD; `make test` e capturas OpenGL revisadas.
5. Continuar `arena.vertical_slice`: implementar `arena.fixed_timestep_simulation`: núcleo em tick fixo de 60 Hz, snapshots de entrada, separação simulação/renderização e testes de determinismo/replay; depois gamepad/remapeamento, corrida/salto, contra-ataques e os demais gates. Depois avançar evolução ramificada e maestria, mundo procedural e demais sistemas especificados.
6. Atualizar testes, capturas, estado, evidências e checkpoint local; seguir o roadmap sem desativar o Goal.

O Goal permanece ativo. Não aprovar gates até que seus critérios completos em `PROJECT_SPEC.md` tenham evidências reproduzíveis.
