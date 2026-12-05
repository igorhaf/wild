# Evidência — política de endpoint remoto da arena v1

Data: 2026-12-05.

## Política focada

Comando: `GODOT_BIN=/home/meada/.local/bin/godot tools/run-godot-check.sh .agent/logs/network-endpoint-policy-smoke.log --headless --path . --script res://tests/network_endpoint_policy_smoke.gd`

Resultado: `network_endpoint_policy_smoke: PASS (loopback ws and remote wss accepted; plaintext remote and malformed endpoints rejected)`. Os testes exercitam somente validação local; nenhum endpoint externo foi chamado.

## Integração local regressiva

Comando: `GO_BIN=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go GODOT_BIN=/home/meada/.local/bin/godot bash tools/run_network_arena_smoke.sh`

PASS em três rotas: dois clientes com lobby Go temporário; duas cenas de arena com o mesmo lobby; e autostart do servidor empacotado. As execuções confirmaram Start apenas pelo host, renderização das criaturas, ACKs com hash comum e aborto após desconexão. O harness criou logs nos nomes históricos; eles foram restaurados ao conteúdo original limpo e não são evidência desta unidade.

## Código e limites

A mudança limita a entrada do cliente: WS em loopback, WSS remoto, sem credenciais na URL. A conexão remota real, certificado/proxy, servidor público/comunitário e distribuição seguem por verificar; esta evidência não aprova multiplayer remoto ou GATE-09.
