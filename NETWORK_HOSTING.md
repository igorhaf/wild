# Hospedagem comunitária do Anima Wilds

Este guia descreve o recorte atual de servidor dedicado para partidas AW v1/v3. O servidor guarda salas e partidas em memória; o lobby, matchmaking, bots, espectadores e replay funcionam apenas entre clientes ligados à mesma instância. Não há descoberta global, contas, rating, histórico persistente, matchmaking cross-server ou travessia universal de NAT. Não prometa conectividade direta quando roteadores/firewalls não a permitem.

## Requisitos do host

- Uma máquina Linux amd64 ou Windows amd64 acessível aos jogadores.
- O executável empacotado em `server/packaged/<linux-amd64|windows-amd64>/`; jogadores não precisam instalar Go, Godot ou ferramentas de desenvolvimento.
- Um nome DNS e um proxy TLS reverso para fornecer `wss://`. O lobby HTTP não termina TLS sozinho.
- Para o exemplo Caddy, permita conexões de entrada TCP 443. O processo do lobby fica somente em loopback.

## Iniciar o lobby

Linux:

```sh
./anima-wilds-lobby.bin -addr 127.0.0.1:8787
```

Windows PowerShell:

```powershell
.\anima-wilds-lobby.exe -addr 127.0.0.1:8787
```

O processo imprime `READY ws_url=ws://127.0.0.1:8787/ws`. Confirme saúde local:

```sh
curl --fail http://127.0.0.1:8787/healthz
```

A resposta esperada é `ok`. Preserve o terminal/process manager do host ativo; encerrar o processo elimina salas e replays em memória.

## Terminar TLS e encaminhar WebSocket

Exemplo mínimo de `/etc/caddy/Caddyfile`:

```caddyfile
arena.example.org {
    reverse_proxy 127.0.0.1:8787
}
```

Configure DNS `arena.example.org` para a máquina e use um certificado TLS válido gerenciado pelo proxy. O Caddy encaminha automaticamente o upgrade WebSocket. Confirme primeiro `https://arena.example.org/healthz` e depois conecte o cliente a `wss://arena.example.org/ws`. Se o host usa outro proxy, ele precisa encaminhar HTTP/1.1 Upgrade para `/ws` e manter a conexão WebSocket aberta.

Não exponha a porta `8787` à Internet; o lobby foi deliberadamente mantido em loopback e o proxy entrega TLS público. O exemplo não implanta, reinicia nem configura firewall/DNS/certificados no computador do proprietário.

## Cliente e sala

No menu Multiplayer → Community Servers, adicione o endpoint `wss://arena.example.org/ws`, selecione-o e abra a arena. Quick Match combina jogadores apenas nessa instância; alternativamente, um jogador pode criar sala privada por padrão, habilitar Public e compartilhar o room ID para entrar/assistir. Dados e replay desaparecem quando a sala é removida ou o processo reinicia.

## Verificação e limites conhecidos

- O executável Linux foi exercitado pelo smoke de ciclo de vida do servidor empacotado e por E2E local de cliente/arena.
- O executável Windows é cross-compiled e ainda não foi executado em Windows.
- Não houve implantação em host externo, teste de DNS/TLS/proxy público ou conexão através de NAT; esse guia documenta configuração, não comprova disponibilidade remota.
- Não há garantia de disponibilidade, persistência, moderação ou proteção contra abuso avançado. Limites técnicos proporcionais de sessão/conexão constam em `NETWORK_SPEC.md`.
