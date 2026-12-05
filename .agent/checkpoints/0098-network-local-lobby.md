# Checkpoint 0098 — lobby WebSocket local

- Critério: implementar schemas e endpoint de sala em Go, cliente binário Godot, somente loopback, controles de recursos e smoke de duas pontas.
- Resultado: Hello/HelloAck, CreateRoom/JoinRoom, RoomReady/Error e Ping/Pong sobre AW v1; duas conexões Godot reais criam/entram em `room-000001`.
- Segurança local: `Listen` rejeita bind wildcard; 32 conexões, 64 salas, 8 sessões/sala, leituras/escritas limitadas; frames >1034 bytes bloqueados pelo parser/ReadLimit; IDs de sessão aleatórios; desconexão remove membros.
- Verificação: testes Go e race, `make network-lobby-smoke`, suite integral `make test` passaram.
- Limites: sem gameplay em rede, TLS/auth/rate-limit, descoberta, convite remoto, matchmaking, reconexão ou persistência. Não publicar nem aprovar GATE-07.
- Evidência: `.agent/evidence/network-local-lobby-v1.md`.
- Próxima unidade: `network.authoritative_coop_contract_v1` — contrato de comandos/snapshots/resultados autoritativos de coop, tick fixo, replay e validação compartilhada.
