# Checkpoint — guia de hospedagem comunitária

**Unidade:** `network.community_hosting_guide_v1`  
**Data:** 2026-12-05  
**Estado:** documentação operacional concluída; hosting remoto não implantado nem aprovado em GATE-09.

## Critérios

- Explicar execução do binário empacotado sem toolchain no cliente/jogador.
- Descrever acesso remoto pelo endpoint WSS e terminação TLS reversa sem abrir o lobby HTTP em interfaces públicas.
- Documentar entrada do jogador no servidor, health check, ciclo de vida e limites existentes.
- Separar passos verificados localmente de DNS/TLS/proxy/hosting remoto ainda não testados.

## Resultado

`NETWORK_HOSTING.md` contém comandos Linux/Windows, exemplo Caddy, health check, endpoint `wss://.../ws`, seleção pelo diretório Community Servers e limitações de salas/replays em memória. O lobby segue loopback-only; nenhuma implantação, DNS, certificado público, firewall ou conexão NAT foi alterada.

## Evidência

- `make GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go GODOT=godot local-lobby-server-smoke` — PASS: import Godot 4.6.1 e ciclo de vida do binário Linux empacotado, health loopback, start/stop.
- Smoke direto da linha de comando documentada com bind explícito loopback num porto livre e `GET /healthz` retornando 200 `ok`; evidência `.agent/logs/community-hosting-cli-smoke.log`. O porto 8787 estava ocupado por um serviço preexistente, portanto o teste usou uma porta livre sem interferir nele.
- Revisão manual dos comandos e da configuração Caddy em `NETWORK_HOSTING.md`.

O executável Windows foi apenas cross-compiled em unidade anterior; sem teste runtime Windows. O guia cumpre apenas a documentação operacional, não disponibilidade externa ou o conjunto completo da seção 36.
