# Especificação de conteúdo

O escopo canônico está em `PROJECT_SPEC.md`. Inclui pelo menos 12 famílias anatômicas, 120 arquétipos originais, progressões, classes, elementos, fusões, arenas, biomas, NPCs, minigames, conteúdo audiovisual e ferramentas comunitárias.

Todo conteúdo deve ter identificador estável, dados versionados, regras de compatibilidade, licença/proveniência e validação automatizada. Quantidades implementadas e verificadas serão derivadas de artefatos, nunca estimadas.

## Catálogos implementados

- `content/arena_roster.json`: quatro perfis selecionáveis; as formas de evolução da raposa e do texugo são selecionáveis a partir do nível 10. Os dados de evolução do texugo e da raposa têm arte; os estágios das outras espécies ainda são metadados sem arte nem comportamento próprio.
- `content/classes.json`: 12 classes com papéis, assinaturas, limites, atributos e uma mecânica especial funcional distinta por classe.
- `content/elements.json`: 12 elementos com cor, poder, comportamento e estado associado.
- `content/fusions.generated.json`: as 66 combinações não ordenadas para classes e elementos, produzidas por `tools/generate_fusions.py`.
- `tools/validate_content.py`: valida quantidades, unicidade, referências, orçamento e hashes dos gerados.
- Duas evoluções visuais utilizáveis estão em `assets/creatures/cindercrest.png` e `assets/creatures/bramblefort.png`. Fontes, prompts, referências de base, hashes e pipeline de normalização estão em `assets/art/evolution_sources/` e `assets/art/evolution-provenance.json`; execute `make regenerate-evolution-art` para reconstruir os sprites de 512×512.
- V seleciona a forma-base ou forma evoluída a partir do nível 10 para as duas espécies com arte. XP, nível até 100, partidas e vitórias são persistidos por criatura no perfil local em `user://anima_wilds_profile.json`. Maestria, caminhos ramificados e efeitos de atributos das evoluções ainda não estão implementados.
- `scenes/exploration.tscn` é a amostra funcional de exploração atual: bosque procedural determinístico local, portal de arena e NPC errante. Não conta como o mundo aberto completo da especificação.

As 12 mecânicas especiais de classe estão ligadas ao golpe especial e verificadas em `tests/class_mechanics_smoke.gd`; a fusão de classes ativa as duas mecânicas componentes. O teste também verifica o alcance combinado de Elementalista+Atirador. As outras combinações de classe e elemento ainda não tiveram todos os comportamentos de combate, balanceamento ou validação implementados. A existência de entradas no catálogo não comprova esses critérios.
