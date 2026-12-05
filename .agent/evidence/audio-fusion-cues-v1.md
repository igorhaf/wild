# Evidência — cues de fusão separados v1

- Data: 2026-12-04. Unidade `audio.fusion_cues_v1`; GATE-15 continua `IN_PROGRESS`.
- Síntese de dois cues originais: `fusion_class.wav` para fusão de classes e `fusion_element.wav` para fusão de elementos. Ao alternar cada sistema na arena, o evento toca o cue correspondente no bus SFX; ambos têm timbres e arranjos diferentes, com variante e hash no manifesto.

## Verificações reproduzíveis

- Duas execuções integrais de `python3 tools/generate_audio.py` produziram o mesmo hash agregado: `5f791c884a41bcae5ba3bf8c7ff0327f618ac2a2050d7b7b5738dec16054203e`.
- `python3 tools/validate_audio_catalog.py`: PASS (16 faixas/15 categorias, 29 cues SFX e 5 camas ambientais); exige variantes de fusão distintas.
- Smoke focal `audio_effects_smoke`: PASS; aciona fusão de classe e elemental e confirma os caminhos de cue separados.
- `make test`: exit 0; smokes da arena, simulação, áudio, exploração e 12 minigames, mais validadores de assets, áudio, conteúdo e unit test do benchmark.
- `git diff --check`: PASS.
- SHA-256: `tools/generate_audio.py` `c5bea5f19aa556a671fe599e39815c4458f4daee35795f08c9667e5a8dfc9927`; `tools/validate_audio_catalog.py` `9c7e5e40c1d2ffb85176112eb7d7c4239e349af8600db7e7f7d5e3e33e239cdc`; `assets/audio/manifest.json` `4ba1459aab212e7ecc4ec4984a2ad7620bd79e3215a896a2cbc65db0838713c5`.

## Limitações

- Os cues de classe e elemento se distinguem no catálogo e na seleção, mas ainda não passaram por avaliação auditiva. Variações de defesa/esquiva, avaliação de mix/espacialização/emendas e integração de água/vento/chuva/caverna/festival em cenas existentes continuam como trabalho de áudio; GATE-15 não foi aprovado.
