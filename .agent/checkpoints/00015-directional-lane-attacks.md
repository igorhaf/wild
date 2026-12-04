# Checkpoint 0015 — golpes direcionais por pista

- Espaço usa golpe neutro; manter W/↑ durante o comando mira a pista superior; S/↓ mira a pista inferior. Alt também aceita a mesma direção para o golpe pesado.
- A hitbox de cada orientação é independente da textura e fica separada verticalmente. A pose e o arco visual acompanham a direção.
- `arena_smoke` comprova acerto acima, erro de golpe neutro contra alvo na pista inferior e acerto do golpe para baixo. `make test` passou. Duas capturas OpenGL 1280×720 (up/down) foram inspecionadas.
- A implementação continua limitada a dois personagens na arena e a valores provisórios. Controles remapeáveis, gamepad, combos, contra-ataques e arenas coletivas seguem pendentes.
