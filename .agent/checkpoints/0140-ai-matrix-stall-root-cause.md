# Checkpoint 0140 — causa do lote AI 2056

- O runner oficial preservou 12.960 partidas resolvidas de 30 lotes. Seed 2056 tem 431 resolvidas e uma luta que não termina em 7.200 ticks; uma cópia diagnóstica com limite 14.400 continua no mesmo estado, sem dano adicional.
- Match reproduzido: orientação inversa do par Ember Fox/Amber Beetle, estilo adaptive vs defensive, Assassin/Illusionist, Light/Fire, Gale Thread, nível 11. O lado azul adaptive causou três hits (49 de dano); o lado vermelho defensive iniciou 264 ataques sem hits. HP terminal parcial: 99.349/51.744.
- A falha de cobertura do agregador é consequência do timeout: Assassin/Illusionist caem para 23 bouts resolvidos, pares assassin|light e illusionist|fire para 5. A asserção não encerra o SceneTree, por isso o runner aparenta stall e termina apenas no guarda de processo.
- Aumentar o limite não corrige a causa; 14.400 foi apenas experimento diagnóstico. Não relaxar os critérios nem incluir o seed incompleto como batch.
- Próxima ação: construir um teste focado para esse confronto, instrumentar a primeira divergência/erro de alcance e corrigir a causa no gameplay somente após reproduzi-la. Se uma fonte hashada mudar, criar um manifesto novo; não misturar este diagnóstico às 12.960 métricas v2. GATE-07 permanece aberto.
