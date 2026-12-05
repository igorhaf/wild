# Diretório local de servidores comunitários — v1

## Unidade

`phase1.community_server_directory_manual_v1`

## Implementação

- O menu principal agora possui a rota **Community Servers**.
- A tela guarda até 24 endereços no perfil local, lista os endereços salvos e permite removê-los.
- Reutiliza a política de URL do cliente: `ws://` somente para loopback e `wss://` remoto; URLs com credenciais, texto malformado e duplicatas são rejeitados.
- **Open** leva à arena com o endereço selecionado preenchido. A conexão continua sendo uma ação explícita do jogador; o smoke prova que a tela abre desconectada e não contata o servidor.
- Ao retornar da arena, o endereço pendente é limpo pelo singleton de estado.

## Verificação

- `tests/community_server_directory_smoke.gd`: PASS — endereços local/remoto aceitos, política inválida e duplicatas rejeitadas, persistência e remoção confirmadas.
- `tests/main_menu_smoke.gd`: PASS — presença e limites geométricos do menu, gravação/remoção, passagem do endereço para a arena sem conexão, restante das rotas do menu.
- `tests/scene_flow_smoke.gd`: PASS — arena, exploração e 12 minigames; expectativa de ambiência atualizada para o loop Mosslight que a exploração restaura após a corrida aquática.
- `git diff --check`: PASS.

## Limites

É um catálogo manual persistido neste PC. Descoberta, lista pública centralizada, identidade/propriedade dos servidores, matchmaking e rankings ficam fora desta unidade e ainda fazem parte do trabalho multiplayer/menu. Nenhum endpoint remoto foi conectado; GATE-09 permanece aberto.

## Recuperação do alvo de verificação

A primeira execução de `make community-server-directory-smoke` foi feita antes de corrigir a posição do alvo no Makefile e acabou executando comandos seguintes da receita `test`; ela falhou na antiga asserção `scene_flow_smoke.gd:96`, que esperava ausência total de ambiência após voltar ao bosque. O comportamento correto agora restaura `ambience_mosslight.wav`. O alvo Make foi reposicionado e executa somente o smoke do diretório; o teste de fluxo foi repetido isoladamente e passou. A tentativa ampla truncada não representa aprovação de `make test`.

Evidências de comandos: `.agent/evidence/community-server-directory-manual-v1.txt`.
