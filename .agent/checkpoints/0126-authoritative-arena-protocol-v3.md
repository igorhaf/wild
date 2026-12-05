# Checkpoint 0126 — protocolo AW v3 para arena

- Go e GDScript aceitam kinds v3 13..16 com vetor de framing compartilhado; v1/v2 permanecem compatíveis.
- Go valida payloads inbound de start/input; Godot aplica schema estrito a mensagens de arena e expõe métodos de envio no NetworkClient.
- PASS: suíte Go completa, `go vet`, smoke de protocolo Godot e smoke de lobby v2 com dois clientes. Evidência `.agent/evidence/network-authoritative-arena-protocol-v3-v1.md`.
- Limites: o lobby ainda não processa v3; não existe arena online jogável, cliente visual ou reconexão. GATE-09 aberto.
- Próxima ação: conectar start/input/snapshot/result ao servidor de sala usando a simulação autoritativa e testar os dois clientes ponta a ponta.
