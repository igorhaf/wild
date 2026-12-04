# Retomada — atributos de classe ativos

- Unidade mais recente `arena.class_stat_runtime_v1`: defesa, controle e suporte de classe agora afetam dano recebido, duração de status e cura com coeficientes limitados e validados em `content/combat_tuning.json`. Smokes cobrem fórmulas e aplicação real.
- `make benchmark-styles` repetido: 432/432 completas, zero timeout, JSON idêntico SHA-256 `51d0b16e8d81bcda8bfdd97ed6af8f882a7457051d41abb745e586b11f0fcb76`; duelo vermelho 168–120, 2v2 vermelho 92–52, 112/144 pares de duelo invariantes; amostra diagnóstica com desequilíbrio, sem tuning posterior. `make test` integral passou.
- Teste anterior de isolamento de nível repetiu com hash atualizado `d56b25292571363e6fb879599447963dff102cbb996fdc1d8f87ee9286b81d56`, pois defesa agora compõe o resultado. Perfil nível 1 e 100 continuam produzindo telemetria/hash iguais no duelo-base.
- Limites: efeitos de classe provisórios; arena competitiva e orçamento explícito ainda não existem; energia e outras dimensões requeridas faltam; sem 100.000 combates nem gate de equilíbrio.
- Próximo: modelar e validar orçamento de capacidade sobre dimensões reais, implementar normalização aplicada e expandir matriz de progressão/equipamento/evolução/fusão e 100.000 lutas.
- Goal único ativo, separado do Orbit. Preservar arquivo `goal`; sem publicação/distribuição.

- Unidade mais recente `arena.class_capacity_normalizer_v1`: runner AI-only projeta os cinco atributos de classe para orçamento de 15 pontos, ratings 1–5, inclui fusões e suporte, e grava modo/capacidade no hash. Duas execuções antes/depois da otimização de cache idênticas: 432/432, SHA-256 `9ec17d755b0945055e6e12dbe9ecdcba7a8b1320cd8eb870753dd9f5428b54dc`; duelos red 168–120, equipe red 91–53. `make test` passou.
- Limite decisivo: orçamento apenas dos ratings de classe dentro do laboratório. HP, energia, dano base, alcance, recuperação, combo, invulnerabilidade, passivos, sinergias e modo competitivo do cliente ainda faltam. Nenhum gate de equilíbrio/normalização total foi aprovado.
- Próximo: estender orçamento multidimensional a capacidades reais, implementar modo competitivo/loadouts emprestados, stratificar progressão/fusões/equipamento e atingir 100.000 combates reproduzíveis.
