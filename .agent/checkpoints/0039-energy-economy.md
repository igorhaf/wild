# Checkpoint 0039 — economia inicial de energia

Data: 2026-12-04

## Unidade

`arena.energy_economy_v1` implementa custo, regeneração, teto e leitura visual de energia para Element Burst. Configuração: 100 máximo, 5/s regeneração, 30 custo-base; fusões de classe multiplicam o custo. Azul e vermelho AI-only pagam ao iniciar, gasto é telemetrado e saldo/regras são hasheados. O agente considera energia ao decidir pelo especial.

## Critérios e evidências

- Insuficiência impede início sem cobrança; custo cobrado uma vez no começo.
- Smoke cobre pagamentos, recusa, taxa de regeneração e teto.
- Validador checa limites finitos/positivos no JSON.
- `make test`: PASS (doze smokes, assets/proveniência e conteúdo).
- `make benchmark-styles` duas vezes: 432/432 partidas, zero timeout, JSON idêntico SHA-256 `e379509a7190ced9cf2d77d27b902d5e33ce3c765943e128bf7a23e5b55f5e91`.

## Limites

Parâmetros não calibrados por humanos. Matriz reteve 179–109 para vermelho em duelos e 95–49 em 2v2, sem mudança de placar frente à matriz anterior. Energia runtime não entra ainda no orçamento total de capacidades; não há modo competitivo de cliente, normalização integral ou gate de equilíbrio aprovado.

## Próxima etapa

Integrar energia como dimensão explícita do orçamento de capacidade e avançar nos custos para recuperação, DPS/combo, invulnerabilidade, cura, passivos e sinergias; ampliar laboratório e modos competitivos conforme `PROJECT_SPEC.md`.
