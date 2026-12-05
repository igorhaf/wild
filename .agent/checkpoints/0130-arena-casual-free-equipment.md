# Checkpoint 0130 — Casual/Free com equipamento persistente

- Goal único permanece ativo. Tarefa pai `arena.competitive_casual_free_modes` segue em progresso; esta unidade cobre o buraco de estratos/equipamento, sem aprovar GATE-08.
- Dependências: `equipment.inventory_store_v1` e os rulesets locais já existentes.
- Implementação: inventário existente ligado à arena; Casual usa banda de experiência, banda de raridade, poder do equipamento e ID estável para escolher rival. Casual/Free aplicam as diferenças de capacidade dos modifiers equipados à ficha real sem projeção normalizada Competitiva; perfis de IA adversária recebem nível/equipamento próprios. Hash inclui identidade/modificadores/estatísticas; HUD e confirmação Free mostram vantagem não normalizada.
- Verificação final: arena_ruleset_smoke, combat_determinism_smoke, arena_smoke, competitive_borrowed_loadout_smoke, equipment_inventory_smoke, `tools/validate_content.py`, JSON e `git diff --check` PASS. Logs consolidados em `.agent/evidence/arena-casual-free-equipment-v1.md`.
- Suíte integral adiada porque processo preexistente PID 273373 ainda executa o benchmark RPG; processo preservado.
- Próximo passo: seguir a aceitação ampla de `arena.competitive_casual_free_modes` e seu balanceamento entre vários níveis/loadouts; não alegar matchmaking online ou equilíbrio global. GATE-08/GATE-09 permanecem abertos.
