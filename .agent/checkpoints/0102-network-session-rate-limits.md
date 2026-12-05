# Checkpoint 0102 — rate limit local por sessão

- Task: `network.session_rate_limits_v1`.
- Resultado: token bucket isolado com burst 180 e reposição de 120/s; erro `rate_limited` e encerramento acima da cota; idle read timeout continua 30 s.
- Verificações PASS: testes de burst/refill/isolamento/erro/close repetidos 10×; `go test ./...`; `go test -race ./...`; dois clientes Godot completaram a partida co-op; servidores Linux/Windows amd64 reconstruídos; `make test` integral passou.
- Evidência: `.agent/evidence/network-session-rate-limits-v1.md`.
- Limites: loopback-only, sem auth de conta/TLS/quota global por IP ou host público; Windows somente cross-build; GATE-07 parcial.
- Próxima unidade: continuar a matriz de modos da arena local (`arena.multifighter_modes`) sem reduzir a aceitação canônica.
