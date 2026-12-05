# Checkpoint 0084 — estados e sinergias do RPG

- Goal único ativo; GATE-10 permanece em progresso.
- `rpg.status_synergy_v1` completa: catálogo declarativo com três receitas elementais/de classe; energia/cargas; burn por ativações, dampened por golpes e guardião+místico para suporte. Estado/histórico determinísticos; receitas disponíveis filtram parceiros vivos, alcance e recursos.
- Smokes de efeitos, custo, guardas, equipe, validade de alvo e replay passaram. `make test` integral final saiu com código 0 e validadores passaram; um aviso não fatal de ObjectDB permanece no fim do smoke de áudio.
- Evidência `.agent/evidence/rpg-status-synergy-v1.md`.
- Próxima tarefa: `rpg.environment_joint_actions_v1` para ambiente e ações conjuntas. UI, IA, persistência e aceitação completa do GATE-10 seguem pendentes.
