# Evidência — catálogo musical original v1

- Data: 2026-12-04.
- Escopo: produzir a biblioteca de faixas estruturadas exigida pela seção 42, sem declarar GATE-15 completo.
- 15 novas composições sintetizadas em `tools/generate_audio.py`, somadas ao tema original Mosslight: 16 WAVs de música em 15 categorias (`exploration`, `menu`, cinco biomas, arena, boss/fase, evento, minigame, comunidade, expedição cooperativa e torneio).
- As faixas novas têm oito compassos a 78–118 BPM, raízes/modos registrados, progressão harmônica, baixo, motivo sincopado, percussão sintetizada e vozes diferenciadas (glass, reed, wood, low, plucked). Nenhum sample externo é usado. Os WAVs são mono PCM 16-bit a 22.050 Hz, com picos limitados a 0,80 e envelope silencioso de 12 ms nas extremidades.
- O manifesto registra SHA-256 de cada arquivo, origem, tamanho, categoria, título, BPM, raiz MIDI, modo, forma, instrumentação, compassos e duração do loop.

## Verificações reproduzíveis

- Duas gerações completas consecutivas de `python3 tools/generate_audio.py`: hash agregado dos manifests/faixas em ambas `44ad583d7bda75cc13901081c7976e4cd51a53262d75b3202e538ba250146323` (iguais).
- `python3 tools/validate_audio_catalog.py`: `PASS (16 music tracks, 15 categories)`.
- `python3 tools/validate_assets.py`: `PASS` (todos os hashes/proveniência dos assets e conteúdo anterior).
- `make test`: exit code 0. Inclui Godot 4.6.1 import, smokes da arena/progressão/exploração, 12 minigames, fluxo de cenas, `validate_assets.py`, este catálogo, `validate_content.py` e teste unitário do laboratório AI.
- SHA-256 do gerador `tools/generate_audio.py`: `3c61a42715da6c2915a25dab49925b3191855dc954deabf926240bf59406a16c`.
- SHA-256 do validador `tools/validate_audio_catalog.py`: `c68d3d1b16bbaeb0e93eaee1baaf391691c04051b937dca84ed92b74ba6d2236`.
- SHA-256 do manifesto final: `eb71cb036b7a13778d7c75f3eec73b685b62c719d0126dfc82081a6903f0bcb8`.

## Limitações e próximo trabalho

- O smoke comprova metadados, duração, normalização estrutural e bordas silenciosas; não prova loop imperceptível por audição nem qualidade de mix/timbre.
- Seleção contextual atual foi adicionada em seguida e está evidenciada em `.agent/evidence/audio-context-music-v1.md`; ainda faltam cenas próprias de menu/festival/comunidade e biomas cavernoso/pântano.
- Controles persistentes independentes foram adicionados em seguida e estão evidenciados em `.agent/evidence/audio-mixer-controls-v1.md`.
- Continuam faltando parte dos efeitos de defesa/esquiva, elementos/fusões/evolução, vocalizações e ambientes de água/vento/chuva/caverna/festival, além da integração específica de boss/UI.
- Portanto GATE-15 permanece `IN_PROGRESS`.
