# Evidência — integração da arena autoritativa no lobby v1

Unidade: `network.authoritative_arena_lobby_integration_v1` (0127)

## Implementado

O lobby mantém salas em AW v1, cooperação em v2 e despacha arena em v3. Só o host pode iniciar a arena com dois participantes. A simulação associa slots às sessões, recebe ações validadas e sequenciadas, avança no tick fixo de 60 Hz, transmite snapshots/results e marca uma desconexão como `aborted`. O cliente Godot envia/recebe AW v3 e aceita valores numéricos JSON somente se forem integrais. O host recebe atualização de `member_count=2`. A cadência v2 continua a cada seis ticks; a arena v3 envia snapshots em cada tick para reconhecer inputs pendentes.

## Verificações PASS

- Go: `go test ./... -count=1 -v`. Log SHA-256 `6dba9e58cc5863b427d86d816300c7fc8a2f2e4fa596f0256a9140a270f3b65f`.
- Go race detector: `go test -race ./... -count=1`. Log SHA-256 `62957edde92d65fbba52e65ee40e1932c47e5ac84fbd34f90b9a210d421a5396`.
- Go vet: `go vet ./...` sem diagnósticos. Log vazio SHA-256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`.
- Godot `network_protocol_smoke`: PASS. Log SHA-256 `9d61882a1be22c32db44ead8ce79dd1df161a8b378c4309480605984cd385541`.
- Dois clientes Godot reais, lobby Go temporário loopback: ambos recebem Start e snapshots com hash idêntico; cada input é reconhecido e o segundo cliente recebe resultado validado `aborted` após fechar o host. Log SHA-256 `bb9861bf268014441f349eea7c7ffff11d8b0a84af7120119426aadbccc2d50b`.
- Regressão de dois clientes v2: PASS, lobby coop preservado. Log SHA-256 `a6418a6368a9b0c764ea7a534a4dc0af012304d486a3cafa5567768f525af0fb`.
- `git diff --check`: PASS.

## Limites e gate

A suíte global `make test` não foi executada porque o PID preexistente 273373 (`rpg_battle_balance_smoke.gd`) continua ativo no workspace compartilhado. Não foi encerrado. O servidor é loopback-only para esta fatia. Falta cena Godot visual conectada, host público/Internet, reconexão em andamento e integração com todos os modos/regras da arena; GATE-08/GATE-09 permanecem abertos.
