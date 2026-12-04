# Checkpoint 0045 — Runtime de capacidade unificada por loadout

- **Unidade:** `arena.unified_capacity_runtime_v1`.
- **Base:** checkpoint 0044, preservando o projetor water-filling determinístico e o schema de 15 dimensões.
- **Implementação:** cada loadout do laboratório AI-only agora coleta fontes do perfil de criatura, classe, elemento e fusões; projeta 45 pontos; aplica os quinze resultados em valores/efeitos de combate e inclui ratings, fontes e stats no hash.
- **Cobertura de código:** smokes verificam ambos os lados, suporte, fusões, saúde, energia/economia, força, velocidade, mobilidade, defesa, alcance, controle, recuperação, combo, DPS, invulnerabilidade, cura, sinergias e passivos. Pools antigos de 15 pontos de classe e 30 de criatura ficam desligados no laboratório integrado.
- **Verificação:** `make test` passou; `unified_capacity_runtime_smoke` e `competitive_capacity_smoke` passaram; validadores de conteúdo/assets passaram. Duas matrizes concluíram 432/432 (288 duelos + 144 equipes), sem pendências, com JSON idêntico SHA-256 `5dd3fb1656968b124fe8f4733ae6636d1f2b2e2391ea1f1609b0a351bbb2af0e`. Matriz v17 preservada: `e6ac3f28e9e5d25de4a4997fa203fd038cc4a6dbe9fd4649b484b44963bfede3`.
- **Diagnóstico não aprovado:** duelos 168–120 para vermelho; equipe 92–52 para vermelho; 32/144 espelhos divergiram. Não constitui gate de equilíbrio.
- **Limites:** somente laboratório AI-only e fontes espécie/classe/elemento/fusões. Equipamento, progressão, loadouts emprestados no cliente competitivo, estratificação completa, 100.000 partidas e todos os gates de `PROJECT_SPEC.md` seguem pendentes.
- **Evidências:** `.agent/evidence/unified-loadout-capacity-runtime-v1.md/json`, `.agent/evidence/ai-style-matrix-v18.md/json`, logs em `.agent/logs/`.
- **Próxima ação:** integrar loadouts competitivos emprestados ao cliente e definir/adicionar bindings de fontes de equipamento e progressão para o mesmo vetor, com estratos reproduzíveis; depois ampliar o laboratório até a amostra exigida e seguir os gates restantes.
