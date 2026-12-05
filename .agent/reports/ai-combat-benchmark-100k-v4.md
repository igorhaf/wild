# Benchmark de combate IA — v4 (100k)

## Resultado e integridade

- Manifesto: `.agent/evidence/ai-combat-benchmark-100k-v4-progress.json` (`complete`).
- 100,224/100,000 partidas completas; 232 batches de 432; seeds 2026–2257 sem lacunas.
- 0 timeouts; duelos 66,816; combates de equipe 33,408.
- Execução Godot acumulada registrada nos batches: 14,755.625s (4.10h); média 63.602s/batch, faixa 59.472–68.000s. Não inclui espera entre processos.
- Lado: Blue 50,229 (50.12%, IC95% 49.81%–50.43%); Red 49,995 (49.88%). Média 9.68s por partida e 134.25 de dano combinado.
- SHA-256 agregado dos 232 batches preservados no manifesto; seed final 2257 reproduzido em `.agent/evidence/ai-style-matrix-replay-seed-2257.json` com SHA-256 `3d3263fad4428a42c0de667f7a4c3d96fd83496e09ea2b2170f9d92b7e3f0d9a` e 432/432 completos.
- Entradas congeladas verificadas contra o manifesto:

| Arquivo | SHA-256 | Verificação |
|---|---|---|
| `content/arena_roster.json` | `76242faa3c8148f0a2477d2cfc1f500d123031806b7f586a7310d33a0978238c` | PASS |
| `content/classes.json` | `79184803e73d92d4e219d1ad6b3353e1a519350c30f1f5b67fc246053d2d9d1a` | PASS |
| `content/combat_tuning.json` | `9569965d58fe49f75d01d7e6fbe9dd74f403dc4a92848931c83ab0730b750f12` | PASS |
| `content/competitive_loadout_sources.json` | `a54bbfb57bf24469513a0aedfc696dfddd0794c39f628604784d89b87b730fc8` | PASS |
| `content/elements.json` | `2632467cde0f1143281e733b466dbdfbaeecfa53155f30d63a9b8632f7be5d7a` | PASS |
| `content/fusions.generated.json` | `d115c51c31cfde9b8119b0256a672c8f719a70545fd5496cea3dc706c62f984a` | PASS |
| `scripts/arena.gd` | `467063f1c977927c5ba3d2ca406818e57f4430669faa91820fd038d3d5ae6c94` | PASS |
| `scripts/combat_agent.gd` | `78b855be47ed258e60a11697a7fadadb7e0c3df44feebc8351c77b7176574c51` | PASS |
| `scripts/competitive_capacity.gd` | `8f2d79a64af11a24c5c6efd818e2f4d59b6c16ad2a43a57f774f80f8d06c0192` | PASS |
| `tools/run_ai_combat_benchmark.py` | `8ce42def1e9ed0e62caf0128858ff3e8a308835ce0192b653f356910f92ba3f7` | PASS |
| `tools/run_ai_style_matrix.gd` | `eb56721abcbeb71571ead078901dbdb47a7a2cd43cfd15bf389318abebd7fa97` | PASS |

## Resultado por modo

| Modo | Partidas | Blue | Red | Duração média | Dano médio |
|---|---:|---:|---:|---:|---:|
| Duelo | 66,816 | 34,176 | 32,640 | 8.34s | 132.24 |
| Equipe 4x4 | 33,408 | 16,053 | 17,355 | 12.38s | 138.27 |

## Taxas marginais por classe

IC de Wilson 95% nominal; cada linha tem exposição igual no plano amostral.

| Classe | Exposições | Vitória | IC95% |
|---|---:|---:|---:|
| `elementalist` | 5,568 | 37.18% | 35.92%–38.45% |
| `assassin` | 5,568 | 43.75% | 42.45%–45.06% |
| `warrior` | 5,568 | 46.61% | 45.30%–47.92% |
| `shapeshifter` | 5,568 | 46.80% | 45.50%–48.12% |
| `sharpshooter` | 5,568 | 47.11% | 45.80%–48.42% |
| `guardian` | 5,568 | 47.14% | 45.84%–48.46% |
| `berserker` | 5,568 | 52.86% | 51.54%–54.16% |
| `mystic` | 5,568 | 52.89% | 51.58%–54.20% |
| `healer` | 5,568 | 53.20% | 51.88%–54.50% |
| `summoner` | 5,568 | 53.39% | 52.08%–54.70% |
| `illusionist` | 5,568 | 56.25% | 54.94%–57.55% |
| `controller` | 5,568 | 62.82% | 61.55%–64.08% |

