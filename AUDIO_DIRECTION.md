# Direção de áudio

Identidade sonora original, expressiva e legível: motivos musicais por bioma/arena, vocalizações animais não verbais, impactos não gráficos, sinais claros de habilidade e interface. Priorizar mixagem que preserve a leitura competitiva e opções de volume separadas. Não declarar ativos completos antes de sua integração e validação.

## Biblioteca procedural v1

O catálogo contém 16 composições sintetizadas localmente, organizadas em 15 contextos. As 15 faixas novas usam arranjos de oito compassos com harmonia, baixo, melodia sincopada, percussão e timbres sintetizados diferenciados. Geração reproduzível, hashes, duração e bordas de loop passam `tools/validate_audio_catalog.py`. Music, SFX, Ambience e UI têm buses independentes, sliders persistentes e entrada `SOUND F2` no bosque e arena. Um player global troca música conforme bosque, arena, torneio, chefe/fase e minigames, evitando players de música sobrepostos entre cenas. Ainda faltam contextos reais de menu/festival/comunidade e biomas cavernoso/pântano no jogo, além de completar efeitos de interface, combate, elementos/fusões/evolução, vocalizações e ambientes. Verificações são estruturais/runtime; audição humana, qualidade perceptiva e emendas imperceptíveis não estão aprovadas.

O pacote de efeitos v1 agora inclui cues sintetizados de confirmação/cancelamento, ataque, defesa, esquiva, carga, elemento, fusão, evolução, vitória/derrota e quatro chamadas animais não verbais. O painel já usa o bus UI; eventos correspondentes da arena estão roteados ao bus SFX. Continuam faltando camas de água/vento/chuva/caverna/festival, cobertura de áudio ampla por habilidade/espécie e avaliação auditiva objetiva do mix e das emendas.
