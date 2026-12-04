# Checkpoint 0007 — amostra de exploração Mosslight Grove

- Data: 2026-12-03.
- Nova cena 2D usa tiles determinísticos a partir de coordenadas e seed, desenhados para a área visível ao redor da criatura.
- WASD/setas movem; a câmera acompanha o jogador; Q compartilha a seleção com a arena via `GameState`; Enter abre portal próximo e T inicia arena rápida/retorna ao bosque.
- Um texugo errante percorre a área por IA simples de direção e velocidade.
- `scene_flow_smoke` executa a troca arena → bosque → portal → arena e confirma que a criatura escolhida permanece selecionada.
- Evidência renderizada e inspecionada: `.agent/evidence/exploration-mosslight-1280x720.png`.
- Testes: `make test` passou `arena_smoke`, `exploration_smoke`, `scene_flow_smoke`, validadores de arte/conteúdo e import Godot.
- Não é o mundo aberto completo. Faltam chunks/streaming, persistência ambiental, biomas, colisões, coleta, missões, economia, descobertas e transições contínuas.
