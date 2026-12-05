# Matriz de políticas táticas do RPG — v1

Data: 2026-12-05  
Unidade: `rpg.ai_policy_balance_matrix_v1`  
Relatório integral: `.agent/evidence/rpg-battle-balance-v4.json`

## Escopo e método

O benchmark usa três políticas determinísticas versionadas, nos tamanhos 1×1 a 4×4, nos campos `ember_cairn`, `floodplain` e `mosslight_grove`, com o roster atual de quatro espécies. `balanced_v1` conserva a heurística anterior de sinergia, cura e foco; `burst_v1` prioriza sinergias ofensivas e abates; `guardian_v1` prioriza suporte defensivo, proteção e cura mais tardia. Nenhuma política altera regras ou atributos.

Cada matriz de self-play contém formações representativas que distribuem espécies e posições. Formações espelhadas compartilham a mesma seed; composições idênticas recebem seeds de paridade oposta. Cada confronto cruzado usa as mesmas formações e seed nas duas orientações de lados e políticas. O relatório fixa as versões das regras, sinergias, ambientes, roster, perfis RPG e cada política.

## Resultado reproduzível

- 792 partidas concluídas; 0 timeout e 0 empate. Foram contabilizadas 50.113 ações, 2.947 nocautes, média de 63,3 ações, 17,4 rodadas e 3,72 nocautes por partida; duração observada de 6 a 84 rodadas.
- Vitória Azul por tamanho: 1×1 50,00%; 2×2 51,01%; 3×3 48,48%; 4×4 48,48%. Todos ficam dentro da triagem operacional 45–55%, neste calendário determinístico.
- Duas execuções integrais produziram SHA-256 idêntico: `85a33015a5a82dd759e59a1c03f1d8887b3954214b0227c2a2902d5c608d9b7a`.
- Taxa de vitória por exposição: `balanced_v1` 53,0%, `burst_v1` 49,4%, `guardian_v1` 47,5%. Duração média por partida: 60,5 / 39,2 / 90,1 ações; 16,3 / 12,3 / 23,5 rodadas; 3,84 / 3,89 / 3,44 nocautes. Isso evidencia comportamentos distintos, mas também diferenças relevantes de força e duração entre políticas.
- Nos confrontos cruzados (24 jogos por par sem ordem), `balanced_v1` venceu 22/24 contra `guardian_v1` e 18/24 contra `burst_v1`; `burst_v1` venceu 15/24 contra `guardian_v1`. Essas contagens pertencem somente ao calendário e à heurística atuais.

## Sinais de espécie e limites

Nas exposições agregadas por política, Amber Beetle manteve os maiores resultados (54,0–58,0%); Ember Fox variou de 44,9% a 51,5%; Moss Badger, de 47,3% a 53,1%; River Otter, de 43,8% a 50,0%. O padrão anterior, portanto, não se mantém uniformemente entre as três políticas. As poucas observações de espécie em cada pairing cruzado (6–12 por espécie nos tamanhos 1×1–3×3) também variam conforme o oponente. A matriz 4×4 inclui necessariamente todas as espécies nos dois lados e não separa efeitos de composição.

Não calibrar atributos com esta evidência. As políticas são três heurísticas fixas, não amostras de jogo humano ou de IA aleatória; o intervalo Wilson no JSON é explicitamente descritivo, não inferencial; e os confrontos cruzados são pequenos. O relatório fornece um diagnóstico anterior à calibração, não uma aprovação de balanceamento global nem do GATE-10.

## Verificação

- `rpg_battle_balance_smoke`: passou; valida as políticas, o calendário espelhado, estratos, resultados terminais e hash reproduzível.
- `rpg_battle_smoke`: passou; inclui paridade do hash final entre o modo normal e o modo rápido usado pelo benchmark.
- Benchmark integral executado duas vezes; zero timeout/empate e hashes iguais.
- `make test`: passou, incluindo import Godot, smokes de arena/RPG/minigames, validadores de assets/áudio/conteúdo e teste unitário do benchmark de combate.

GATE-10 permanece parcial. Próxima unidade: implementar outro critério de equilíbrio ou expandir a validação por amostragem antes de qualquer ajuste de perfil; manter `phase1.main_menu_full_access` e os demais gates pendentes no escopo do Goal.
