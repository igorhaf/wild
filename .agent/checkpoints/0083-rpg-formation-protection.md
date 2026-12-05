# Checkpoint 0083 — formação e proteção do RPG

- Goal único permanece ativo; GATE-10 não aprovado.
- Unidade `rpg.formation_protection_v1` completa: formação 2×2, bloqueio de retaguarda para melee com frontline vivo, alcance de classes, proteção com interceptação, troca de slots e validação prévia sem mutação em ação inválida.
- Smokes de regras táticas e replay determinístico passaram; `make test` integral e validadores passaram. Smoke de áudio também limpa players transientes e já não gera erro de recurso em uso.
- Evidência `.agent/evidence/rpg-formation-protection-v1.md`.
- Próxima unidade persistida: `rpg.status_synergy_v1` para efeitos de estado e sinergias declarativas de classe/elemento; ainda faltarão ambiente, ações conjuntas, IA, interface e persistência.
