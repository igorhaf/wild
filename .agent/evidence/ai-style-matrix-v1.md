# Laboratório AI-only com fusões, projéteis e equipes v7

Data: 2026-12-04
Implementação da seleção de alvo: `6429f73`
Relatório: `ai-style-matrix-v1.json`
SHA-256: `ce891e76f7d6068f98750ae139d74a97e3f24f6fe823db74ccb33203164541c9`

## Carga verificada

Matriz determinística em 60 Hz com 12 estilos. Duelos 1v1 com loadouts base e fundidos: 288 combates. Equipes AI-only 2v2 com suporte autônomo: 144 combates, organizados em 12 estilos × seis pares de criaturas × duas orientações. Total **432/432 completos, sem timeout**. A carga de equipe cobre 12 classes e 12 elementos. Duas execuções completas produziram JSON byte-idêntico.

O líder vermelho agora decide em relação ao oponente ativo mais próximo, como o líder azul, preservando o snapshot de tick-start quando o alvo é o oponente primário 1v1. Isso evita limitar a decisão de alvo à criatura primária quando há companheiros ativos.

## Resultado e alertas

- Duelos: 115/144 pares espelhados invariantes; 29 divergentes.
- Equipes: 43/72 vencedores mudaram de lado entre cada par espelhado; 29/72 continuaram favorecendo o mesmo lado.
- Vitórias 2v2: azul 49, vermelho 95 — forte vantagem vermelha, ainda sem causa isolada.
- Telemetria 2v2: 171 ações de suporte; 2.036,148705 HP curados.
- Partidas não resolvidas no total: 0.
- Cobertura cíclica de fusões dos duelos: 66/66 fusões de classe e 66/66 elementais.
- Projéteis long range no recorte anterior n=24: 419 disparos/411 acertos (98,1%); precisa de contrajogo e amostra maior.

O benchmark anterior, que mantinha a decisão vermelha concentrada no primário, registrou 102 vitórias azuis/42 vermelhas. A alteração de alvo deslocou o viés para 49/95. Essa sensibilidade reforça a necessidade de trace e investigação de regras por ator; não é um ajuste de balanceamento nem prova de equilíbrio. Nenhum gate foi aprovado.

## Testes

- `make benchmark-styles` repetido: 432/432 partidas completas, 0 timeout; saída JSON SHA-256 acima.
- `make test`: PASS — importação Godot, onze smokes de gameplay, validadores de ativos/proveniência e conteúdo.
- Relatório integral: `.agent/evidence/ai-style-matrix-v1.json`.

## Próxima unidade

Investigar a assimetria de alvo/ação 2v2 usando traces por tick; estratificar nível/XP sob um teto explícito para estatísticas competitivas; ampliar contrajogo e amostras de projéteis; escalar o laboratório determinístico a pelo menos 100.000 combates. Modos casual/competitivo/livre e demais critérios obrigatórios continuam pendentes.
