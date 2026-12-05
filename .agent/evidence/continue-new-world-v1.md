# Continuar e Novo mundo — v1

Data: 2026-12-05  
Tarefa: `phase1.continue_new_world_v1`

## Comportamento entregue

`WorldSession` mantém um save local schema 1 com geração, seed procedural, região e última posição de exploração. O arquivo é escrito via temporário e renomeação. `Continue` fica indisponível enquanto não há save válido; ao continuar, valida o schema/localização, reabre Mosslight com a mesma seed e restaura a posição. `New World` inicia uma nova geração e seed. Quando já existe um mundo, a interface pede confirmação explícita e informa que substituirá somente o save de mundo, preservando coleção/progressão das criaturas.

A seed entra no hash de coordenadas do bosque. A sessão é independente do perfil de criaturas e não apaga XP, seleção ou inventário.

## Verificação

- `main_menu_smoke`: sem save, Continue desativado; criação inicial; salvamento de posição ao sair; Continue restaura seed/posição; cancelamento da confirmação preserva o save; confirmação cria geração/seed diferentes e mantém a criatura selecionada.
- `exploration_smoke`: geometria e movimento determinísticos, seleção de criatura, portal de arena e NPC autônomo.
- `make test`: passou integralmente após a implementação.
- Captura OpenGL 1280×720 revisada: `.agent/evidence/main-menu-continue-new-world-1280x720.png` (SHA-256 `ef20ccb7d8895ef7b2583e7ccff3ef784e6047af8c462fd310ced00ad0ecb1d7`).

## Limites atuais

O save registra a geração e a posição do jogador no único bosque atual. Ainda não persiste estado individual de NPCs, missões, construções, chunks ou outras regiões; isso não satisfaz o mundo aberto praticamente infinito da especificação. A tarefa `phase1.main_menu_full_access` segue aberta, assim como os gates globais.
