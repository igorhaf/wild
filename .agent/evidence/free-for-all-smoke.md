# Evidência — todos-contra-todos com oito participantes

Data: 2026-12-04  
Escopo: subunidade `arena.free_for_all_eight`, parte de `arena.multifighter_modes`.

## Implementação

- O botão `MODE` agora percorre 1v1, 2v2, 3v3, 4v4 e FFA, retornando a 1v1.
- FFA cria oito combatentes com identificadores individuais; cada um é adversário dos outros sete. Os seis bots usam os quatro sprites atuais, que se repetem.
- Alvos de bots e golpes do jogador consultam os combatentes inimigos ativos. Habilidade especial e efeitos elementais/classe também atingem o alvo selecionado.
- HP, estados e identidades de equipe/participante entram no estado determinístico. HUD mostra a vida do jogador, total de rivais e quantidade restante; um anel ciano identifica o jogador.
- A luta termina quando sobra no máximo um participante. Reiniciar ou trocar de modo limpa bots/estados anteriores.

## Verificação reproduzível

`make test` passou com Godot 4.6.1.

- `team_arena_smoke`: FFA com oito participantes e sete adversários, alvo individual, especial contra bot, eliminação continua a partida e último sobrevivente vence; botão retorna à 1v1.
- `combat_determinism_smoke`: dois replays FFA iguais de 90 ticks, com hash por tick e hash final iguais sob agenda de render 144 Hz simulada.
- Todos os outros smokes, importação e validadores de ativos/conteúdo passaram na suíte.
- Logs: `.agent/logs/team-arena-smoke.log`, `.agent/logs/combat-determinism-smoke.log`.

## Inspeção visual

- Captura OpenGL 1280×720: `arena-free-for-all-1280x720.png`.
- SHA-256: `7ffccfe02df30535eb42ce0b6129c44072a542d46f7a0726197e68cd929fc5e8`.
- Revisei oito animais na arena, leitura de `MODE FFA`, `RIVALS · 7 / 7`, vida agregada e anel do jogador.

## Limites

FFA usa as quatro criaturas atuais com sprites repetidos nos bots; não há seleção/configuração de elenco por participante. Espectador após eliminação, pontuação por KO, regras de empate, oito jogadores humanos, sala local com controles separados e rede permanecem pendentes. Os modos sobrevivência, chefes, treinamento, torneio, cooperação, competitivo/casual/livre, bots substituíveis e outros requisitos de `PROJECT_SPEC.md` não foram implementados. Nenhum gate foi aprovado.
