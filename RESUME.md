# Retomada — Goal único Anima Wilds 1.0

- Goal nativo `01a23e5c-67fe-7a61-b23f-4db0c543bf17` segue ativo; projeto independente de Orbit. Preserve o arquivo preexistente `goal` e não o inclua em commits.
- Último checkpoint: 0049, unidade Casual/Free local parcialmente implementada. Exhibition, Casual e Free têm seleção e hashes distintos; Casual escolhe rival por nível/faixa de poder local; ambos os modos usam crescimento persistido por nível. Free mostra aviso explícito e mantém recompensas normais. Exhibition restaura roster-base; COMPETE e torneio continuam separados.
- Verificação: `tests/arena_ruleset_smoke.gd` e `make test` passaram, com validadores de conteúdo/assets. Evidências e logs em `.agent/evidence/arena-rulesets-local-v1.{md,json}` e `.agent/logs/`.
- A unidade permanece aberta: inventário/equipamento persistentes ainda não existem, então Casual não inclui estratos reais de equipamento e Free não aplica equipamento persistido. Crescimento de combate não passou por balanceamento; matchmaking é apenas contra IA local. Nenhum gate foi aprovado.
- Próxima ação: implementar aquisição/equipamento persistente no fluxo PvE, integrar itens ao cálculo de poder casual e aos atributos de Free, testar perfil/migrações e reequilibrar em laboratório. A tarefa depende ainda de `arena.combat_lab`.
- Continuar a partir de `.agent/state.json`, `.agent/tasks.json`, `ROADMAP.md`, `PROGRESS.md` e `PROJECT_SPEC.md`; depois prosseguir pelos outros requisitos/gates, builds e executáveis. Não publicar/distribuir sem autorização explícita.
