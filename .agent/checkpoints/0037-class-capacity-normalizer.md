# Checkpoint 0037 — orçamento parcial de ratings de classe

- Unidade: `arena.class_capacity_normalizer_v1`.
- Implementação: o laboratório AI-only habilita uma projeção bounded water-filling de ataque, defesa, mobilidade, controle e suporte para soma total 15, ratings 1–5. Funciona com classes-base, fusões e provedores de suporte. O estado/hash marca habilitação e capacidade; cache por perfil reduz cálculo repetido.
- Verificação: smoke valida soma e limites; content validator verifica esquema/faixas; `make benchmark-styles` antes/depois do cache byte-idêntico; `make test` integral passou.
- Matriz: 432/432 partidas completas, zero timeout; 66 fusões de classe e 66 elementais; SHA-256 `9ec17d755b0945055e6e12dbe9ecdcba7a8b1320cd8eb870753dd9f5428b54dc`. Duelos vermelho 168–120, equipes vermelho 91–53. Não houve tuning por resultado; nenhum gate de equilíbrio.
- Escopo parcial explícito: exclui HP/perfis de espécie, energia (sistema ausente), dano base, alcance, recuperação, combos, invulnerabilidade, passivos, sinergias e custo de poderes. Não é modo competitivo disponível no cliente e não altera as regras públicas do torneio.
- Evidências: `.agent/evidence/competitive-class-capacity-v1.md/json`, `.agent/evidence/ai-style-matrix-v1.md/json`, `.agent/evidence/ai-style-matrix-v9.md/json`.
- Próximo: estender o orçamento a todos os atributos/efeitos requeridos com medição, criar e integrar o modo competitivo normalizado e loadouts emprestados; estratificar progressão/equipamento/evolução/fusões e levar a matriz a 100.000 lutas completas. Goal segue ativo.
