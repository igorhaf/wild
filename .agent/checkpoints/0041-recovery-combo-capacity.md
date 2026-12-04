# Checkpoint 0041 — recuperação e combo no orçamento de criatura

Data: 2026-12-04

## Unidade

`arena.creature_recovery_combo_capacity_v1` amplia o perfil para sete dimensões e orçamento de 21 pontos. Recuperação é calculada de duração menos startup/impacto, com menor sendo melhor; a projeção ajusta o `duration` efetivamente consumido pelo runtime. Potencial de combo deriva de dano acumulado dos hits e janela; a projeção aplica a alteração aos hits posteriores, mantendo o hit inicial. Water-filling comum mantém ratings entre 1–5 e conserva a soma.

## Critérios/evidência

- `validate_content.py`: PASS, ranges das duas capacidades derivados e validados contra os quatro perfis do roster.
- `class_mechanics_smoke`: PASS, soma/limites/determinismo, alteração real da duração e dos hits de combo.
- `make test`: PASS (import, doze smokes, validadores de asset/proveniência e conteúdo).
- Matriz repetida: 432/432 completas, zero timeout, JSON byte-idêntico SHA-256 `1b83db4c868601083653c4858c5e562f71d663cca08748da2b469549e3597c97`.
- Placar: duel vermelho 171–117; 2v2 vermelho 90–54; 39/144 espelhos divergiram.

## Limites

O orçamento de classe continua separado; energia é runtime mas fora do pool. DPS, invulnerabilidade, cura, sinergias e passivos/custos estão pendentes. Não existe modo competitivo normalizado no cliente, loadout emprestado, 100.000 partidas ou gate de equilíbrio aprovado.

## Próxima unidade

Completar o inventário das dimensões restantes e unificar classe, criatura, energia e efeitos em um orçamento total, com aplicação equivalente no modo competitivo.
