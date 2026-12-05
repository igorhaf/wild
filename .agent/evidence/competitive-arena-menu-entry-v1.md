# Entrada do menu para a Arena Competitiva — v1

Data: 2026-12-05  
Tarefa: `phase1.competitive_arena_entry_v1`

O botão “Competitive Arena” abre a cena de arena e, pelo estado transitório do `GameState`, apresenta diretamente o rascunho competitivo normalizado. O fluxo oferece criatura, classe/elemento emprestados, fusões e equipamento; não passa pela Arena Rápida nem mistura seu estado casual.

O smoke de menu confirmou a abertura do rascunho, iniciou uma partida real com normalização ativa e saiu pelo controle `EXIT TRIAL`, verificando restauração das regras normais. `competitive_borrowed_loadout_smoke` continua verificando perfis simétricos, orçamento competitivo, combate contra IA e isolamento de XP. `make test` passou.

Captura revisada em 1280×720: `.agent/evidence/main-menu-competitive-arena-1280x720.png`, SHA-256 `ae199252f71ba558ed1a8190ce3adf0bdec2cadab51aa78fc2cb541f2be620ec`.

Limite: o destino competitivo local é funcional; matchmaking online, servidores e ferramentas comunitárias não estão entregues. `phase1.main_menu_full_access` e os gates relacionados permanecem em progresso.
