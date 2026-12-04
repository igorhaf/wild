# Evidência — torneio local jogável v1.1

Data: 2026-12-04
Escopo: subunidade `arena.tournament_playable_local_flow` de `arena.multifighter_modes`.

## Implementação

- O botão `TOURNAMENT` inicia uma exibição pública local de quatro participantes: criatura selecionada pelo jogador e três bots com outras criaturas-base. A seed gravada posiciona o humano na primeira semifinal.
- Semifinal humana e final são partidas reais da arena. A outra semifinal é um duelo AI-only real, que roda no mesmo tick de 60 Hz; seu resultado não é sorteado nem inserido manualmente.
- O botão/Enter avança somente após cada partida terminar. Mudança de modo fica bloqueada durante combate e loadout não permite fusões/evolução, conforme regras públicas v1.1.0.
- Semifinal, final e campeão são salvos em `user://tournaments/` após cada resultado. O evento registra seed, pares, placares, resultados, campeão, versão e SHA-256 exato de `content/tournament_rules.json`. Um registro final inválido não passa no validador do motor.
- Partidas de torneio não concedem XP, vitórias ou contagem de partidas ao perfil local. O evento segue explicitamente não ranqueado e sem normalização.

## Verificação reproduzível

- `tournament_flow_smoke`: PASS; inicia a chave pela UI, termina semifinal humana por impacto de combate, termina semifinal AI-only por simulação, joga final humana, confere campeão, loadout, isolamento de perfil, JSON salvo e validação após reload.
- `tournament_bracket_smoke`: PASS; valida regras, seeding, chave, scores, persistência e rejeição de registros alterados.
- `make test`: PASS; import Godot, onze smokes de gameplay, validadores de arte/proveniência e conteúdo.
- Logs: `.agent/logs/tournament-flow-smoke.log`, `.agent/logs/tournament-bracket-smoke.log`, `.agent/logs/ai-only-smoke.log` e demais logs em `.agent/logs/`.

## Inspeção visual

- Captura OpenGL 1280×720 via `xvfb-run -a godot --path . --script res://tools/capture_tournament_flow.gd`: `.agent/evidence/arena-tournament-semifinal-1280x720.png`.
- SHA-256: `13684333715eae261e1917240e554fbedaac5e46ed5e9a35d6a48ab9460877b9`.
- Revisei a identificação `LOCAL EXHIBITION v1.1.0`, rodada, espécies, vida e estado do botão durante a semifinal humana.

## Limites

O evento é 1 humano local + 3 bots, four-creature roster, eliminação em partida única. As IAs dos dois lados ainda têm capacidades/estratégias assimétricas, portanto resultados CPU-vs-CPU não são medida de força competitiva. Não há PvP local/online, convidados humanos, rating, temporadas, anti-cheat, equipes, replay completo ou orçamento de atributos. Regras continuam protótipo não ranqueado; não aprova gates nem conclui `arena.multifighter_modes`.
