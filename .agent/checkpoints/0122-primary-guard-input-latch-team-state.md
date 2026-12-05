# Checkpoint 0122 — latch de entrada de defesa

- Unidade `arena.primary_guard_input_latch_team_state_v1` concluída.
- `guard_input_held` agora é armazenado no registro do primário azul; compatibilidade e fallback pré-equipe preservados. Campo incluído na assinatura determinística e limpo no reset.
- Ordem do tick mantida: latch segue atualizando antes do retorno antecipado por hitstop.
- Cinco smokes PASS em Godot 4.6.1. `arena_smoke` cobre manter defesa durante hitstop sem criar falsa borda, depois soltar e pressionar para abrir contra. Logs e hashes no relatório de evidência.
- `make test` integral não executado por processos Godot preexistentes; GATE-08 aberto.
- Próximo trabalho: retomar `arena.multifighter_modes` e seguir o escopo integral de modos da arena; esta migração de estado não aprova o gate.
