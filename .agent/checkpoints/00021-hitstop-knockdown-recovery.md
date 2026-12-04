# Checkpoint 0021 — hitstop, stagger, knockdown e recuperação

- Commit de implementação: `8e47a43` (`feat(combat): add hitstop and knockdown recovery states`).
- `content/combat_tuning.json` define hitstop de 3/5/4/6/2 ticks para golpe leve/pesado/aéreo/especial/contra/defendido. Define stagger threshold 36, decaimento 2/s, knockdown 0,72 s e recovery invulnerability 0,24 s. Validador confere intervalos.
- Durante hitstop, ticks não avançam timers, estados, física, partículas ou animação. Entrada contínua é registrada e comandos discretos permanecem em fila; hashes incluem contagem e timers de impacto.
- Stagger acumulado interrompe ataques e derruba; repetidos hits são ignorados no chão. O jogador pode usar light/jump para encurtar knockdown; fim natural ou ativo dá i-frames temporários visíveis com glint/anel ciano.
- `impact_state_smoke` cobre categories de hitstop, freeze e FIFO de ação, dano/stagger, knockdown, imunidade de chão, saída natural/ativa e expiração de i-frames. `make test` passou integralmente, inclusive replay determinístico e validadores.
- Capturas OpenGL 1280×720 de knockout e recuperação foram revisadas. Não houve aprovação de gate geral; balanceamento, autoridade de servidor e arte/áudio final seguem incompletos.
- Próxima unidade: trocar o duelo hard-coded por coleções e equipes 2v2 locais como fundação para a matriz de modos.
