# Checkpoint 0099 — recorte cooperativo autoritativo

- Task: `network.authoritative_coop_slice_v1`.
- Resultado: implementado e verificado em loopback. Protocolo AW v2, servidor Go 60 Hz e dois clientes Godot completam coop determinístico de coleta; a cena 2D de desenvolvimento apresenta o estado/resultados.
- Evidência: `.agent/evidence/network-authoritative-coop-v1.md`.
- Verificações: `make test GO=/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go` PASS; `cd server && /home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go test -race -count=1 ./...` PASS; replay/hash verificado por testes; resultado do smoke ponta a ponta `5aebbd50d4a32aaf589e99a72f0f3789e59f15e119f0f3bb021697f454e8c70f`.
- Dependências concluídas: contrato `AW` v1 e lobby WebSocket local 0097–0098.
- Limites: sem acesso remoto/segurança de produção, autoridade da arena/RPG, recompensa, menu, ciclo de vida de processo gerenciado ou servidor empacotado. Não marcar GATE-07 nem o co-op integral como aprovado.
- Próxima unidade: ligar a cena a uma rota útil no menu e projetar/buildar um processo Go local gerenciado/empacotado, cobrindo encerramento/erro e instalação sem Go; manter o bind restrito a loopback. Segurança remota, medição de transporte e serviços comunitários continuam unidades futuras.
