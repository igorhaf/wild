# Checkpoint 0093 — Continuar e Novo mundo

- Estado: `phase1.continue_new_world_v1` concluída; fase 1 do menu permanece incompleta.
- `WorldSession` persiste schema, geração, seed, área e posição; o bosque usa a seed no gerador espacial.
- Continuar valida e restaura mundo e posição. Novo mundo pede confirmação ao substituir save, incrementa geração, cria seed distinta e mantém perfil de criaturas.
- Smokes de menu/exploração e `make test` passaram; captura 1280×720 revisada.
- Evidência `.agent/evidence/continue-new-world-v1.md`; `.agent/evidence/main-menu-continue-new-world-1280x720.png`.
- Limite: somente Mosslight e posição do jogador persistidos; falta estado completo do mundo aberto descrito em `PROJECT_SPEC.md`.
- Próximo: arena competitiva jogável ou laboratório interativo a partir dos sistemas já existentes; depois multiplayer/servidores comunitários.
