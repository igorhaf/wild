# Checkpoint 0030 — agente de suporte em equipe

Data: 2026-12-04

## Unidade

`arena.team_support_agent_v1`: adicionar suporte aliado funcional e determinístico a agentes companheiros em arena.

## Implementação e evidência

- Commit de implementação: `55d3eda` (`feat(arena): add autonomous team support actions`).
- Política e triagem de aliados, aproximação, cura limitada, remoção de queimadura/lentidão, armadura temporária e cooldown de cinco segundos.
- Telemetria por lado inicializa ao abrir a primeira luta; cura e ações de suporte registradas.
- Hash de equipe incorpora cooldown e estado RNG; FFA filtra por identidade de equipe.
- Smoke confirma cura azul/vermelha, armadura, métricas, cooldown, hash estável e hash sensível ao cooldown.
- `make test`: PASS (import Godot, onze smokes, validadores de ativos/proveniência/conteúdo).
- Evidência detalhada: `.agent/evidence/team-support-agent-v1.md`.

## Limites

É uma unidade local de comportamento, ainda sem simulação ampla de equipes na matriz. Progressão estratificada e 100.000 partidas completas permanecem pendentes. A taxa de acerto de projéteis continua diagnóstico n=24 e 29 pares espelhados divergem. Nenhum gate de equilíbrio foi aprovado.

Próxima ação: integrar cenários de equipe ao laboratório, estratificar progressão, investigar alertas existentes e ampliar para 100.000 combates reproduzíveis.

Goal Anima Wilds permanece ativo; sem publicação/distribuição.
