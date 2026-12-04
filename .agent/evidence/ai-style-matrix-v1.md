# Laboratório AI-only com fusões, projéteis e equipes v6

Data: 2026-12-04
Implementação: `3149946`
Relatório: `ai-style-matrix-v1.json`
SHA-256: `f88a71646b4837993a617ed9317514f562884887ad23aba9e2e1f87d3e55b76c`

## Carga verificada

Matriz determinística em 60 Hz para 12 estilos e seis pares do elenco-base. Os duelos 1v1 com loadouts-base/fundidos representam 288 partidas; a nova matriz adiciona 144 combates AI-only 2v2 com companheiros autônomos de suporte: 72 combinações estilo/par, cada uma jogada nos dois lados. Total **432/432 partidas completas, sem timeout**. As 12 classes e os 12 elementos aparecem na carga de equipe. Duas execuções completas geraram JSON byte-idêntico.

A simulação em equipe executa os agentes de combate nos líderes e a política `support` para companheiros. Cura, limpeza de queimadura/lentidão, armadura, cooldown e estado determinístico do suporte são parte do combate. Nos 144 combates, a telemetria agregou 218 ações de suporte e 2.620,661884 HP curados.

## Resultado e alertas

- Duelos: 114/144 pares espelhados invariantes; 30 divergentes.
- Composições de equipe espelhadas: 42/72 trocaram vencedor junto com os lados; 30/72 mantiveram o mesmo lado vencedor.
- Vitórias agregadas 2v2: azul 102, vermelho 42. A vantagem é uma anomalia clara a investigar.
- Partidas não resolvidas no total: 0.
- Cobertura cíclica de fusões dos duelos: 66/66 de classe e 66/66 elemental.
- `long_range` no recorte anterior n=24: 419 disparos e 411 acertos (98,1%); amostra exploratória, sem evidência de contrajogo suficiente.

Os resultados vêm de bots, poucas combinações de equipe e loadouts sem estratificação de nível. Eles não demonstram equilíbrio entre jogadores, classes, progressão nem qualidade de suporte em todas as configurações. Não foram feitos ajustes para forçar simetria e nenhum gate foi aprovado.

## Testes

- `make benchmark-styles` duas vezes: 432/432 concluídas, 0 timeout; hash SHA-256 acima.
- `make test`: PASS — importação Godot, onze smokes de gameplay, validadores de ativos/proveniência e conteúdo.
- Relatório integral reproduzível: `.agent/evidence/ai-style-matrix-v1.json`.

## Limites e próxima unidade

A matriz ainda está muito abaixo das 100.000 partidas exigidas e não modela níveis/XP em progressão estratificada. A discrepância 102–42 em 2v2, 30/72 espelhos de equipe e 30/144 espelhos em duelo requer trace e análise; não ajustar equilíbrio a partir de amostra pequena. Próximo: estratificar progressão/nível com teto competitivo explícito, diagnosticar assimetria e sinais de projétil, então escalar workload determinístico rumo às 100.000 partidas. Casual/competitivo/livre e os outros requisitos obrigatórios continuam pendentes.
