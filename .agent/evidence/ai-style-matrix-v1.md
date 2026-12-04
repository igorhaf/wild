# Laboratório AI-only com fusões e projéteis v5

Data: 2026-12-04
Implementação: `85b133f`
Relatório: `ai-style-matrix-v1.json`
SHA-256: `38d73471bfd00f722dbff63920b2d7d4ec96d3c41bb3630a90ce3f56ea3d4fe1`

## Carga verificada

A matriz headless fixa em 60 Hz cobre 12 estilos, seis pares de criaturas e ambos os lados com loadouts base e fundidos: **288/288 combates completos, sem timeout**. Mantém a cobertura de 66 fusões de classe e 66 elementais por amostragem cíclica. Duas execuções do benchmark geraram JSON byte-idêntico.

O estilo `long_range` agora dispara projéteis simulados na arena real: trajetória com velocidade fixa, colisão de lane 2D, dano/efeito elemental, cooldown, visualização, assinatura de hash e telemetria de disparos/acertos. No recorte de 24 combates, registrou 419 disparos e 411 acertos (98,1%). Isso é um alerta exploratório de baixa amostra, não comprovação de taxa realista nem motivo suficiente para alterar valores.

## Resultado atual

- Espelhos laterais: 115/144 invariantes, 29 divergentes.
- Partidas não resolvidas: 0.
- Detector: 26 resumos de loadout com intervalo marginal de Wilson não corrigido excluindo 50%.
- Long range: duração média 19,59 s, dano médio 213,58 por combate e 98,1% acertos/disparo no recorte acima.
- Todos os números dependem do elenco e de bots; não representam equilíbrio entre jogadores humanos.

As amostras fundidas continuam n=4–6; os intervalos não têm correção por múltiplas comparações. Não realizar tuning nem aprovar gate com estas amostras.

## Testes

- `ai_only_smoke`: azul e vermelho lançam projéteis que colidem; repetição de longa distância gera os mesmos comandos/hash; fast mode preserva telemetria e hash.
- `make test`: PASS — import Godot, onze smokes de gameplay, validadores de ativos/proveniência e conteúdo.
- `make benchmark-styles`: duas execuções idênticas, SHA-256 acima; 288 combates completos.

## Limites e próxima unidade

O laboratório ainda não inclui composições de equipe ou nível de criatura. A política `support` ainda não recebe estado de aliados nem altera suas decisões por necessidade de cura/proteção; o projétil está ligado ao agente `long_range` no modo AI-only. As 100.000 simulações obrigatórias ainda não foram executadas. Continuam as 29 divergências laterais, e a taxa de acerto observada exige contrajogo e amostras maiores.

Próximo: implementar contexto real de equipe e suporte (incluindo cura/proteção de aliados), representar progressão nos cenários sem crescimento competitivo ilimitado, investigar divergências/alta taxa de acerto e escalar o workload para pelo menos 100.000 combates reproduzíveis. Nenhum gate de equilíbrio foi aprovado.
