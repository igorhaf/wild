# Checkpoint 0125 — simulação autoritativa de arena

- Pacote Go `server/internal/simulation/arena` implementa combate 1v1 base com inputs autoritativos, roster fechado, fixed tick 60 Hz, hash/snapshot, resultados e replay.
- PASS: `go test ./... -count=1 -v`, `go test -race ./... -count=1`, `go vet ./...`. Evidência em `.agent/evidence/network-authoritative-arena-sim-v1.md`.
- Limite explícito: biblioteca ainda não está conectada ao protocolo, lobby ou cliente. Falta integrar sistemas completos de combate e validar a modalidade online jogável; GATE-08/GATE-09 abertos.
- Próxima ação: especificar e testar envelope AW para start/input/snapshot/result da arena, mantendo coop AW v2 compatível.
