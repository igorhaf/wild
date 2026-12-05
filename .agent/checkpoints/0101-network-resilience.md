# Checkpoint 0101 — resiliência cooperativa de loopback

- Task: `network.reconnect_and_fault_harness_v1`.
- Resultado: agenda de jitter/input omitido reproduzível; desconexão aborta autoritativamente; token de uso único permite recuperar o mesmo resultado terminal enquanto a sala vive; sequência duplicada e token consumido são rejeitados; sala nova volta a iniciar.
- Evidência: `.agent/evidence/network-reconnect-fault-harness-v1.md`.
- Verificações PASS: ensaio focal repetido 10×, `go test ./...`, `go test -race ./...`, dois clientes Godot no smoke de lobby, smoke de protocolo e importação Godot. Servidores Linux/Windows amd64 reconstruídos; Windows somente cross-compiled.
- Hash do snapshot comum no tick 6: `7fd1a834afb203a74ca32e1445aa00017d4ca291017f93d7755cb9c697b97463`.
- Limites: recuperação somente do resultado terminal, sem retomar partida ativa; atraso de WebSocket não simula perda IP; sem segurança remota ou aprovação de GATE-07. A suíte completa `make test` deve ser repetida após estas alterações.
- Validação posterior: `make test` integral passou após a unidade 0102, cobrindo o estado combinado dos servidores e clientes de rede.
- Próxima unidade: `network.authenticated_session_and_rate_limits_v1`, ainda loopback-only.
