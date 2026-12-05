# Evidência — recorte cooperativo autoritativo local (unidade 0099)

Data: 2026-12-05. Estado: implementado e verificado localmente; não é aprovação do GATE-07.

## Escopo comprovado

- Envelope `AW` v2 mantém o cabeçalho `AW`, tamanho máximo de payload e sequência; valida kinds por versão e define Start (8), Input (9), Snapshot (10) e Result (11). V1 de lobby continua utilizável.
- Simulação Go `coop-seed-grove-v1`: dois participantes associados às sessões, tabuleiro 8×8, quatro sementes, seed server-generated, PRNG determinístico, tick de 60 Hz, entrada validada e aplicada em ordem de slot 0/1. Vitória requer todas as sementes e contribuição de ambos; 90 s dá timeout; desconexão aborta.
- Hash canônico de snapshot/result e replay de comandos são cobertos por testes Go. Inputs com ação/campo inválido, ID duplicado ou sequência imprópria são rejeitados; mensagens de gameplay vindas de sessão/slot indevido não viram progresso.
- Integração real usa duas instâncias `WebSocketPeer` Godot contra o processo Go em loopback. A suíte completa observou o terminal comum `success`, hash `5aebbd50d4a32aaf589e99a72f0f3789e59f15e119f0f3bb021697f454e8c70f`.
- Cena 2D independente renderiza snapshots/resultados; smoke valida grade, posições, sementes e rótulo terminal.

## Verificação executada

- `make test GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go` — PASS em 2026-12-05. Inclui import Godot, protocolo, Go unitário, integração de dois clientes, cena 2D, demais smokes e validadores de assets/áudio/conteúdo.
- `cd server && /home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go test -race -count=1 ./...` — PASS para lobby, protocolo e simulação cooperativa.
- `git diff --check` — PASS após o registro de evidências.

## Limites mantidos

Sem recompensas/perfil, menu, launcher ou servidor empacotado; sem autenticação/TLS/rate limiting, endereço remoto, matchmaking, reconexão ou persistência online. Ainda não sincroniza arena, RPG ou o catálogo integral de minigames. A cena é ferramenta de desenvolvimento local; não aprova o minijogo cooperativo completo nem GATE-07.
