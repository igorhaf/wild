# Checkpoint 0046 — Draft local de loadouts emprestados

- **Unidade:** `arena.competitive_borrowed_loadout_local_v1`.
- **Base:** checkpoint 0045, capacidade unificada de 15 dimensões/45 pontos no laboratório.
- **Implementação:** botão `COMPETE` abre um draft local de criatura (4), classe-base (12) e elemento-base (12). O modo inicia um duelo humano vs IA real; os poderes são espelhados no bot e os dois perfis passam pela normalização unificada. Regras públicas v0.1.0 identificam o modo como protótipo não ranqueado.
- **Isolamento:** nenhuma progressão, XP, resultado de perfil ou rating é aplicado; fusões e evolução estão desativadas neste draft. Sair restaura perfil de roster, seleção e tamanho de equipe anteriores. O torneio eliminatório público segue separado.
- **Verificação:** `make test` passou (incluindo smoke novo, fluxo de torneio anterior e validadores). `competitive_borrowed_loadout_smoke` e `validate_content.py` passaram. Captura OpenGL 1280×720 revisada. Duas matrizes: 432/432 completas, 288 duelos + 144 equipes, JSON idêntico SHA-256 `787b0d54f74eb3ed7065563b64c54d241ba37b5d2df95b62e5827cfc0a8a4b2e`.
- **Diagnóstico não aprovado:** duelos 168–120 para vermelho; equipe 92–52 para vermelho; 32/144 espelhos divergiram. Não é gate de equilíbrio.
- **Limites:** protótipo local, sem fusões no draft; equipamento/progressão fora do vetor; casual/free/online e matchmaking ausentes; 100.000 partidas e todos os outros gates da especificação seguem pendentes.
- **Evidências:** `.agent/evidence/competitive-borrowed-loadout-local-v1.md/json`, `.agent/evidence/ai-style-matrix-v19.md/json`, `.agent/evidence/arena-competitive-loadout-1280x720.png`.
- **Próxima ação:** incluir fusões no draft com projeção de fonte por loadout e adicionar bindings de equipamentos/progressão ao vetor existente; depois expandir os outros modos competitivos e a amostragem do laboratório.

- **Correção de regressão:** o reset da arena limpava flags previamente restauradas. A restauração agora acontece depois de `_reset_match()`; novo `make test` completo passou com o smoke exercitando fusões anteriores ao trial.
