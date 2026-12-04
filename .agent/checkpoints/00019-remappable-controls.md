# Checkpoint 0019 — controles remapeáveis

- Commit de implementação: `8b8fdf4` (`feat(input): add remappable keyboard and gamepad controls`).
- `ControlSettings` declara 15 ações com padrões para teclado e gamepad. Direção combina teclas/setas, D-pad e eixo esquerdo; ações cobrem combate, guarda, roster, fusões, evolução, exploração e revanche.
- O painel CONTROLS captura teclas físicas, botões e eixos, rejeita bindings usados por outra ação, preserva bindings do outro tipo de dispositivo, salva em `user://anima_wilds_controls.cfg` e restaura padrões. A simulação pausa enquanto o painel está aberto.
- `control_settings_smoke` verificou defaults, vetor de movimento, rebind separado de teclado/gamepad, arquivo persistido, bloqueio de conflito, captura via UI, pausa e envio do input para a fila de combate.
- `make test` passou integralmente. A captura OpenGL 1280×720 `.agent/evidence/arena-controls-panel-1280x720.png` foi revisada.
- Essa verificação usa eventos sintetizados e não comprova compatibilidade de cada modelo de controle físico. GATE-01/GATE-02 seguem pendentes.
- Próxima unidade: corrida, altura virtual de salto, ataques aéreos e contra-ataques no núcleo de 60 Hz.
