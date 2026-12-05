# Evidência — paleta de cues elementais v1

- Data: 2026-12-04. Unidade `audio.elemental_cue_palette_v1`; GATE-15 continua `IN_PROGRESS`.
- Doze cues originais e distintos, um por elemento em `content/elements.json` (fogo, água, terra, vento, gelo, eletricidade, luz, sombra, natureza, metal, espírito e gravidade). Cada WAV tem síntese, frequência/intervalo, duração e timbre próprios; manifesto inclui evento `element`, variante, proveniência e SHA-256.
- O impacto da habilidade especial agora seleciona a variante do elemento ativo. Elementos sem WAV específico usam o cue genérico de compatibilidade.

## Verificações reproduzíveis

- `python3 tools/generate_audio.py` executado duas vezes; hash agregado de todos os assets em `manifest.json` idêntico: `204ed153fe347cfa8075e9a8905e1c5801b379fe2499b133360ceb969dbc1a53`.
- `python3 tools/validate_audio_catalog.py`: PASS (16 faixas/15 categorias, 27 SFX, 5 camas ambientais); confirma presença das 12 variantes elementais e hashes distintos.
- `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/audio-effects-smoke.log --headless --path . --script res://tests/audio_effects_smoke.gd`: PASS; percorre e roteia cada cue elemental no bus SFX e confirma impacto de fogo em runtime.
- `make test`: exit 0; smokes da arena, simulação determinística, controles, áudio, inventário, exploração e os 12 minigames; validadores de assets, áudio, conteúdo e unit tests passaram.
- `git diff --check`: PASS.
- SHA-256: `tools/generate_audio.py` `85bb55ea158d8e8d2afa6e8f81c0556b9cefe01081c59ef12d012c4976902e5a`; `tools/validate_audio_catalog.py` `b371356814285f704565eb6f66874c493c5804e7cd5900a08e3de95d0ed31f63`; `assets/audio/manifest.json` `3a9dd64402217f10ffdc9e9e53d3759117e5274234e3430bda4c9a8533b87abf`.

## Limitações

- O smoke confirma roteamento e ativos carregáveis, mas não compara timbres por audição. Mix, espacialização, transições e emendas continuam sem revisão perceptiva; variações adicionais para fusão/defesa/esquiva e a aceitação do GATE-15 permanecem pendentes.
