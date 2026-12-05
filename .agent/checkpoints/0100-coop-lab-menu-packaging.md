# Checkpoint 0100 — rota e servidor co-op local empacotado

- Task: `network.coop_lab_menu_and_packaged_server_v1`.
- Resultado: concluída e verificada no host Linux. Menu abre a cena de laboratório, autoload extrai e executa servidor Go Linux amd64, valida health, completa o ciclo de retorno/parada; servidores Linux/Windows amd64 estão empacotados como recursos.
- Evidência: `.agent/evidence/network-coop-lab-menu-packaging-v1.md`.
- Testes: suíte `make test GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go` PASS; `go test -race -count=1 ./...` PASS; lifecycle e menu smoke PASS; 2 clientes Godot completaram o objetivo com hash comum `5a0893b972994acde81adab36378cfdd46bc4e4111eb99e6d1171da4ed0d282d`.
- Artefatos: SHA-256 Linux `a09ffcb230233342085138dd72e1b4e5bcf8b95efbb2e68eb8df32438b8b103e`; Windows `ca956893cf3a8c09f542c0d54eb97112daf64f309c1893c22205eef3fab53b92`. Windows é apenas cross-build, sem execução nativa.
- Limites: loopback-only, sem cliente distribuído e sem auth/jornada remota/reconexão ou GATE-07.
- Próxima unidade: `network.reconnect_and_fault_harness_v1`, com falhas reproduzíveis, resiliência de sessão e resultado convergente ou aborto explícito em ambos clientes.
