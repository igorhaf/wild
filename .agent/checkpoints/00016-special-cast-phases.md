# Checkpoint 0016 — conjuração de habilidade especial

- E agora inicia um cast de 0,76 s: 0,24 s de canalização, quadro ativo de 0,09 s e recuperação. Dano, estados elementais e mecânicas de classe só resolvem no quadro ativo.
- Movimento e mudanças de elenco/fusão/evolução ficam bloqueados durante a conjuração. Dano recebido cancela um cast que ainda não chegou ao impacto; a recarga permanece como custo da tentativa.
- `arena_smoke` verifica ausência de dano cedo, resolução no impacto, estado visual, efeitos Magma/Água+Vento no impacto e interrupção. `make test` passou após corrigir o fixture para limpar status entre cenários.
- Capturas OpenGL 1280×720 da raposa inspecionadas: canalização, impacto e recuperação; hashes no relatório de evidências.
- É um cast comum de protótipo sobre sprites atuais, ainda sem variantes por espécie/classe, energia, ultimate, multiplayer ou autoridade de servidor. A fatia vertical segue em progresso.
