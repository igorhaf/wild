# Recuperação e potencial de combo no perfil de capacidade v1

Data: 2026-12-04

## Modelo e aplicação

O orçamento de perfil de criatura passou de cinco para sete atributos, 21 pontos (rating 1–5): vida, dano base, dano especial, velocidade, alcance, recuperação e potencial de combo. Recuperação mede `attack_profile.duration - windup - impact`; configuração marca lower-is-better e a saída ajusta a duração real do ataque preservando startup e impacto. Potencial de combo usa `sum(combo_profile.damage_scaling) * (1 + chain_window)`; a saída ajusta as escalas dos hits 2+ sem alterar o primeiro. Ambos alimentam os campos usados pelo combate no runner AI-only.

## Evidência

- `class_mechanics_smoke`: soma exata, limites e projeção determinística, mais asserts de alteração real em duração e escala de hits posteriores.
- `validate_content.py`: limites da recuperação e combo coincidem com medidas derivadas do roster; direção lower-is-better validada.
- `make test`: PASS (doze smokes, validadores de assets/proveniência e conteúdo).
- Duas `make benchmark-styles`: 432/432 completas, zero timeout, JSON byte-idêntico, SHA-256 `1b83db4c868601083653c4858c5e562f71d663cca08748da2b469549e3597c97`.
- Resultado diagnóstico: duelos vermelho 171–117; equipe vermelho 90–54; 39/144 espelhos divergiram.

## Limites

A regra ainda é um pool separado de classe, e energia fica fora dos pontos. DPS, invulnerabilidade, cura, sinergias, passivos e custo total de efeitos continuam pendentes. Não há modo competitivo de cliente nem aprovação de equilíbrio.