## Taxas marginais por elemento

| Elemento | Exposições | Vitória | IC95% |
|---|---:|---:|---:|
| `gravity` | 5,568 | 41.40% | 40.11%–42.70% |
| `nature` | 5,568 | 42.40% | 41.11%–43.71% |
| `spirit` | 5,568 | 43.53% | 42.24%–44.84% |
| `wind` | 5,568 | 44.09% | 42.79%–45.40% |
| `water` | 5,568 | 44.95% | 43.65%–46.26% |
| `light` | 5,568 | 49.59% | 48.27%–50.90% |
| `fire` | 5,568 | 50.41% | 49.10%–51.73% |
| `shadow` | 5,568 | 55.05% | 53.74%–56.35% |
| `metal` | 5,568 | 55.91% | 54.60%–57.21% |
| `ice` | 5,568 | 56.47% | 55.16%–57.76% |
| `earth` | 5,568 | 57.60% | 56.29%–58.89% |
| `electricity` | 5,568 | 58.60% | 57.30%–59.89% |

## Estilos de IA

| Estilo | Exposições | Vitória | IC95% |
|---|---:|---:|---:|
| `support` | 16,704 | 11.63% | 11.15%–12.12% |
| `control` | 16,704 | 23.29% | 22.66%–23.94% |
| `adaptive` | 16,704 | 35.66% | 34.94%–36.39% |
| `long_range` | 16,704 | 44.89% | 44.14%–45.65% |
| `opportunistic` | 16,704 | 48.80% | 48.04%–49.55% |
| `combo_specialist` | 16,704 | 50.63% | 49.88%–51.39% |
| `technical` | 16,704 | 51.12% | 50.36%–51.88% |
| `beginner` | 16,704 | 60.81% | 60.06%–61.54% |
| `defensive` | 16,704 | 62.10% | 61.36%–62.83% |
| `melee` | 16,704 | 64.91% | 64.18%–65.63% |
| `random_controlled` | 16,704 | 71.77% | 71.09%–72.45% |
| `aggressive` | 16,704 | 74.39% | 73.72%–75.05% |

## Fusões fora da faixa inicial de 45–55%

A regra do coletor sinaliza quando todo o IC nominal está fora da faixa; isto identifica alvos de investigação, não um veredito de balanceamento.

