# Checkpoint 0014 — golpe pesado e guarda direcional

- Espaço aciona ataque básico; Alt aciona ataque pesado com windup/recovery maiores, maior alcance e dano ×1,7.
- Ctrl mantém guarda, reduz movimento e corta 75% do dano recebido quando o rival está à frente; golpes pelas costas mantêm dano integral. A pose e o indicador verde comunicam a guarda.
- Smoke test cobre compromisso/timing do golpe pesado e os dois lados da guarda. `make test` passou. Capturas OpenGL de heavy-impact e guard revisadas em 1280×720.
- Valores ainda são provisórios; não há recurso/stamina de bloqueio nem contra-ataque. A unidade `arena.vertical_slice` segue em progresso.
