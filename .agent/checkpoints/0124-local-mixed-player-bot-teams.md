# Checkpoint 0124 — equipes locais mistas P1/P2 + bots

- O fluxo local alterna entre 1v1 humano, 2v2 com P1/P2 como primários e um agente AI de suporte por equipe, e saída para arena padrão.
- Smokes finais PASS: `team_arena_smoke` e `combat_determinism_smoke`; a repetição 2v2 preserva hash por tick e hash final. Captura OpenGL 1280×720 inspecionada.
- Sem recompensa single-player no modo local. Limitações: sem seleção arbitrária de slots humanos/bots, sem validação física de teclado/gamepad e sem arena online. `make test` integral adiado enquanto PID preexistente 273373 está ativo. GATE-08 permanece aberto.
- Evidência: `.agent/evidence/local-mixed-player-bot-teams-v1.md` e arquivos relacionados.
- Próxima ação: continuar a matriz da seção 14 de `PROJECT_SPEC.md`; avaliar e implementar a próxima modalidade incompleta, sem promover subunidades a aprovação integral do gate.