| Dimensão | Identificador | Exposições | Vitória | IC95% |
|---|---|---:|---:|---:|
| class fusion | `assassin__sharpshooter` | 1,012 | 37.55% | 34.62%–40.57% |
| class fusion | `healer__sharpshooter` | 1,012 | 37.75% | 34.81%–40.77% |
| class fusion | `elementalist__sharpshooter` | 1,014 | 38.95% | 36.00%–41.99% |
| class fusion | `elementalist__healer` | 1,012 | 39.13% | 36.17%–42.17% |
| class fusion | `assassin__berserker` | 1,012 | 39.33% | 36.36%–42.37% |
| class fusion | `sharpshooter__summoner` | 1,012 | 39.53% | 36.56%–42.57% |
| class fusion | `berserker__healer` | 1,012 | 39.92% | 36.95%–42.97% |
| class fusion | `guardian__mystic` | 1,012 | 60.08% | 57.03%–63.05% |
| class fusion | `assassin__elementalist` | 1,012 | 60.47% | 57.43%–63.44% |
| class fusion | `berserker__sharpshooter` | 1,012 | 60.67% | 57.63%–63.64% |
| class fusion | `controller__shapeshifter` | 1,012 | 60.87% | 57.83%–63.83% |
| class fusion | `mystic__warrior` | 1,014 | 61.05% | 58.01%–64.00% |
| class fusion | `berserker__guardian` | 1,012 | 62.25% | 59.23%–65.19% |
| class fusion | `illusionist__sharpshooter` | 1,012 | 62.45% | 59.43%–65.38% |
| element fusion | `light__water` | 1,012 | 37.55% | 34.62%–40.57% |
| element fusion | `light__spirit` | 1,012 | 37.75% | 34.81%–40.77% |
| element fusion | `gravity__light` | 1,014 | 38.95% | 36.00%–41.99% |
| element fusion | `ice__wind` | 1,012 | 39.13% | 36.17%–42.17% |
| element fusion | `fire__water` | 1,012 | 39.33% | 36.36%–42.37% |
| element fusion | `ice__water` | 1,012 | 39.53% | 36.56%–42.57% |
| element fusion | `ice__light` | 1,012 | 39.92% | 36.95%–42.97% |
| element fusion | `fire__shadow` | 1,012 | 60.08% | 57.03%–63.05% |
| element fusion | `electricity__shadow` | 1,012 | 60.47% | 57.43%–63.44% |
| element fusion | `shadow__wind` | 1,012 | 60.67% | 57.63%–63.64% |
| element fusion | `metal__spirit` | 1,012 | 60.87% | 57.83%–63.83% |
| element fusion | `earth__ice` | 1,014 | 61.05% | 58.01%–64.00% |
| element fusion | `earth__wind` | 1,012 | 62.25% | 59.23%–65.19% |
| element fusion | `electricity__metal` | 1,012 | 62.45% | 59.43%–65.38% |

## Equipamento e progressão

Taxa de vitória do lado Blue dentro de cada estrato, com Wilson 95%; estratos têm tamanhos próximos, mas não idênticos.

| Equipamento / progressão | Partidas | Blue | IC95% |
|---|---:|---:|---:|
| `deepwater_pearl|adept` | 3,600 | 46.97% | 45.35%–48.60% |
| `deepwater_pearl|elder` | 3,558 | 52.75% | 51.11%–54.39% |
| `deepwater_pearl|sprout` | 3,564 | 50.56% | 48.92%–52.20% |
| `deepwater_pearl|trail` | 3,600 | 49.61% | 47.98%–51.24% |
| `ember_seed|adept` | 3,594 | 49.67% | 48.03%–51.30% |
| `ember_seed|elder` | 3,552 | 47.83% | 46.19%–49.48% |
| `ember_seed|sprout` | 3,570 | 52.86% | 51.22%–54.49% |
| `ember_seed|trail` | 3,600 | 49.39% | 47.76%–51.02% |
| `gale_thread|adept` | 3,588 | 49.69% | 48.06%–51.33% |
| `gale_thread|elder` | 3,552 | 50.70% | 49.06%–52.35% |
| `gale_thread|sprout` | 3,576 | 47.57% | 45.93%–49.21% |
| `gale_thread|trail` | 3,600 | 52.64% | 51.01%–54.27% |
| `moon_shell|adept` | 3,582 | 52.65% | 51.02%–54.28% |
| `moon_shell|elder` | 3,552 | 49.69% | 48.05%–51.33% |
| `moon_shell|sprout` | 3,582 | 49.80% | 48.17%–51.44% |
| `moon_shell|trail` | 3,600 | 47.61% | 45.98%–49.24% |
| `moss_sigil|adept` | 3,576 | 47.93% | 46.30%–49.57% |
| `moss_sigil|elder` | 3,552 | 52.79% | 51.14%–54.43% |
| `moss_sigil|sprout` | 3,588 | 49.67% | 48.03%–51.30% |
| `moss_sigil|trail` | 3,600 | 50.69% | 49.06%–52.33% |
| `none|adept` | 3,600 | 53.14% | 51.51%–54.76% |
| `none|elder` | 3,564 | 49.58% | 47.94%–51.22% |
| `none|sprout` | 3,558 | 50.22% | 48.58%–51.87% |
| `none|trail` | 3,600 | 47.64% | 46.01%–49.27% |
| `quartz_heart|adept` | 3,570 | 50.00% | 48.36%–51.64% |
| `quartz_heart|elder` | 3,552 | 47.97% | 46.33%–49.62% |
| `quartz_heart|sprout` | 3,594 | 53.28% | 51.65%–54.91% |
| `quartz_heart|trail` | 3,600 | 50.36% | 48.73%–51.99% |

