# Checkpoint 0047 — Fusões no draft local

- **Unidade:** `arena.competitive_loadout_fusions_v1`; base: checkpoint 0046.
- **Alteração:** ruleset público protótipo cataloga 66 fusões de classe e 66 elementais; o draft expõe ambas além das seleções base. A fusão selecionada substitui o poder-base da categoria e é espelhada no oponente IA. Projeção runtime unificada mantém 15 dimensões e 45 pontos por lado. Evolução, XP e progressão continuam isolados.
- **Verificação:** `competitive_borrowed_loadout_smoke`, `make test`, `validate_content.py`; matriz repetida 432/432 e byte-idêntica, SHA-256 `5cb8156f1412c036413d869c6e1b2997e8b07d2677fdc2074e0706d3e718b29c`; captura OpenGL revisada.
- **Diagnóstico sem gate:** duelos 168–120 e equipes 92–52 favorecem vermelho; 32/144 espelhos divergiram.
- **Pendências:** capacidade de equipamento/progressão, modos competitivos restantes, 100.000 partidas, equilíbrio e demais gates da especificação.
- **Evidências:** `.agent/evidence/competitive-borrowed-loadout-fusions-v1.md/json`, `.agent/evidence/ai-style-matrix-v20.md/json`, captura 1280×720.
- **Próxima unidade:** definir bindings, estratos e efeitos runtime de equipamento/progressão no mesmo vetor, com smokes de isolamento e hash.
