# Evidência — regras e chave eliminatória local v1

Data: 2026-12-04
Escopo: subunidade `arena.tournament_rules_and_bracket_engine` de `arena.multifighter_modes`.

## Implementação

- `content/tournament_rules.json` publica regras `1.0.0` para uma exibição local de eliminação simples com quatro vagas, duas semifinais e final; elenco legal é o roster-base atual.
- As regras declaram algoritmo de seeding SHA-256 com seed explícita e desempate por ID, série first-to-1, sem empates. Marcam modalidade como protótipo não ranqueado, sem normalização, pontos de ranking ou XP.
- `TournamentBracket` gera o chaveamento em ordem determinística, bloqueia a final até ambas as semifinais serem registradas, confere placares (incluindo limite first-to), vencedores e grava o campeão.
- Cada registro fixa versão e SHA-256 dos bytes das regras, seed, participantes, confrontos, placares e campeão. Validadores rejeitam hash divergente, participantes/criaturas inválidos, chaveamento ou resultado inconsistentes.
- Validadores de conteúdo conferem regras e elenco; `make test` executa o smoke Godot que percorre a chave e reabre um registro JSON local.

## Verificação reproduzível

- `tournament_bracket_smoke`: PASS para seeding independente da ordem de entrada, criação de semifinal/final, rejeição de vaga ilegal, final prematura, placar empatado ou acima do limite, semifinal duplicada, placar inconsistente, progressão, campeão e gravação/releitura validada.
- `validate_content.py`: PASS para schema/propriedades públicas e elenco legal.
- `make test`: PASS; import Godot, nove smokes de gameplay, validadores de arte/proveniência e conteúdo.
- Logs principais: `.agent/logs/tournament-bracket-smoke.log`, `.agent/logs/editor-import.log`, `.agent/logs/team-arena-smoke.log` e os demais logs do `make test`.

## Limites

Não há tela de torneio, fluxo para entrar/iniciar, integração da chave com a arena, execução automática dos combates de outros participantes, suporte online, melhor-de-N séries, ranking ou auditoria anti-cheat. Os valores de combate não são normalizados nem balanceados. Esta é infraestrutura de regras/chave verificável, não modalidade completa, gate aprovado ou conclusão de `arena.multifighter_modes`.
