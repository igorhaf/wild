# Evidência — Padrão Elemental v1

- Data: 2026-12-04.
- Unidade: quarto minigame implementado do catálogo obrigatório de 12; progresso parcial, não aprovação do GATE-14.
- Engine: Godot 4.6.1 stable, execução 2D.
- Entrada: `L` no bosque Mosslight; `Escape` retorna. A criatura selecionada pelo jogador é exibida e usa seu sprite animal.
- Regras: escolha uma das dificuldades Broto, Bosque ou Ancião; memorize sequências determinísticas diárias de Fogo, Água, Terra e Vento e repita-as por teclado 1–4 ou pelos botões. Sequências não têm triplas consecutivas do mesmo elemento. Tamanho de sequência, relógio e número de rodadas variam com a dificuldade.
- Tutorial: instruções pré-jogo identificam controles, dificuldades, início e retorno. HUD durante a partida mostra fase, sequência, relógio, pontos e falhas.
- Vitória: completar todas as rodadas antes do limite total e dos limites de resposta. Erro ou expiração resulta em derrota. Cada resposta correta, rodada e tempo restante influenciam os pontos; recordes são guardados por criatura/dificuldade.
- Progressão: claims diários idempotentes dão XP e Grove Tokens por participação e bônus de vitória; replay reinicia estado. Não há bot: é um puzzle de memória individual, sem adversário ou controle competitivo.
- Audiovisual: fundo artístico Mosslight, sprite da criatura, quatro cores elementais e sinal WAV de acerto já validado no catálogo; captura gráfica confirma reprodução do chime.

## Verificações executadas

1. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/elemental-memory-smoke.log --headless --path . --script res://tests/elemental_memory_smoke.gd` — PASS. Verifica criatura, quatro elementos, geração determinística, parâmetros de dificuldade, fase de entrada, sequência correta completa, pontuação, recorde, recompensa idempotente, erro/derrota e replay.
2. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/scene-flow-smoke.log --headless --path . --script res://tests/scene_flow_smoke.gd` — PASS. Arena → bosque → corrida → caça → precisão → puzzle elemental → bosque → portal da arena; preserva a seleção.
3. `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/elemental-memory-capture.log xvfb-run -a godot --path . --resolution 1280x720 --script res://tools/capture_elemental_memory.gd` — PASS em runtime OpenGL/Xvfb. O script confirma chime ativo e grava `elemental-memory-1280x720.png`.
4. A captura PNG foi inspecionada visualmente. Os avisos X11/V-Sync do driver não interromperam a captura.

Artefatos: `.agent/evidence/elemental-memory-1280x720.png`; logs acima. Validadores de conteúdo e assets e importação do editor serão registrados após esta unidade.

## Limitações e estado

- Esta é uma implementação v1 de uma modalidade. Equilíbrio de recompensas/dificuldade e acessibilidade ampliada (remapeamento, alto contraste, padrões não dependentes apenas da cor e opções de tempo) seguem pendentes.
- Não foram alterados os critérios canônicos nem os requisitos genéricos dos minigames.
- GATE-14 permanece `IN_PROGRESS`, com 4/12 modalidades; oito modalidades e pacote de aceitação integral continuam pendentes. Nenhum gate foi aprovado.
