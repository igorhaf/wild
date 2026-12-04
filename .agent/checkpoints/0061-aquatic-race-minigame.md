# Checkpoint 0061 — Corrida Aquática

- Corrida casual 2D com rival animal, três faixas de profundidade, curso diário determinístico, pérolas, oxigênio, correntes, algas, sprint, impulso, vitória/derrota, recorde, replay e recompensa idempotente.
- River Otter tem especialização aquática mensurável; outras espécies mantêm parâmetros-base. Entrada U no bosque e retorno Escape.
- Cenário submarino composto localmente; sinais originais de largada e pérola gerados deterministicamente e reproduzidos no OpenGL.
- Importação, smoke focal, fluxo dos cinco jogos, captura repetida/inspecionada e validadores passaram. Evidência `.agent/evidence/aquatic-race-minigame-v1.md`.
- GATE-14 permanece parcial em 5/12; sete minigames restantes, acessibilidade/balanceamento e aceitação global ainda pendem.
- Benchmark `make benchmark-combat-100k` segue retomável em sessão ativa; não editar entradas hashadas nem versionar o manifesto mutável.
