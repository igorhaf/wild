# Checkpoint 0097 — contrato binário de rede

- Critério: framing versionado comum em GDScript e Go, payload limitado, rejeição de entrada malformada, vetor cruzado e ADR conforme `PROJECT_SPEC.md`.
- Resultado: implementado em `scripts/network_protocol.gd` e `server/internal/protocol/`; vetor `41570102000000010003616263` coincide em ambas as implementações.
- Evidência: `.agent/evidence/network-protocol-contract-v1.md`; `make network-protocol-smoke` e `make test` passaram.
- Dependência local reproduzível: Go 1.27.4 Linux x86-64, SHA-256 oficial `7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840`.
- Risco/limite: não existe transporte ou serviço online; sem TLS/auth/sessão/schema de payload. Não habilitar clientes remotos. GATE-07 não está aprovado.
- Próxima unidade: `network.local_lobby_server_v1`, handshake local de sala e schemas tipados, seguido de endurecimento antes de uso externo.
