# Evidência — efeitos originais de arena/UI/criaturas v1

- Data: 2026-12-04. Unidade `audio.combat_cues_v1`; GATE-15 continua `IN_PROGRESS`.
- 15 novos WAVs sintetizados localmente, sem gravações externas: `ui_confirm`, `ui_cancel`, `attack_swipe`, `guard_deflect`, `dodge_whoosh`, `power_charge`, `element_cast`, `fusion_sync`, `evolution_call`, `victory_chime`, `defeat_chime` e vocalizações de Ember Fox, Moss Badger, River Otter e Amber Beetle. São sínteses tonais/harmônicas curtas, sem fala; cada asset tem título/evento/tipo de síntese/duração/hash/proveniência no manifesto.
- Roteamento runtime: confirmação/fechamento do mixer → bus UI; transições de ataque/guarda/dash/poder/elemento/fusão/evolução e resultados → bus SFX; vitória/derrota também emitem vocalização associada ao ID da espécie. `combat_benchmark_fast_mode` suprime cues para não adicionar playback ao benchmark.

## Verificações reproduzíveis

- Duas gerações completas de `python3 tools/generate_audio.py`: hash agregado idêntico `f9e64bd6969242b466e498ceaf3098c28203d25414f54e79f120aed05e5491d8`.
- `python3 tools/validate_audio_catalog.py`: PASS, 16 faixas/15 categorias musicais e 15 cues originais; evento obrigatório, hash, duração, PCM16 mono/22,05 kHz e pico <=0,80 verificados.
- `python3 tools/validate_assets.py`: PASS, 57 assets sonoros hashados e com proveniência.
- `tests/audio_effects_smoke.gd`: PASS em UI, ataque, guarda, dash, poder, cast elemental, fusão, evolução desbloqueada, derrota, vitória e vocalização específica; `.agent/logs/audio-effects-smoke.log`.
- `make test`: exit code 0; Godot 4.6.1 import, smokes de arena/progressão/exploração/12 minigames/scene flow, validadores e unidade do benchmark.
- SHA-256 de `tools/generate_audio.py`: `7b4a43e500cf4cf2c8fe3ee56827954bd1f03b97c9c476445fd732074a79c05c`.
- SHA-256 de `tools/validate_audio_catalog.py`: `fdab13935402afe0b21679521e6e14e359dcab1aaab395739e6bcd480c338b73`.
- SHA-256 de `assets/audio/manifest.json`: `c36a1a27fd46897e559de24b967afb19503015a5ecde5ff479bf5315cb8a0543`.

## Lacunas explícitas

- Ambiências contínuas para água, vento, chuva, cavernas e festivais não fazem parte deste pacote.
- Não há ainda variações sonoras para todos os golpes, elementos e fusões individuais, nem revisão humana de timbre/volume em equipamento real.
- Loops longos foram verificados estruturalmente, mas não foram escutados por avaliador humano. Nenhuma alegação de aceitação ampla do GATE-15 é feita.
