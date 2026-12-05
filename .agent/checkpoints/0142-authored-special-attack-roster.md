# Checkpoint — especiais animados das quatro espécies-base

- Data: 2026-12-05
- Tarefa: `arena.authored_special_attack_animation_roster_v1`
- Objetivo: acrescentar apresentação autoral aos especiais sem alterar regras, resultados ou estado determinístico.

## Critérios e resultado

- Quatro spritesheets RGBA, grade horizontal 4×1 e uma sequência especial distinta por espécie: PASS.
- Animação de carga, preparação/lançamento, impacto e recuperação escolhida pelo relógio autoritativo já existente: PASS.
- Cliente e rival escolhem a tira da própria espécie; o especial prevalece sobre ataque básico e idle é restaurado ao terminar: PASS.
- Hash de simulação permanece igual antes/depois de cada chamada de apresentação: PASS no smoke focal.
- Proveniência e referência animal, SHA-256, 4 frames, dimensões e alpha validados: PASS.
- Capturas OpenGL dos quatro frames de impacto revisadas; composição continua 2D e sem personagens humanos/humanoides: PASS.

## Arte integrada

| Espécie | Especial | Arquivo | SHA-256 |
|---|---|---|---|
| ember_fox | sequência elemental própria | `assets/art/animation_sources/ember-fox-fireburst-special-strip-v1.png` | `f885bfd58c3ec22b01f32370c08e19676ac51a138e1a8239e24f29621448fe35` |
| moss_badger | sequência elemental própria | `assets/art/animation_sources/moss-badger-rootwave-special-strip-v1.png` | `07b9bc05981d2774b5f89329cd1cc368191baafaad748e8f93a30cae17fd4130` |
| river_otter | sequência elemental própria | `assets/art/animation_sources/river-otter-water-ring-special-strip-v1.png` | `f57a374aab81867714f7b6d715b0dc891fb8db097167503cf1bb03f582dda8e0` |
| amber_beetle | sequência elemental própria | `assets/art/animation_sources/amber-beetle-amber-pulse-special-strip-v1.png` | `0c14e4be4ccaf02edf56a59b54ccfee1432c129735f2a127c0732b791de4cad5` |

As imagens foram geradas com a ferramenta integrada `image_gen`, usando cada strip de ataque básico como referência de identidade/estilo; originais gerados foram preservados em `.codex/generated_images`. Os prompts completos, referência, dimensões e validação estão em `assets/art/animation-provenance.json`.

## Verificações reproduzíveis

- `make GODOT=/home/meada/.local/bin/godot arena-special-visual-smoke` — PASS: quatro espécies, quatro fases, seleção em player/rival, prioridade sobre ataque básico, retorno a idle e invariância do hash. Log `.agent/logs/arena-special-visual-smoke.log`.
- `make GODOT=/home/meada/.local/bin/godot capture-special-visuals` — PASS: quatro capturas de impacto em `.agent/evidence/arena-*_special-impact-1280x720.png`; use o nome exato `arena-ember_fox-special-impact-1280x720.png`, `arena-moss_badger-special-impact-1280x720.png`, `arena-river_otter-special-impact-1280x720.png`, `arena-amber_beetle-special-impact-1280x720.png`. Capturas foram abertas e revisadas. Xvfb/Mesa reportou avisos de v-sync e XIC, sem erro de captura. Log `.agent/logs/arena-special-visual-capture.log`.
- `python3 tools/validate_assets.py` — PASS: 12 tiras de animação, 12 integradas, alpha/proveniência/grade e hashes válidos; 80 áudios também passaram na checagem existente.
- Hashes de todas as 11 entradas congeladas do benchmark v4 conferidos após integração — PASS, sem diferenças.
- `git diff --check` — PASS.

## Limites e continuidade

Esta unidade cobre os quatro animais-base e não os formulários evoluídos, todas as espécies, defesa/dano/nocaute, fusões completas ou revisão perceptual de movimento em partidas reais. Não aprova GATE-02, GATE-03, GATE-07 ou GATE-08. Benchmark v4 continua rodando com entradas congeladas; progresso deve ser lido do manifesto antes de atualizar o próximo checkpoint.

Aprendizado da validação: hash deve ser comparado ao redor de cada chamada visual, não entre tempos diferentes do especial, pois o relógio de combate é parte legítima do estado. O teste agora separa essa variável e termina sem aviso de objetos pendentes.
