# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`.
2. Verificar `git status` e preservar alterações existentes, em especial o arquivo vazio `goal` preexistente.
3. Executar `godot --headless --path . --editor --quit` e `godot --headless --path . --script res://tests/arena_smoke.gd`.
4. Continuar a fase 1: colisões/combate, animações por estado, IA legível, acesso a quatro criaturas e áudio visualmente inspecionável.
5. Atualizar testes, capturas, estado, evidências e checkpoint local; seguir o roadmap sem desativar o Goal.

Goal permanece ativo até cumprir todos os gates e critérios finais de `PROJECT_SPEC.md`.
