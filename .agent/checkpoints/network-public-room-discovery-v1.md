# Checkpoint — descoberta local de salas públicas

- **Unidade:** `network.public_room_discovery_v1`
- **Goal:** Anima Wilds 1.0; GATE-09 continua aberto.
- **Estado:** implementação e verificação focal concluídas.
- **Especificação:** `PROJECT_SPEC.md` §36 (salas privadas/públicas e descoberta local quando disponível).

## Escopo executado

- Sala criada sem campo de visibilidade continua privada, preservando o payload legado `{}`.
- AW v1 kind 3 aceita opcionalmente `{"visibility":"public"}`; kinds 8/9 listam até 16 salas públicas com vaga no servidor atual, ordenadas por ID. A lista indica truncamento e exclui salas privadas, cheias ou com partida iniciada.
- Cliente Godot adiciona toggle Public, ação Browse e seleção da sala descoberta para preencher Join.
- Inclusão no lobby dedicado e na versão Linux empacotada local; sem descoberta global de servidores.

## Evidência

Veja `.agent/evidence/network-public-room-discovery-v1.txt` para comandos, resultados, hashes dos artefatos e o limite de validação. Go cobre privacidade e lotação; Godot cobre framing e fluxo real de dois clientes; `make network-arena-smoke` inclui cena de arena e servidor Linux empacotado.

## Estado do gate e continuidade

GATE-09 não foi aprovado. Servidor empacotado continua loopback-only; não houve conexão remota. Matchmaking automático, reconexão durante partida, bots de preenchimento, equipes online, espectadores, replays e as outras condições da seção 36 seguem pendentes.

Benchmark AI v4 é independente e permaneceu em execução. Seus hashes de matriz, simulação, IA e conteúdo foram verificados após a unidade, sem divergência. Não interromper o processo; retomar pelo manifesto.
