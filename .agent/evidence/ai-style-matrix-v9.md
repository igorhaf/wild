# Laboratório de combate com atributos de classe ativos v9

Data: 2026-12-04
Relatório: `ai-style-matrix-v1.json`
SHA-256: `51d0b16e8d81bcda8bfdd97ed6af8f882a7457051d41abb745e586b11f0fcb76`

## Escopo medido

Matriz fixa a 60 Hz com 12 estilos de agente. Inclui 288 duelos com loadouts-base/fundidos e 144 partidas 2v2 com suporte: 432/432 partidas concluídas, zero timeout. As 66 fusões de classe e as 66 elementais continuam cobertas.

## Mudança de atributos

Os cinco atributos da classe agora têm efeitos no combate: ataque modifica dano; mobilidade modifica velocidade; defesa modifica dano recebido; controle modifica a duração de estados; suporte modifica cura. Os três últimos usam coeficientes versionados em `content/combat_tuning.json`, relativos ao rating neutro 3 e limitados a 0,8–1,2. Smoke verifica coeficientes, mitigação em dano real, controle de estado e cura real de equipe.

## Resultado diagnóstico

- Duelos: 168 vitórias vermelhas / 120 azuis em 288 partidas; 112/144 pares laterais invariantes e 32 divergentes.
- Equipes: 92 vitórias vermelhas / 52 azuis em 144 partidas; 48/72 pares espelhados mudaram o lado vencedor.
- Equipes registraram 175 ações de suporte e 2.060,366108 HP curados.
- Long range: 419 acertos em 432 disparos nas 24 lutas amostradas (96,99%). A amostra continua pequena para tuning.
- Detector reportou 26 intervalos marginais de classe fora de 50% e 32 divergências laterais. Os intervalos não corrigem a baixa cobertura humana nem provam equilíbrio.

Dano, controle e cura agora variam conforme atributos de classe, mas o viés vermelho permanece forte nos duelos e equipes. Os coeficientes são protótipos a revisar com carga maior; não aprovei balanceamento nem normalização competitiva.

## Reprodutibilidade e gates

Duas execuções de `make benchmark-styles` produziram JSON byte-idêntico com o SHA-256 acima. `make test` passou: import Godot, 12 smokes de gameplay, validação de assets/proveniência e validação de conteúdo. Nenhum gate final de equilíbrio ou orçamento competitivo foi aprovado.

100.000 lutas, progressão/equipamento sob orçamento, explicação do viés vermelho, teste com jogadores humanos e demais gates da especificação permanecem pendentes. Arquivo anterior preservado como `ai-style-matrix-v8.md`.
