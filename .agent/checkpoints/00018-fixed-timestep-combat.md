# Checkpoint 0018 — simulação de combate em tick fixo

- Commit de implementação: `f484777` (`feat(combat): run arena on deterministic 60hz ticks`).
- Godot está configurado para 60 ticks físicos por segundo; `_physics_process` chama uma única etapa de simulação com `1/60 s`. O ciclo `_process` cuida de animação, partículas, HUD e redesenho.
- Snapshot de movimento/guarda é amostrado por tick. Ações discretas entram numa fila e são consumidas pela simulação. Cada entrada de `command_log` contém tick, entrada, comandos e SHA-256 do estado após o tick.
- `tests/combat_determinism_smoke.gd` executa o mesmo cenário de 90 ticks duas vezes, injeta ataques/esquiva/especial através de eventos de teclado e simula cadências de renderização a 60 e 144 Hz. Os logs por tick e o hash final coincidem.
- `make test` passou: import Godot, arena, determinismo, mecânicas de classe, exploração, fluxo entre cenas, validação de ativos/proveniência e catálogos de conteúdo.
- Cobertura demonstrada é local e para o cenário do teste. Replay persistente, autoridade de servidor, rede e cobertura ampla de casos continuam pendentes; GATE-01 e GATE-02 não foram aprovados.
- Próxima unidade: entrada completa remapeável para teclado/gamepad, integrada ao snapshot de tick.
