# Evidência — camas ambientes originais v1

- Data: 2026-12-04. Unidade `audio.ambience_loops_v1`; GATE-15 continua `IN_PROGRESS`.
- Cinco loops sintetizados localmente, 12 s cada: Reedwater Lapping (água), Skycanopy Wind (vento), Rainroot Canopy (chuva), Stoneburrow Resonance (caverna) e Seedmoon Lantern Air (festival). São WAV mono PCM16/22,05 kHz, camadas sinusoidais determinísticas/eventos periódicos, loops sem material externo e pico limitado a 0,62. Manifesto contém hash, origem, evento, método, título e comprimento do loop.
- Um player persistente independente de Music toca no bus Ambience; troca a camada contextual sem empilhar players e encerra-a ao regressar ao bosque/arena ou iniciar atividades sem camada própria. Corrida aquática escolhe o loop de água; circuito aéreo escolhe o de vento. Os outros três existem e são válidos, mas não são ligados a cenas que ainda não existem.

## Verificações reproduzíveis

- Duas execuções integrais de `python3 tools/generate_audio.py`: hash agregado idêntico `6c06747d79c2cf58daea19773eb05b62ba2710464e3de65c54378da0f27a2116`.
- `python3 tools/validate_audio_catalog.py`: PASS (16 música, 15 categorias, 15 SFX, 5 loops ambientais); formato, hashes, duração, teto de pico e bordas.
- `python3 tools/validate_assets.py`: PASS com 62 assets de áudio e proveniência.
- `make test`: exit 0; `scene_flow_smoke` cobre rotas de água/vento e limpeza ao trocar de cena.
- `make verify-audio-runtime`: PASS em Xvfb; verificou player tocando cada WAV, bus Ambience, loop habilitado, substituição contextual e stop.
- SHA-256 de `tools/generate_audio.py`: `5ec2a1622837cbf5c4c0be754030e90dd1d3fd74955c7c02960857cfd753b6fc`.
- SHA-256 de `tools/validate_audio_catalog.py`: `89cd95140b5f02e2890cc2e0c08451283dce73e1493a71a43690542259d747af`.
- SHA-256 de `assets/audio/manifest.json`: `5af8242792fc9dc33a0098bffa1d5b682e2353e2cc6eda45a2cc7a200ea25650`.

## Limitações

- Chuva, caverna e festival aguardam cenas/contextos próprios; não são atribuídos a lugares incorretos só para aumentar a contagem de integrações.
- RMS baixo nas janelas de borda e teste de playback não comprovam emenda imperceptível no aparelho real. Mix, espacialização e audição humana continuam pendentes; GATE-15 não é aceito.
