# Checkpoint 0032 — alvo ativo na IA de equipe

Data: 2026-12-04

## Unidade

`arena.ai_team_nearest_target_v1`: remover a decisão vermelha fixa no primário quando companheiros estão ativos e medir o impacto na matriz 2v2.

## Implementação e evidência

- Commit: `6429f73` (`fix(arena): target nearest active fighter in team AI`).
- O agente vermelho observa o oponente vivo mais próximo para posicionamento/decisão; em 1v1, usa o snapshot do tick como antes.
- Duas execuções da matriz v7 foram byte-idênticas: SHA-256 `ce891e76f7d6068f98750ae139d74a97e3f24f6fe823db74ccb33203164541c9`.
- 432/432 partidas completas, sem timeout; 144 2v2. Resultado 2v2: vermelho 95, azul 49; 43/72 espelhos trocaram o vencedor de lado.
- `make test`: PASS (Godot, onze smokes, validadores de assets/proveniência/conteúdo).

## Interpretação e limites

A versão anterior tinha 102 vitórias azuis e 42 vermelhas; mudar a seleção de alvo deslocou o viés para vermelho. Isto demonstra sensibilidade à regra de alvo, não identifica causa raiz nem prova equilíbrio. 29/72 espelhos de equipe continuam vencidos pelo mesmo lado. Nenhum ajuste numérico ou gate de equilíbrio foi aprovado. Progressão estratificada e 100.000 combates continuam pendentes.

Próxima ação: coletar traces por tick para equipes, estratificar níveis sob limite competitivo e ampliar contrajogo/amostra. Goal ativo; sem publicação/distribuição.
