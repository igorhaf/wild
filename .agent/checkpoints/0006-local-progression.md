# Checkpoint 0006 — XP e persistência local

- Data: 2026-12-03.
- `scripts/profile_store.gd` persiste em JSON versionado por criatura: nível, XP atual/acumulado, lutas e vitórias; nível limita em 100.
- Resultado de luta concede 25 XP se o jogador participou; vitória ativa dá bônus de 100. Os valores estão explicitamente marcados como protótipo ainda sem balanceamento.
- Evoluções visuais de Cindercrest e Bramblefort podem ser escolhidas com V a partir do nível 10. O perfil não força a mudança.
- O smoke test usa perfil temporário isolado, verifica o bloqueio em nível baixo, sobe até nível 10, alterna as formas, registra uma vitória ativa, reabre o perfil e confere XP/partidas/vitórias; remove os arquivos de teste.
- O HUD mostra nível, XP para próximo nível e nível de evolução requerido. Capturas foram atualizadas e inspecionadas.
- Pendências: maestria, caminhos evolutivos alternativos, estatísticas/effects funcionais de evolução, recompensas por desempenho/dificuldade/duração, mitigação anti-abuso online, migrações e backup de dados.
- Validação após este checkpoint: `make test` passou.
