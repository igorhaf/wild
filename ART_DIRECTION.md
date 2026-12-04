# Direção artística inicial

HD pixel art original, exclusivamente 2D, com silhuetas animais claras, paletas controladas, animação expressiva e leitura competitiva. Exploração em vista superior oblíqua; arenas laterais com profundidade simulada em 2D. Não usar humanos, anatomia humanoide ou placeholders como conteúdo final.

Referência técnica inicial da especificação: tiles 32×32 e resolução virtual próxima de 640×360, ajustáveis após captura e inspeção no jogo. A produção em massa só começa depois de uma fatia vertical aprovada visualmente.

Proveniência e hashes de recursos devem ser registrados; o pipeline final não depende de geração remota.

## Primeiras evoluções visuais

Cindercrest e Bramblefort têm sprites transparentes originais derivados das referências de raposa e texugo. Fontes, prompts e hashes ficam em `assets/art/evolution-provenance.json`; o corte e a normalização para 512×512 são reproduzíveis com `make regenerate-evolution-art`. Ao alcançar o nível 10, V alterna entre as formas. Evoluções ramificadas e mudanças de capacidades ainda não estão implementadas.

A cena `Mosslight Grove` testa vista superior oblíqua com tiles procedurais determinísticos e árvores desenhadas em 2D por código. A imagem é evidência de layout funcional inicial, ainda sem acabamento artístico de produção.
