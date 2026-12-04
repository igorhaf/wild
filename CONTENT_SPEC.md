# Especificação de conteúdo

O escopo canônico está em `PROJECT_SPEC.md`. Inclui pelo menos 12 famílias anatômicas, 120 arquétipos originais, progressões, classes, elementos, fusões, arenas, biomas, NPCs, minigames, conteúdo audiovisual e ferramentas comunitárias.

Todo conteúdo deve ter identificador estável, dados versionados, regras de compatibilidade, licença/proveniência e validação automatizada. Quantidades implementadas e verificadas serão derivadas de artefatos, nunca estimadas.

## Catálogos implementados

- `content/arena_roster.json`: quatro perfis selecionáveis e dados de evolução ainda não integrados como progressão jogável.
- `content/classes.json`: 12 classes com papéis, assinaturas, limites e atributos versionados.
- `content/elements.json`: 12 elementos com cor, poder, comportamento e estado associado.
- `content/fusions.generated.json`: as 66 combinações não ordenadas para classes e elementos, produzidas por `tools/generate_fusions.py`.
- `tools/validate_content.py`: valida quantidades, unicidade, referências, orçamento e hashes dos gerados.
- Duas evoluções visuais utilizáveis estão em `assets/creatures/cindercrest.png` e `assets/creatures/bramblefort.png`. Fontes, prompts, referências de base, hashes e pipeline de normalização estão em `assets/art/evolution_sources/` e `assets/art/evolution-provenance.json`; execute `make regenerate-evolution-art` para reconstruir os sprites de 512×512.
- V alterna uma prévia visual nas duas espécies suportadas. O desbloqueio por nível, efeitos de atributos da evolução e progressão ainda não estão implementados.

Somente as combinações ligadas ao elenco da arena têm demonstração de combate atual (Magma e Névoa; Vanguarda das Brasas, Bastião do Vínculo e o par do Atirador). A existência das outras entradas no catálogo não significa que seus comportamentos estejam implementados, balanceados ou validados.
