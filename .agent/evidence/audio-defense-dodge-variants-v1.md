# Evidência — variações de defesa e esquiva v1

- Data: 2026-12-04. Unidade `audio.defense_dodge_variants_v1`; GATE-15 continua `IN_PROGRESS`.
- Adicionado `counter_bloom.wav` para contra-ataque após defesa temporizada e cues verticais `dodge_up.wav`/`dodge_down.wav`; deslocamento horizontal mantém `dodge_whoosh.wav`. A arena seleciona os cues de acordo com o evento e direção do movimento.

## Verificações reproduzíveis

- Duas execuções de `python3 tools/generate_audio.py`: hash agregado idêntico `6eb070958a8a72b76afd92a0386bb472c30dc5daa7d6081958fd16d219d1045f`.
- `python3 tools/validate_audio_catalog.py`: PASS (16 faixas/15 categorias, 32 cues SFX e 5 ambientes); exige contra-ataque e ambas as direções de esquiva.
- `audio_effects_smoke`: PASS; verifica esquiva lateral, superior, inferior e contra-ataque pelo bus SFX.
- `make test`: exit 0 após integração; smokes de combate, áudio, progressão, exploração, 12 minigames e validadores de assets/áudio/conteúdo passaram.
- `git diff --check`: PASS.
- SHA-256: `tools/generate_audio.py` `2d97ed105317b99f990eea303feb8fb1047abc8dc6f52702dcbe5190adbd2111`; `tools/validate_audio_catalog.py` `2e955a569743a889c90317e37b82e4dfa4aad4bd39c12531911447c19827ba92`; `assets/audio/manifest.json` `34a83b7d59ef72c8f68bfcd01b18cd841b61be2405977d4514b66895279c985d`.

## Limitações

- A seleção automatizada e a validade estrutural não comprovam qualidade perceptiva. Mix, espacialização e emendas ainda não foram avaliadas por audição. GATE-15 também depende da cobertura contextual restante e de auditoria formal.
