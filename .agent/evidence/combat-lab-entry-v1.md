# Entrada do Laboratório de Combate — v1

Data: 2026-12-05  
Tarefa: `phase1.combat_lab_menu_entry_v1`

“Combat Lab” no menu leva diretamente ao modo Free Training da arena existente, com boneco de treino ativo, HUD identificado como TRAINING, recuperação e medição de dano/combo do sistema já implementado. A unidade não duplica o motor headless nem apresenta um dashboard estático. A unidade de laboratório automatizado continua registrada separadamente sob a seção 25 da especificação.

O smoke confirmou a entrada por menu, a presença do dummy e o retorno pela exploração. O perfil da criatura permaneceu idêntico antes/depois da passagem pelo laboratório. `team_arena_smoke` cobre a troca de modos e treino; `make test` passou integralmente.

Captura 1280×720 revisada: `.agent/evidence/main-menu-combat-lab-1280x720.png`, SHA-256 `b84472c7d03729b5f51445754df1bcbc7c3608d455e23c5c630e9e97ec479d63`.

Limite: esta é uma entrada ao treino local. Multiplayer, servidores comunitários, e todo o escopo completo da seção 25 continuam sujeitos aos próprios critérios e evidências. `phase1.main_menu_full_access` permanece em progresso.
