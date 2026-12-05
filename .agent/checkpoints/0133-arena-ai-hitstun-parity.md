# Checkpoint 0133 — paridade de hitstun no combo AI-only

- Goal único ativo: concluir Anima Wilds 1.0 integralmente conforme `PROJECT_SPEC.md`.
- Tarefa pai `arena.competitive_casual_free_modes` permanece em andamento. Unidade concluída: `arena.ai_mirror_combo_hitstun_parity_v1`.
- Causa isolada: o caminho azul multiplicava hitstun de combo pela escala do golpe; o caminho vermelho não. O segundo golpe do River Otter usava escala 0,72, produzindo 0,1152 s azul contra 0,160 s vermelho. Aplicada mesma escala em `_resolve_rival_melee_impact`; o trace grava a escala para auditar equivalência.
- Verificação: quatro regressivos focados PASS; trace v6 mostra hitstun equivalente e move a primeira diferença para posição no tick 80. Matriz Casual/Free v3: 1.512 completas, 0 timeout, 178,903528 s; vermelho 46,8%, mesmo lado vencedor em 156/756 pares. Isso não aprova equilíbrio humano/global.
- `tools/analyze_arena_pve_balance.py` teve correção direcional de interpretação; análises v1-v3 regeneradas. `git diff --check` PASS; JSON de estado/tarefas/matriz/trace parseia e o SHA da arena coincide com o input v3.
- PID 273373 e outros processos preexistentes preservados; `make test` integral adiado. GATE-08 aberto.
- Próxima ação: continuar aceitação da arena e investigar a primeira divergência de posição no tick 80; prosseguir também tarefas independentes de prioridade alta sem repetir a matriz sem mudança relevante.
