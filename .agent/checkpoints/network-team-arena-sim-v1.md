# Checkpoint — simulação autoritativa de equipe v1

**Unidade:** `network.team_arena_sim_v1`  
**Data:** 2026-12-05  
**Estado:** subunidade concluída e verificada; integração multiplayer 2v2 e GATE-09 continuam abertos.

## Critérios

- Acrescentar regras determinísticas para quatro slots estáveis, um por sessão, equipes 0–1 e 2–3.
- Validar ownership e sequência de input por lutador.
- Resolver ações simultâneas, seleção de alvo estável, knockout por equipe e resultado.
- Reproduzir comando/estado com hash final igual sem alterar o contrato AW v3 1v1.

## Implementação

- `server/internal/simulation/arena/team.go` adiciona `TeamGame`, `TeamSnapshot`, `TeamResult`, `TeamReplay` e ruleset `arena-team-authority-v1`. AW v3 `Game` e estruturas de duelo permanecem intocados nesta unidade.
- Cada uma das quatro sessões controla apenas seu slot; cada slot admite uma ação por tick e mantém `InputID` monotônico. Alvos são escolhidos pela distância Manhattan com desempate pelo primeiro slot estável; dano resolve em buffer antes do KO.
- Timeout compara HP somado por equipe. KO simultâneo produz empate. Estado serializado inclui equipe e slots para hash.

## Evidência

- `cd server && /home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go test -count=1 ./internal/simulation/arena` — PASS; saída em `.agent/logs/network-team-arena-sim-go-test-v1.log`.
- Testes cobrem quatro slots/teams, ownership de sessão, duplicata por tick, sessão/slot inválidos, replay a partir do estado inicial canônico com hash idêntico e KO simultâneo. Um teste inicial tentou reexecutar após mutar estado inicial diretamente e divergiu; o fixture foi corrigido sem mudar a regra de produto.
- Benchmark v4 permaneceu ativo e seus hashes de matriz e das 11 entradas de regras/conteúdo conferiram no checkpoint: 64.800 partidas, 150 lotes, seed 2175. Runner Python PID 411820; processo Godot consultado foi preservado.

## Limites e próxima ação

Sem integração no lobby, schema wire, clientes Godot, transferência de replay/spectadores nem E2E de quatro clientes. Esta unidade não satisfaz `network.online_team_arena_v1` nem aprova GATE-09. Próxima: versionar contrato de arena de equipe e integrar sala com quatro clientes, preservando AW v3.
