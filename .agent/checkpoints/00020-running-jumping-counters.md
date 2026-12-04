# Checkpoint 0020 — corrida, salto e contra-ataques

- Commit de implementação: `e7878c7` (`feat(combat): add running jumps and timed counters`).
- Corrida e salto têm bindings remapeáveis (Z/trigger esquerdo; C/trigger direito). Cada uma das quatro criaturas usa multiplicador de corrida e par velocity/gravity próprios, validados por limite e altura de pico. Física vertical, aterrissagem e estados visuais avançam em 60 Hz.
- A sombra responde à altura. Golpe leve no ar ajusta sua hitbox para acertar o chão; ataques terrestres inimigos não acertam acima de 36 unidades de altura. Aerial hit aplica multiplicador de dano controlado.
- A borda de pressionar guarda abre janela frontal de 0,14 s. Contra dentro do tempo evita dano, interrompe, causa 13 de dano e 0,32 s de hitstun. Guarda tardia ainda bloqueia parcialmente.
- `arena_smoke` cobre corrida por perfil, arco completo, pouso, states, hit aéreo, evasão vertical, contra e bloqueio tardio. O replay determinístico também contém salto e corrida; duas cadências de render geraram logs/hash idênticos.
- `make test` passou integralmente. `validate_content.py` passou com perfis distintos/bounded. Capturas OpenGL 1280×720 de corrida, salto, queda e counter foram inspecionadas; hashes no relatório de evidências.
- Balanceamento, frames de animação de produção, hitstop e derrubada ainda pendem. Nenhum gate foi aprovado.
