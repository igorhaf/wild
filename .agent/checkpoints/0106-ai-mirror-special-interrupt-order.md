# Checkpoint 0106 — impacto simultâneo de especiais AI-only

- Tarefa `arena.ai_mirror_special_interrupt_order_v1` concluída como diagnóstico e correção local da ordem de impacto.
- O trace provou que o tick fixo Blue → Red podia cancelar o especial do segundo lado antes de sua resolução. O estado de um tick não era apenas serialização: a interrupção removia um evento de contato.
- O caminho AI-only agora avança ambos os relógios antes de resolver. Especial cuja fase de impacto cruza no mesmo tick não pode interromper o outro especial igualmente pronto. A execução é estável por ID. O fluxo não-AI continua no caminho anterior.
- `ai_only_smoke` passou com assert bilateral; trace de três pares e matriz de 12 partidas passaram duas vezes, com saída e JSON byte idênticos. Detalhes, hashes e limitações em `.agent/evidence/ai-mirror-special-interrupt-order-v1.md`.
- A matriz permanece 3/6 invariantes e 3/6 Red/Red, 0 unresolved. Isso não aprova balanceamento ou GATE-05. `make test` integral não foi iniciado por processos Godot preexistentes ainda ativos no mesmo workspace.
- Continuidade: retornar a `arena.multifighter_modes`; investigação de equilíbrio AI-only pode prosseguir dentro do Combat Lab sem assumir que esta correção resolve as outras assimetrias.
