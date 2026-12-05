# Direção de áudio

Identidade sonora original, expressiva e legível: motivos musicais por bioma/arena, vocalizações animais não verbais, impactos não gráficos, sinais claros de habilidade e interface. Priorizar mixagem que preserve a leitura competitiva e opções de volume separadas. Não declarar ativos completos antes de sua integração e validação.

## Biblioteca procedural v1

O catálogo contém 16 composições sintetizadas localmente, organizadas em 15 contextos. As 15 faixas novas usam arranjos de oito compassos com harmonia, baixo, melodia sincopada, percussão e timbres sintetizados diferenciados. A geração reproduzível, hashes, duração e bordas de loop passam `tools/validate_audio_catalog.py`. Music, SFX, Ambience e UI têm buses independentes, sliders persistentes e entrada `SOUND F2` no bosque e arena; o tema Verdant Ring e a cama ambiente de arena são roteados separadamente. Ainda falta integrar os demais temas aos estados/cenas e completar efeitos de interface, combate, elementos/fusões/evolução, vocalizações e ambientes. As verificações são estruturais/runtime; audição humana, qualidade perceptiva e emendas imperceptíveis não estão aprovadas.
