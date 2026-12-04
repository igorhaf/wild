# Checkpoint 0048 — Fontes de equipamento e progressão normalizadas

- **Unidade:** `arena.competitive_loadout_equipment_progression_sources_v1`; base: 0047.
- **Implementação:** ruleset v0.2.0, seis amuletos competitivos emprestados e quatro faixas de nível real (1–10, 11–30, 31–60, 61–100). Modificadores entram antes do projetor unificado; equipamento e estrato são espelhados em jogador e IA. Inputs, regras e ratings entram no hash. Sem XP/recompensas na partida.
- **Verificação:** smoke com perfil isolado nível 25, fronteiras, efeito, bounds/soma 45, combate e isolamento; `make test`; validador; matriz repetida 432/432, SHA `6327a081164d3f65778b91d25fb62bbb5e1b9e498f41ff05a4d768e621fe028c`; 28 pareamentos cobertos; análise agregada repetida; captura revisada.
- **Diagnóstico sem gate:** duelos azul 123/vermelho 165; equipes azul 53/vermelho 91; 31/144 espelhos divergiram. Amostra por item/faixa curta; balanceamento não aprovado.
- **Limite de escopo:** catálogo emprestado para competição; inventário/economia e obtenção PvE de equipamento pendem.
- **Evidências:** `.agent/evidence/competitive-loadout-equipment-progression-v1.md/json`; matriz v21; análise por estrato; captura.
- **Próxima ação:** integrar amuletos ao inventário/economia PvE real; expandir modos competitivos e matriz de 100.000 partidas, mantendo abertos os demais gates.
