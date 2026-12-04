# Checkpoint 0013 — fases básicas de combate

- Quatro perfis de ataque limitados e validados, com parâmetros próprios de antecipação, impacto, duração e avanço.
- Jogador e rival só aplicam o golpe corpo a corpo na fase ativa. O jogador não se move durante a sequência; interrupções cancelam ataque pendente.
- Dash tem carga antes do burst; avanço e imunidade começam no burst; segue-se recuperação. Hit recua e retorna gradualmente.
- `make test` passou. Seis capturas da raposa foram renderizadas em OpenGL a 1280×720 e inspecionadas; hashes registrados em `.agent/evidence/arena-smoke-test.md`.
- Limite: são transforms procedurais sobre sprites do elenco; especiais e animações desenhadas de ataque/dash seguem pendentes. `arena.vertical_slice` permanece em progresso.
