# Unidade 0139 — endpoint remoto TLS para arena

## Critérios desta unidade

- Aceitar `ws://` apenas para loopback e permitir `wss://` remoto informado pelo jogador.
- Recusar HTTP, `ws://` remoto, endereços com credenciais, autoridade ausente e whitespace.
- Reter o caminho de partida local e a autoridade do servidor sem iniciar conexões externas no teste de política.
- Registrar o limite: aceitação/configuração de endpoint não comprova disponibilidade, implantação ou interoperabilidade com servidor remoto.

## Implementação e verificação

`NetworkClient` agora oferece `connect_to_server`; o wrapper `connect_to_loopback` continua disponível. `NetworkArenaScene` usa o método genérico e informa os esquemas aceitos. O smoke de política passou para loopback IPv4/localhost, WSS DNS/IPv6 e rejeições. O smoke ponta a ponta de arena passou com servidor temporário loopback e com o servidor local empacotado: handshake, rejeição de Start por cliente não-host, sprites animais, ACKs/hash autoritativos e aborto por desconexão.

O primeiro comando de integração apontou `GO_BIN` para `/usr/local/go/bin/go`, que não existe neste ambiente; falhou antes da execução. A repetição com o toolchain já instalado em `/home/meada/.local/share/anima-wilds/toolchains/go1.27.4/bin/go` passou. Os três arquivos de evidência histórica substituídos pelo harness foram restaurados do estado inicial limpo; os resultados desta unidade estão no arquivo de evidência novo.

## Fora desta unidade

Não foi feito contato externo. O lobby distribuído segue bind loopback; um host público exige proxy/terminação TLS e validação de implantação. Não há diretório, descoberta, hospedagem, reconexão em partida, prova de compatibilidade remota ou aprovação GATE-09.
