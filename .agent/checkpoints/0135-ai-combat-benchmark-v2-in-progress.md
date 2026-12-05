# Checkpoint 0135 — benchmark AI-only em código atual iniciado

- Goal integral Anima Wilds 1.0 segue ativo.
- A auditoria de evidência mostrou que o benchmark 100.224 (v1) hashava `scripts/arena.gd` como `8e62bd42…`, enquanto o baseline aprovado atual é `6d3035e3…`; portanto v1 não verifica o código atual para GATE-07.
- Iniciado benchmark de 100.000 partidas sob manifesto novo `.agent/evidence/ai-combat-benchmark-100k-v2-progress.json`, preservando o v1. Execução no PID 396187/396188, sessão 65285. Lote seed 2026 concluído: 432/432 em 57,3 s; processo avançou para o lote seguinte.
- SHA do runner `tools/run_ai_style_matrix.gd`: `eb56721abcbeb71571ead078901dbdb47a7a2cd43cfd15bf389318abebd7fa97`. SHA `scripts/arena.gd`: `6d3035e34453884dad36c11a4cc465f8ec26d302d2a9fa007eb2ed2a1b408`.
- Unidade ainda em andamento; nenhum resultado de balanceamento ou gate é aprovado. Preservar PID 273373 e demais processos antigos. Não alterar arquivos do hash de entrada enquanto o processo roda.
