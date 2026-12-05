# Menu: créditos e apoio local — v1

Data: 2026-12-05  
Tarefa: `phase1.credits_support_routes_v1`

O menu agora abre um painel de créditos com a versão real do Godot em uso e referências verificáveis aos recursos, código e registros de proveniência mantidos no repositório. A tela “Support the project” oferece um formulário de feedback e grava a nota em `user://community/feedback/` sem exigir conta ou conexão externa; mensagens vazias são recusadas.

A captura 2D revisada em 1280×720 está em `.agent/evidence/main-menu-credits-support-1280x720.png` (SHA-256 `d503799f74b6fc8e4c4814cbce1dc3b6a1a206b7de61263bc6a187ce0dca8190`). `main_menu_smoke` abriu e fechou os créditos por Escape, salvou feedback de teste e confirmou o conteúdo persistido, depois percorreu as rotas já existentes. A suíte `make test` passou integralmente.

Limite de escopo: esta unidade completa somente créditos e apoio local. Continuar/Novo mundo, arena competitiva, laboratório e rotas de multiplayer/servidores comunitários seguem pendentes; a tarefa `phase1.main_menu_full_access` e os gates correspondentes permanecem em progresso. Não há destino de doação externo configurado, então nenhum botão de pagamento é apresentado.
