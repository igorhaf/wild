# Checkpoint 0136 — destinos do menu inteiramente visíveis

- Goal único Anima Wilds 1.0 segue ativo; a seção 34 e o gate da interface permanecem abertos.
- Critério desta unidade: todos os quinze destinos ativos presentes no código precisam aparecer sem clipping no cartão do menu em 1280×720, mantendo a coleção e suas rotas.
- Causa encontrada: quinze botões em uma coluna dentro de um painel de 250 unidades mostravam apenas os primeiros sete na captura anterior.
- Alteração: `scripts/main_menu.gd` agora usa uma grade de duas colunas; nenhuma ação foi removida ou renomeada. O smoke verifica o número de colunas, deslocamento da segunda coluna e containment vertical de cada botão.
- Verificação: `tests/main_menu_smoke.gd` passou em menos de 2 s no último run; saída em `.agent/evidence/main-menu-grid-smoke-v1.txt`). Captura OpenGL em 1280×720 passou e foi inspecionada; todos os destinos estão legíveis e a coleção continua acessível (`.agent/evidence/main-menu-1280x720.png`). A captura anterior foi preservada como `main-menu-1280x720-v1.png`.
- Limitação conhecida: captura via `--headless` usa renderer dummy, retorna textura nula e não serve para revisão visual; a captura OpenGL concluiu normalmente. Isso não é erro do jogo.
- O smoke estrutural não comprova todos os caminhos da seção 34. Servidores comunitários e outros requisitos ainda ausentes mantêm `phase1.main_menu_full_access` aberta.
- Benchmark de combate corrente foi preservado sem alteração de inputs: na atualização, oito lotes/3.456 lutas, zero timeouts, 57–59 s por lote. Gate 07 permanece aberto.
- Próxima ação: verificar progresso e integridade dos hashes do benchmark; continuar uma tarefa crítica independente sem tocar nas entradas hashadas.
