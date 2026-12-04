# Checkpoint 0038 — perfil de criatura no orçamento parcial

Data: 2026-12-04

## Unidade

`arena.creature_profile_capacity_v1` adiciona normalização experimental dos quatro atributos de combate do roster: `base_damage`, `special_damage`, `speed` e `reach`. Ratings são escalados pelos limites do conteúdo, ajustados por bounded water-filling a soma 12 (1–5) e reconvertidos ao domínio físico. Runner AI-only ativa a flag antes de carregar a arena. A assinatura de estado inclui ambos os orçamentos e os perfis de combate azul/vermelho. Cliente normal não ativa a regra.

## Evidência

- `class_mechanics_smoke.gd`: soma exata de 12, valores dentro das faixas e determinismo para cada espécie.
- `tools/validate_content.py`: confirma faixas iguais aos extremos atuais do roster.
- `make test`: PASS, Godot 4.6.1, doze smokes e validadores de assets/conteúdo.
- `make benchmark-styles` executado duas vezes: 432/432 partidas completas, zero timeout, JSON byte-idêntico, SHA-256 `171aa3640f091bff2e855ce4040da73754b8e635f774c5b9afea7ce59df24cfa`.
- Resultado diagnóstico: duelos 179 vitórias vermelhas/109 azuis; equipes 95/49; 41/144 espelhos de duelo divergentes; suporte 179 ações e 2.031,802103 HP curados.

## Critérios atendidos

- Orçamento explícito e perfil realmente aplicado no AI lab.
- Regras/parâmetros cobertos pelo hash.
- Smoke e validador reproduzíveis cobrem conservação, limites e origem dos dados.
- Matriz completa repetida e suíte ampla passou.

## Limites pendentes

A capacidade total requerida por `PROJECT_SPEC.md` ainda não existe: faltam HP configurável, energia, recuperação, DPS/combo, invulnerabilidade, cura e custos para passivos/sinergias. O algoritmo não está num modo competitivo do cliente e não fornece loadouts emprestados. A matriz permanece muito abaixo de 100.000 combates e revela viés vermelho; nenhum gate de equilíbrio/normalização completa foi aprovado.

## Próxima unidade

Modelar as demais capacidades e custos declarados na especificação, propor sua aplicação funcional em modo competitivo, ampliar a amostragem estratificada e investigar a assimetria persistente.
