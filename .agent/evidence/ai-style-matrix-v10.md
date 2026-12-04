# Matriz AI-only com orçamento parcial de classe v10

Data: 2026-12-04
Relatório: `ai-style-matrix-v1.json`
SHA-256: `9ec17d755b0945055e6e12dbe9ecdcba7a8b1320cd8eb870753dd9f5428b54dc`

## Orçamento aplicado no laboratório

O runner aplica projeção determinística `bounded_water_filling` aos atributos `attack`, `defense`, `mobility`, `control` e `support`: soma exata de 15 pontos, rating mínimo 1 e máximo 5. O mesmo caminho normaliza classes-base, fusões e provedores de suporte. A regra e o limite entram no hash do estado. Smoke e validator verificam soma, limites e esquema.

Este orçamento é parcial. Não normaliza HP/perfil de espécie, energia (que ainda não existe), força/dano base, alcance, recuperação, potencial de combo, invulnerabilidade, passivos, sinergias ou custo total de poderes. Não está ligado a um modo competitivo do cliente nem às regras públicas do torneio.

## Amostra e resultado diagnóstico

Matriz a 60 Hz com 12 estilos: 288 duelos base/fundidos e 144 lutas 2v2, total **432/432 concluídas e zero timeout**. Inclui 66 fusões de classe e 66 elementais.

- Duelo: 168 vitórias vermelhas / 120 azuis; 112/144 pares laterais invariantes, 32 divergentes.
- Equipe: 91 vitórias vermelhas / 53 azuis; 48/72 espelhos mudaram o lado vencedor.
- Suporte: 177 ações e 2.046,621754 HP curados.
- Long range nas 24 lutas amostradas: 419/432 projéteis acertaram (96,99%).
- Detector: 26 intervalos marginais de classe fora de 50%; 32 divergências laterais. Amostras pequenas, bots e um orçamento incompleto não demonstram equilíbrio humano.

Duas execuções, antes/depois do cache de normalização, produziram JSON byte-idêntico e SHA-256 igual. O cache não alterou resultados. A vantagem vermelha permanece forte; nenhum ajuste foi feito para forçar paridade.

## Verificação e limites

`make benchmark-styles` repetido: 432/432, saída idêntica. `make test`: PASS — import Godot, 12 smokes de gameplay, validação de assets/proveniência e conteúdo. Nenhum gate de normalização total, equilíbrio, multiplayer ou distribuição aprovado.

O relatório de efeitos de classe sem orçamento foi preservado em `ai-style-matrix-v9.md/json`; a versão pré-efeitos permanece em `ai-style-matrix-v8.md`.
