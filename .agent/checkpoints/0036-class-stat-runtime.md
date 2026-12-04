# Checkpoint 0036 — atributos de classe no combate

- Unidade: `arena.class_stat_runtime_v1`.
- Objetivo: ligar defesa, controle e suporte aos sistemas reais de combate e tornar seus coeficientes explícitos, limitados e testáveis.
- Defesa: dano recebido varia 4% por ponto em torno do rating neutro 3; controle: duração de efeitos varia 5% por ponto; suporte: cura varia 5% por ponto. Multiplicadores são limitados a 0,8–1,2. Valores provisórios sujeitos a medição ampliada.
- Evidência de teste: smokes verificam fórmulas, dano recebido de jogador/rival, acúmulo de stagger pós-mitigação, duração de status e cura de equipe; validator verifica configuração. `make test` integral passou.
- Matriz AI: 432/432 completa, zero timeout; 66 fusões de classe e 66 elementais; duas execuções JSON idênticas, SHA-256 `51d0b16e8d81bcda8bfdd97ed6af8f882a7457051d41abb745e586b11f0fcb76`. Resultado: duelo vermelho 168–120; equipes vermelho 92–52; 112/144 espelhos de duelo invariantes e 48/72 espelhos de equipe inverteram o lado vencedor. Nenhuma conclusão de equilíbrio.
- Evidências: `.agent/evidence/class-stat-runtime-v1.md`, `.agent/evidence/ai-style-matrix-v1.md/json`, `.agent/evidence/progression-pvp-isolation-v1.md/json`.
- Próximo: desenhar orçamento competitivo explícito baseado nos vetores reais (inclusive adicionar energia ou marcar sua ausência como dívida de sistema); aplicar normalização em arena competitiva; estratificar por nível/evolução/equipamento/fusões e estender laboratório até 100.000 combates completos. Nenhum gate aprovado.
- Goal único nativo ativo e independente de Orbit; sem publicação/distribuição.
