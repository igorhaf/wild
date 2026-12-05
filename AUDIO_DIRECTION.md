# Direção de áudio

Identidade sonora original, expressiva e legível: motivos musicais por bioma/arena, vocalizações animais não verbais, impactos não gráficos, sinais claros de habilidade e interface, com timbre próprio por elemento. Priorizar mixagem que preserve a leitura competitiva e opções de volume separadas. Não declarar ativos completos antes de sua integração e validação.

## Biblioteca procedural v1

O catálogo contém 16 composições sintetizadas localmente em 15 categorias, 32 cues de UI/combate/resultados/vocalizações e cinco camas ambientais. Geração reproduzível, hashes, duração, formato, picos e bordas passam `tools/validate_audio_catalog.py`. Music, SFX, Ambience e UI têm buses e sliders independentes persistentes. A faixa `music_menu_theme.wav` toca na nova tela inicial; temas trocam por cena; água acompanha a corrida aquática e vento o circuito aéreo. Restam contextos reais de festival/comunidade e biomas cavernoso/pântano, integração das camas restantes e mix final. Verificações runtime automatizadas não substituem audição humana; qualidade perceptiva e emendas imperceptíveis ainda não foram aprovadas.

Os cues sintetizados incluem confirmação/cancelamento, ataque, defesa, esquiva, carga, elemento, fusão, evolução, vitória/derrota e vocalizações não verbais das quatro espécies. O painel usa UI e a arena roteia eventos ao SFX. As cinco camas ambientais passam smoke estrutural; água e vento são selecionados em runtime; chuva/caverna/festival ainda aguardam contextos próprios. Mix e emendas ainda precisam de avaliação auditiva.

Cada um dos 12 elementos possui cue original próprio selecionado no impacto da habilidade especial; validador confere cobertura e amostras distintas. Smoke automatizado comprova roteamento, mas não substitui revisão auditiva.

A fusão de classes e a fusão elemental têm eventos sonoros separados, selecionados na arena e cobertos pelo smoke focal. Permanecem sem revisão auditiva subjetiva.

Contra-ataque temporizado e esquiva vertical superior/inferior agora possuem cues próprios; o dash lateral mantém seu sinal característico. Os caminhos são cobertos pelo smoke focal e ainda aguardam revisão auditiva.