## Pares de estilo com maior desvio de Blue

Os pares são orientados: `estilo Blue|estilo Red`; incluem pareamentos em ambos os modos e não isolam habilidade contra humanos.

| Par | Partidas | Blue | IC95% |
|---|---:|---:|---:|
| `support|random_controlled` | 705 | 0.00% | 0.00%–0.54% |
| `support|melee` | 687 | 0.00% | 0.00%–0.56% |
| `support|defensive` | 705 | 0.00% | 0.00%–0.54% |
| `support|combo_specialist` | 690 | 0.00% | 0.00%–0.55% |
| `support|beginner` | 696 | 0.00% | 0.00%–0.55% |
| `support|aggressive` | 708 | 0.00% | 0.00%–0.54% |
| `random_controlled|support` | 705 | 100.00% | 99.46%–100.00% |
| `random_controlled|control` | 702 | 100.00% | 99.46%–100.00% |
| `melee|support` | 687 | 100.00% | 99.44%–100.00% |
| `melee|control` | 690 | 100.00% | 99.45%–100.00% |
| `melee|adaptive` | 705 | 100.00% | 99.46%–100.00% |
| `defensive|support` | 705 | 100.00% | 99.46%–100.00% |

## Anomalias sinalizadas

| Regra | Casos |
|---|---:|
| `class_fusion_outside_initial_target` | 14 |
| `class_outside_initial_target` | 2 |
| `element_fusion_outside_initial_target` | 14 |
| `element_outside_initial_target` | 6 |

### Revisão e próximos passos

- O resultado agregado por lado está próximo de 50/50; o IC global inclui 50%, portanto não aponta vantagem global detectável nesta amostra.
- Classes: elementalist 37.18% (IC95% 35.92–38.45) e controller 62.82% (61.55–64.08). Elementos incluem gravity 41.40% (40.11–42.70) e electricity 58.60% (57.30–59.89). São desvios grandes e consistentes para análise causal.
- Há 14 de 66 fusões de classe e 14 de 66 fusões elementais sinalizadas; a próxima etapa deve decompor combinações classe×elemento, lado, estilo, equipamento e espécie antes de alterar coeficientes.
- Estilos têm amplitudes fortes (support 11.63%, aggressive 74.39%); isso mede o agente em pareamentos com outros estilos e não o poder intrínseco da criatura. Revisar os 144 pares de estilo e sua sensibilidade à composição.
- O modo equipe mostra assimetria Blue/Red (16,053/17,355); requer análise por pareamento e orientação de spawn, embora a diferença marginal de modo não seja por si só causa identificada.
- Não houve timeout na coleta final. O campo legado `failed_seed=2212`/`failure_tail` conserva um erro transitório de carregamento PNG; o seed 2212 tem batch completo no manifesto. A execução continuou e terminou no alvo. O erro preservado é histórico, não um resultado contado como partida.
- O seed 2257 foi repetido com SHA-256 idêntico ao batch oficial, comprovando a reprodução desse batch. Isso não substitui uma repetição independente de 100k seeds.
- Intervalos são Wilson nominais por exposição e não ajustam dependência entre combates pareados, múltiplas comparações ou seleção de anomalias. Self-play diagnóstico não mede equilíbrio contra humanos.
- Recomendação: investigar a instrumentação e as causas de desempenho de classes/elementos/estilos e a orientação em equipe; criar hipótese, alterar em uma unidade controlada e repetir benchmark com nova versão/hash antes de aprovar GATE-07.

## Limites de aceitação

Este benchmark fecha apenas a unidade de coleta/relato de 100k para as fontes hashadas acima. Não aprova GATE-07, equilíbrio competitivo, paridade humana, completude de arena, nem critérios globais de Anima Wilds 1.0.
