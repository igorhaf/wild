# Checkpoint 0051 — Runner de benchmark estratificado e retomável

- **Goal:** Anima Wilds 1.0 ativo; separado de Orbit. Preservar o arquivo preexistente `goal`, fora do Git.
- **Tarefa:** `arena.combat_lab` permanece `in_progress`; a meta de 100.000 combates completos ainda não foi executada.
- **Runner:** `tools/run_ai_combat_benchmark.py` executa a matriz Godot por lotes de 432, seed por lote, teto de 180 s, valida execução integral, persiste aggregate e hashes atomicamente após cada lote e permite retomada. Hashes de regras/dados/fontes de simulação impedem misturar versões. `make benchmark-combat-100k` visa pelo menos 100.000 completas; o tamanho em múltiplos de 432 resulta em 100.224.
- **Amostragem:** por seed, os 12 estilos enfrentam seis estilos adversários distintos cada um, em orientação espelhada. A seed rotaciona estilos, classes, elementos, fusões e equipamento/faixa. As estatísticas do agente são creditadas ao estilo que realmente jogou de cada lado.
- **Smoke:** dois processos com retomada completaram 864/864, 576 duelos, 288 equipes, zero timeout; 132 pares direcionados de estilo, 12 classes/elementos, 66+66 fusões e 28 combinações de amuleto/faixa. Teste unitário cobre Wilson, contagem de orientações, métricas e retomada; `make test` passou.
- **Diagnóstico:** azul/vermelho 372/492; IC Wilson descritivo de vitória vermelha 0,536–0,602. Taxas de estilos variam amplamente; fusões no smoke têm somente 8–12 exposições. Isso confirma problemas para investigar, não aprova equilíbrio.
- **Evidência:** `.agent/evidence/ai-combat-benchmark-smoke.md/json`; logs locais em `.agent/logs/`. Nenhum gate aprovado.
- **Próxima ação:** iniciar `make benchmark-combat-100k`. Uma execução completa estima cerca de 2 horas na taxa atual (~30 s por lote), persistindo o progresso por lote para retomada. Não editar fontes hasheadas durante a execução; manifest recusa retomada após qualquer mudança de simulação.
