# Evidência — harness de falhas e recuperação cooperativa 0101

## Escopo entregue

- Teste de integração `TestCooperativeFaultScheduleAndReconnectRejectsReplayedSequence` usa dois clientes WebSocket e um relay local que aplica atraso/jitter fixo de 25–80 ms a frames de input. A agenda omite input em tick escolhido; seed `0x5eed1234` e aplicação manual dos ticks tornam o estado reproduzível.
- No tick 6, ambos os clientes recebem IDs `[2,2]` e hash `7fd1a834afb203a74ca32e1445aa00017d4ca291017f93d7755cb9c697b97463`.
- O host cai abruptamente. O cliente restante recebe `Result(aborted)` com hash do resultado terminal do servidor. Uma nova conexão que apresenta o token aleatório do host recupera exatamente esse mesmo resultado enquanto a sala continua viva.
- Reenviar o mesmo frame com sequência duplicada termina a conexão. Usar o token consumido numa sessão nova válida recebe rejeição. O teste então cria nova sala e confirma que os dois participantes recebem o mesmo seed/hash inicial.
- O token é aleatório, associado à sala em memória e consumido uma única vez. A operação só recupera resultado terminal; não reanexa uma sessão, estado ou partida ativa.

## Verificações reproduzíveis

- `cd server && go test -count=10 -run '^TestCooperativeFaultScheduleAndReconnectRejectsReplayedSequence$' ./internal/lobby` — PASS (10 execuções; hash terminal idêntico).
- `cd server && go test ./...` — PASS.
- `cd server && go test -race ./...` — PASS.
- `make network-lobby-smoke GO=<Go 1.27.4>` — PASS; dois clientes Godot completaram lobby e co-op autoritativo com hash compartilhado `f35536c44fbe3b2307f3f934a440650581891229fc45c295429a412538af008f`.
- `make package-local-servers GO=<Go 1.27.4>` — PASS. Linux amd64 e Windows amd64 reconstruídos; Windows é cross-build sem teste nativo.
- `network_protocol_smoke.gd` — PASS; `godot --headless --editor --path . --quit` — PASS e registrou `NetworkClient`/`NetworkProtocol`.
- SHA-256 Linux: `377d1e72c11ad51784837cb14ad86553e6de107f9bda078f5745bc44ef69ed5e`.
- SHA-256 Windows: `6598c6cb429caa20c529ea44c8669e3298c59c00d49dd6958f0c9a14cb79fccd`.

## Limites

O relay atrasa mensagens WebSocket no loopback; a omissão representa input de jogador ausente, não perda de pacote IP. Não foram medidos RTT real, NAT ou tráfego aberto. O escopo não fornece autenticação de conta, TLS, retomada de partida ativa, persistência ou confiança competitiva. GATE-07 continua parcial. Validação posterior: `make test` integral passou depois da unidade 0102 no estado combinado.
