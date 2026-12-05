# Evidência — núcleo de simulação autoritativa de arena (unidade 0125)

- Data: 2026-12-05.
- Tarefa: `network.authoritative_arena_sim_v1`.
- Godot project/server toolchain: Go 1.27.4, Linux amd64.
- Escopo desta unidade: biblioteca determinística sem transporte, lobby ou UI.

## Implementação

- `server/internal/simulation/arena` implementa regras `arena-duel-authority-v1`, 60 ticks/s, coordenadas inteiras fixas e limites de arena.
- Os únicos loadouts aceitos são IDs do roster compilado. `Input` só define sequência e ação; o servidor resolve os atributos.
- Cada sessão tem slot próprio, sequência estrita e no máximo um comando aceito por tick. Ações cobertas: quatro direções, light, heavy, special, guard, dash e wait.
- O servidor resolve movimento, facing, hit range, bloqueio frontal, energia, cooldowns, invulnerabilidade, ataques simultâneos, nocaute, empate e timeout. Snapshots incluem hash SHA-256 e replay reproduz estado a partir do log de comandos.
- Um teste garante que os quatro perfis do servidor correspondem aos atributos da fonte `content/arena_roster.json`.

## Verificação

- `cd server && go test ./... -count=1 -v`: PASS; saída `.agent/evidence/network-authoritative-arena-go-test-v1.txt`.
- `cd server && go test -race ./... -count=1`: PASS; saída `.agent/evidence/network-authoritative-arena-race-test-v1.txt`.
- `cd server && go vet ./...`: PASS; saída `.agent/evidence/network-authoritative-arena-vet-v1.txt`.
- Smokes cobrem ownership/sequência de input, rejeição de roster não aprovado, sincronização dos perfis com content, movimento/bounds, guarda, light/heavy, custo/alcance de special, dash/invulnerabilidade/cooldown, KO simultâneo, timeout e repetibilidade do replay.

## Limites

- Ainda não existe protocolo AW para arena, integração do engine no lobby, UI/cliente Godot, snapshots em rede, reconexão online nem empacotamento dessa modalidade.
- O núcleo também ainda não reproduz todos os sistemas do combate local: hitstop, combos, status, classes, elementos, fusões, loadouts competitivos e equipes permanecem pendentes.
- Os valores-base estão espelhados em código do servidor e protegidos por teste contra o roster; a integração futura deve manter validação desse vínculo.
- Esta unidade não conclui a arena online, GATE-08 ou GATE-09. O processo Godot PID 273373 permanece ativo, por isso a suíte completa Godot não foi executada; os testes Go não dependem desse processo.
