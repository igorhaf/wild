# Checkpoint — hit reactions animados das quatro espécies-base

- Data: 2026-12-05
- Tarefa: `arena.authored_hit_reactions_roster_v1`
- Objetivo: apresentar impacto e retorno à postura sem alterar regras ou hash de combate.

## Critérios e resultado

- Quatro spritesheets RGBA, grade horizontal 4×1, recoil não gráfico e anatomia própria: PASS.
- Sequência temporizada por relógio visual de apresentação e prioridade sobre ataque/especial: PASS.
- Player e rival selecionam sua própria tira; ao terminar, a animação anterior/idle volta: PASS.
- Smoke cobre quatro quadros por espécie e hash de simulação antes/depois: PASS.
- Validador confirma alpha, grade, proveniência e hashes; capturas OpenGL revistas: PASS.

## Arte integrada

| Espécie | Arquivo | SHA-256 | Captura |
|---|---|---|---|
| Ember Fox | `assets/art/animation_sources/ember-fox-hit-reaction-strip-v1.png` | `d23de97dea17c5ccdda5e6240655540c90363caca0e5bdd293537e65a4b8743f` | `.agent/evidence/arena-ember_fox-hit-reaction-1280x720.png` |
| Moss Badger | `assets/art/animation_sources/moss-badger-hit-reaction-strip-v1.png` | `dcf4bce4027ba7325060af0c239fad2104a274047ce4ed67b8d62bd19de54487` | `.agent/evidence/arena-moss_badger-hit-reaction-1280x720.png` |
| River Otter | `assets/art/animation_sources/river-otter-hit-reaction-strip-v1.png` | `58b7969a51749b67b6c8c563a25758c708343ef19ba2e301e841a5320e2ac1b5` | `.agent/evidence/arena-river_otter-hit-reaction-1280x720.png` |
| Amber Beetle | `assets/art/animation_sources/amber-beetle-hit-reaction-strip-v1.png` | `72dc6137b63c69add5570336a7c084b1f1f4cc65457d55b31fb1a764bc9eda2a` | `.agent/evidence/arena-amber_beetle-hit-reaction-1280x720.png` |

## Verificações reproduzíveis

- `make GODOT=/home/meada/.local/bin/godot arena-hit-reaction-visual-smoke` — PASS: quatro espécies/quadros, prioridade visual, restauração, rival e invariância de hash. Log `.agent/logs/arena-hit-reaction-visual-smoke.log`.
- `make GODOT=/home/meada/.local/bin/godot arena-special-visual-smoke` — PASS regressão dos especiais. Log `.agent/logs/arena-special-visual-smoke.log`.
- `tools/run-godot-check.sh .agent/logs/arena-attack-visual-smoke.log --headless --path . --script res://tests/arena_attack_visual_smoke.gd` via Godot 4.6.1 — PASS regressão dos ataques. Log `.agent/logs/arena-attack-visual-smoke.log`.
- `make GODOT=/home/meada/.local/bin/godot capture-hit-reaction-visuals` — PASS: quatro capturas OpenGL, revisadas individualmente. Avisos XIC/v-sync de Xvfb/Mesa não impediram capturas.
- `python3 tools/validate_assets.py` — PASS: 16 tiras, 16 runtime-integradas; 4 espécies-base, 2 evoluídos, 1 boss e catálogo de áudio existentes também validados.
- `git diff --check` — PASS.

## Interação com benchmark concorrente

O runner v4 congelou 11 hashes de entrada, avançou de 75.168 para 80.352/100.000 e terminou no seed 2212. O manifesto registra 186 lotes íntegros e zero timeouts. Esse seed gerou 432/432 partidas, mas o processo retornou erro ao carregar as novas referências PNG porque o import headless ainda não havia sido concluído. Isso é uma falha de ambiente/import, não lote aceito: o manifesto mantém o total em 80.352. As 11 entradas congeladas não incluem os arquivos visuais alterados; serão conferidas novamente e o mesmo manifesto retomado após `make import`.

## Limites

Esta subunidade cobre apresentação de hit para os quatro animais-base. Evoluções, outras criaturas, defesa, stun/knockdown completos e revisão em partidas reais continuam lacunas da especificação. Nenhum gate global é aprovado por este checkpoint.

## Continuidade do benchmark após a publicação do checkpoint

Após concluir `make import`, os 11 hashes congelados conferiram novamente. A retomada do mesmo manifesto aceitou o seed 2212: 432/432 partidas, 63,4 s, hash do relatório `cd1e8c0f37149ccf003c74e5f266179b5100a86bdb9b7236563670e7ae5ad023`. O runner contínuo completou também o seed 2213 (64,842 s). Estado observado após esse lote: 81.216/100.000, 188 lotes, zero timeouts; execução segue ativa.
