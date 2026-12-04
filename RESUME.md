# Retomada — Goal único Anima Wilds 1.0

- Goal nativo `01a23e5c-67fe-7a61-b23f-4db0c543bf17` ativo; projeto independente de Orbit. Preserve o arquivo preexistente `goal` e não o inclua em commits.
- Estado autoritativo: `.agent/state.json`; tarefa atual `arena.combat_lab`. Último checkpoint 0050.
- Linha de base: `make benchmark-styles` repetido duas vezes, 432 combates completos por run, zero timeout, JSON idêntico SHA-256 `fad1b408318c216155f487e1d6788102213225bcfe0ee7dbdaef55ed69b50859`. A mesma seed prova determinismo, não independência estatística. Viés vermelho 165–123 duelos, 91–53 equipes; 31/144 espelhos divergiram. Nenhum gate aprovado.
- Próxima ação: implementar runner de alta escala com seed por combate, estratificação reprodutível, agregação streaming, timeouts/propriedades e intervalos de confiança; ampliar até 100.000 lutas completas. Só então voltar à unidade Casual/Free ainda incompleta por falta de equipamento persistente.
- Consulte também `.agent/tasks.json`, `ROADMAP.md` e `PROJECT_SPEC.md`. Não publicar nem distribuir sem autorização explícita.
