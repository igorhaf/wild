# Economia inicial de energia v1

Data: 2026-12-04

## Regra

Element Burst custa 30 energia, regenera 5 por segundo e usa máximo de 100. O custo de uma fusão de classe escala pelo multiplicador de recurso já definido para aquele híbrido. Jogador e agente vermelho pagam no início da habilidade; sem saldo suficiente, o especial não começa. Energia do vermelho só regenera em AI-only. A HUD mostra o saldo e informa `NEED ENERGY`. Saldo, limites de tuning e custos entram no hash; gasto dos especiais fica em telemetria dos dois lados.

## Evidência

- `class_mechanics_smoke.gd`: pagamento azul e vermelho, recusa com saldo insuficiente, regeneração e teto passaram.
- `tools/validate_content.py`: valida máximo, custo e taxa de regeneração.
- `make test`: PASS, import Godot, doze smokes de gameplay, validação de assets/proveniência e conteúdo.
- `make benchmark-styles` repetido após o runtime final: 432/432 completas, zero timeout, JSON byte-idêntico SHA-256 `e379509a7190ced9cf2d77d27b902d5e33ce3c765943e128bf7a23e5b55f5e91`.

## Limite

Na matriz, o sistema registrou 735 usos de especial; os vencedores permaneceram iguais à amostra anterior, então o impacto competitivo deste valor ainda não foi demonstrado. Parâmetros iniciais, sem teste humano ou calibração competitiva. Energia não integra o orçamento total da capacidade competitiva; o modo competitivo do cliente e a capacidade integral seguem pendentes. A taxa menor não mudou os vencedores desta amostra AI; nenhuma aprovação de equilíbrio.
