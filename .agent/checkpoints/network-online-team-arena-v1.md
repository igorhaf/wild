# Checkpoint — arena online 2v2 AW v4

- Data: 2026-12-05
- Tarefa: `network.online_team_arena_v1`
- Escopo: fechar integração local ponta a ponta da primeira arena de equipe mantendo AW v1/v2/v3.

## Critérios e resultado

- Quatro clientes conectam e recebem exatamente um slot estável (0–1/equipe 0; 2–3/equipe 1): PASS.
- Apenas o dono de cada slot controla seu lutador; servidor valida sequência, avança tick fixo e decide KO/timeout/resultado: PASS.
- AW v4 possui framing e payloads estritos; snapshots incluem quatro fighters, ACKs e hash e respeitam ≤1 KiB: PASS.
- Reconexão recupera o slot por token rotativo; espectador não ocupa slot nem envia input e recebe o stream: PASS.
- Replay terminal é reexecutado/verificado no servidor com hash determinístico: PASS. Download/playback de replay v4: NÃO IMPLEMENTADO nesta fatia.
- Cenas Godot apresentam quatro criaturas e fluxo host 2v2/espectador: PASS.
- AW v3 1v1, serviço Linux empacotado e contratos existentes: regressão PASS.

## Verificações reproduzíveis

- `make GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go GODOT=/home/meada/.local/bin/godot network-team-arena-smoke` — PASS; contém testes Go focados, quatro `NetworkClient` reais via WebSocket e smoke de quatro cenas de arena + espectador. Log da execução agregada foi retornado pelo comando (a cena também está em `.agent/logs/network-team-arena-scene-smoke.log`; cliente em `.agent/logs/network-team-arena-godot-smoke.log`).
- `go test ./...` em `server/` — PASS; `.agent/logs/network-team-arena-go-full-suite-v1.log`.
- `make network-arena-smoke` — PASS para cliente/cena AW v3 e servidor Linux empacotado; saídas preservadas em `.agent/evidence/network-arena-client-smoke-v1.txt`, `.agent/evidence/network-arena-scene-smoke-v1.txt` e `.agent/evidence/network-arena-packaged-client-smoke.txt`.
- `make local-lobby-server-smoke` — PASS; `.agent/logs/local-lobby-server-smoke.log`.
- Importação Godot headless — PASS; `.agent/logs/network-team-arena-editor-import-v1.log`.
- `git diff --check` — PASS após sincronizar código, documentos e registros desta unidade.

## Limites e gate

O smoke de equipe foi repetido em processos independentes e os hashes terminais variam com os inputs/ordem de chegada; convergência dentro de cada execução foi confirmada. A hospedagem segue loopback-only, o Windows foi apenas cross-compiled, a arena ainda usa roster fixo e AW v4 não possui API de download/playback de replay. Não declarar GATE-09 aprovado; esta é uma fatia, não cumprimento integral da seção 36.

## Continuidade operacional

Benchmark v4 de combate permanece ativo; consultar `.agent/evidence/ai-combat-benchmark-100k-v4-progress.json` e confirmar PID/hash antes de tocar entradas. No checkpoint: 174 lotes / 75.168 partidas; runner serial. Próxima prioridade mantida em `arena.combat_lab.current_source_100k_v4` e depois caminho crítico de arena vertical slice.
