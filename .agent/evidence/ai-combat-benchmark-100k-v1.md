# Auditoria do laboratório de combate 100k — v1

- Data: 2026-12-04.
- Estado: execução concluída e auditada como diagnóstico; equilíbrio **reprovado / não aprovado**.
- Alvo: 100,000; concluídas: 100,224 em 232 seeds (intervalo 2026–2257).
- Manifesto mutável original (preservado fora do commit): `.agent/evidence/ai-combat-benchmark-progress.json`, SHA-256 `69aa2fb5740af7e01a671994e8a3ea152798d341243f78516bd71541da60af72`.
- Hashes das entradas do runner por arquivo (regras, dados e scripts) estão preservados no resumo curado JSON; o hash do script de matriz é `eb56721abcbeb71571ead078901dbdb47a7a2cd43cfd15bf389318abebd7fa97`.

## Resultados agregados

- Geral: Azul 43,613 (43.52%); Vermelho 56,611 (56.48%), IC de Wilson 95% de Vermelho [56.18%, 56.79%]; 0 timeouts. Média de 9.36 s e 134.75 de dano total.
- Duelos: 66,816, Azul 29,715, Vermelho 37,101, 0 timeouts.
- Equipes: 33,408, Azul 13,898, Vermelho 19,510, 0 timeouts.
- 12 estilos: pior exposição `support`; melhor `aggressive`. A tabela descritiva mede win share da exposição registrada e não deve ser lida como força causal isolada.
- Classes e elementos: 12 de cada; extremos de classe `elementalist` / `controller`, e elemento `gravity` / `electricity`.
- Fusões: 66 pares de classes e 66 elementais; exposições individuais ficam perto de 1.012–1.014, insuficientes para fechar diagnóstico competitivo por combinação.
- Equipamento/progressão: 28 estratos com 3,552–3,600 jogos cada; faixa de Azul 40.0%–48.5%. Não identifica efeitos causais sem desenho pareado e controlado.
- Pares de estilos direcionados: 144; 68 ficaram abaixo de 40% de vitórias Azul e 37 acima de 60%, mais um sinal para auditar interação de matchup/orientação.
- Anomalias registradas: 41, incluindo 1 alerta(s) de vantagem de lado e extremos de classe/elemento/fusão.

## Conclusão e próximo passo

O resultado confirma um viés agregado de lado vermelho e grande dispersão por estilo. A interpretação do runner é “AI self-play diagnostic only”; intervalos de Wilson não provam equilíbrio contra jogadores. Seguir a recomendação do runner: ampliar amostras independentes por estilo/classe/elemento/fusão, revisar pares e orientação, investigar o alerta de lado e só então formular calibração controlada, seguida de benchmark completo versionado. Não há gate de combate aprovado por concluir 100k execuções.

Resumo auditável curado: `.agent/evidence/ai-combat-benchmark-100k-v1.json`.

### Validade da versão amostrada

O manifesto preserva os hashes exatos da arena e dos dados usados na execução. Depois da coleta, `scripts/arena.gd` mudou para limitar e ajustar dificuldade somente no modo minigame de sobrevivência. Essa unidade não altera intencionalmente o combate normal, mas o hash global do motor mudou; qualquer benchmark futuro deverá ser uma nova versão amostral com manifesto novo, sem misturar lotes desta execução.
