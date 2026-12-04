# Checkpoint 0065 — Sobrevivência por Ondas

- Minigame dedicado 2D no Bosque, baseado no combate real da arena, com tutorial pausado, três dificuldades, dez ondas, vitória/derrota, vida persistente, recorde, replay e prêmio diário idempotente.
- Sons originais locais e captura OpenGL repetível/revisada.
- `make test`, smoke focal, fluxo das nove cenas, validação de assets/conteúdo e smoke de modos de equipe passaram. Evidência `.agent/evidence/survival-waves-minigame-v1.md`.
- GATE-14 parcial, 9/12; faltam Futebol de Criaturas, Arena Knock-out e Expedição Cooperativa Temporizada. Nenhum gate aprovado.
- O benchmark 100k permanece documentado como baseline da versão hashada; esta alteração no arquivo da arena exige nova execução versionada antes do gate de balanceamento.
