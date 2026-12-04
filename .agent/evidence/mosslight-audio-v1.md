# Trilha do Bosque Mosslight v1

Data: 2026-12-04. Unidade local concluída; nenhum gate global aprovado.

## Entrega

- `tools/generate_audio.py` sintetiza uma trilha original mono PCM de 22.050 Hz, com 16 segundos e sem amostras externas. O manifesto declara duração, papel e hash; a validação compara duração, canais e taxa de amostragem.
- `scripts/exploration.gd` reproduz o WAV em loop no runtime com janela, a -17 dB. O backend `headless` não cria nem carrega o player/stream, evitando playback órfão em verificações automatizadas.
- Diagnóstico reproduzível: antes da guarda pelo nome do DisplayServer, `exploration_smoke` passava mas o processo encerrava com `AudioStreamPlaybackWAV` vazado e exit code 1. Após a correção, o wrapper de checagem encerra sem warnings.

## Evidências

- `bash tools/run-godot-check.sh /tmp/wild-exploration-smoke.log --headless --path . --script res://tests/exploration_smoke.gd` — PASS, exit 0, sem warnings.
- `xvfb-run -a bash tools/run-godot-check.sh /tmp/wild-exploration-audio-runtime.log --path . --script res://tests/exploration_audio_runtime_smoke.gd` — PASS; runtime confirmou `AudioStreamPlayer`, WAV em loop e `playing=true`, encerrou sem vazamento de áudio. O Xvfb emitiu dois avisos de driver X11/V-Sync, sem erro de recurso ou falha no teste.
- `bash tools/run-godot-check.sh /tmp/wild-exploration-shop.log --headless --path . --script res://tests/exploration_shop_smoke.gd` — PASS, exit 0.
- `bash tools/run-godot-check.sh /tmp/wild-scene-flow.log --headless --path . --script res://tests/scene_flow_smoke.gd` — PASS, exit 0.
- `python3 tools/validate_assets.py` — PASS (inclui validação do loop).
- `python3 tools/validate_content.py` — PASS.
- `make regenerate-audio` executado duas vezes; ambas produziram SHA-256 idêntico para `assets/audio/mosslight_theme.wav`: `963319655988ac0a7762273e8ce9e730471991ae0683651ba6901fe2e1122542`.

## Limites

O teste com Xvfb valida que a cena inicia playback no runtime de janela, mas não substitui revisão auditiva subjetiva. A captura visual preexistente do bosque foi preservada sem alterações. Outros biomas, mistura de trilha e controles de volume ainda não estão implementados. Licenciamento global de redistribuição segue pendente.
