# Checkpoint 0087 — ledger de partidas táticas

- Goal único Anima Wilds 1.0 permanece ativo; unidade `rpg.battle_ledger_v1` concluída.
- O ledger grava registros versionados e validados, IDs estáveis com payload canônico, versões atuais dos catálogos, ambiente/equipes/eventos/resultado/hash final e replay determinístico. O perfil migra de schema 1 para 2 e deduplica XP/W/L por partida e criatura.
- Smoke do ledger, smoke da UI e `make test` passaram com exit code 0. Evidência: `.agent/evidence/rpg-battle-ledger-v1.md`.
- GATE-10 permanece parcial. Falta validar equilíbrio, ampliar conteúdo/IA e cumprir critérios integrais do RPG, inclusive multiplayer e evidências de aceitação.
- Próxima unidade registrada: `rpg.battle_balance_audit_v1`, um benchmark determinístico pareado para mapear resultados por tamanho de equipe, formação, campo, composição e política de IA antes de ajustar parâmetros.
