# Anima Wilds — instruções do projeto

`PROJECT_SPEC.md` é a fonte canônica e integral de requisitos. Não reduza seu escopo nem altere critérios para adequá-los ao que foi implementado.

## Execução

- Desenvolva o jogo em Godot 4 estável, exclusivamente 2D, conforme a especificação.
- O universo contém somente animais e criaturas de anatomia predominantemente animal; não introduza humanos ou humanoides.
- Preserve alterações preexistentes. Antes de editar, confira `git status` e o estado do projeto.
- Trabalhe em unidades pequenas, com critérios, dependências, evidências e checkpoint em `.agent/`.
- Não declare gates aprovados sem evidências reproduzíveis. Diferencie implementação de verificação.
- Não faça push, publicação ou distribuição externa sem autorização explícita.
- Após cada unidade, atualize `IMPLEMENTATION.md`, `PROGRESS.md`, `RESUME.md`, estado e evidências relevantes.

## Continuidade

Consulte `.agent/state.json`, `.agent/tasks.json`, `ROADMAP.md`, `PROGRESS.md` e `RESUME.md` ao retomar o trabalho. O Goal único ativo é registrado pelo Codex; todas as fases pertencem a ele.

As regras incrementais de execução paralela, cache, automação, validação em níveis, reutilização e eficiência adaptativa estão resumidas em `.agent/OPERATING_ADDENDUM.md`; os textos originais dos quatro adendos permanecem em `.agent/OPERATING_ADDENDUM_I.md` (texto I incluído no resumo), `.agent/OPERATING_ADDENDUM_II.md`, `.agent/OPERATING_ADDENDUM_III.md` e `.agent/OPERATING_ADDENDUM_IV.md`. Elas aceleram o trabalho sem reduzir requisitos nem critérios de aceitação.
