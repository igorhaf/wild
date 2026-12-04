# Direção artística inicial

HD pixel art original, exclusivamente 2D, com silhuetas animais claras, paletas controladas, animação expressiva e leitura competitiva. Exploração em vista superior oblíqua; arenas laterais com profundidade simulada em 2D. Não usar humanos, anatomia humanoide ou placeholders como conteúdo final.

Referência técnica inicial da especificação: tiles 32×32 e resolução virtual próxima de 640×360, ajustáveis após captura e inspeção no jogo. A produção em massa só começa depois de uma fatia vertical aprovada visualmente.

Proveniência e hashes de recursos devem ser registrados; o pipeline final não depende de geração remota.

## Primeiras evoluções visuais

Cindercrest e Bramblefort têm sprites transparentes originais derivados das referências de raposa e texugo. Fontes, prompts e hashes ficam em `assets/art/evolution-provenance.json`; o corte e a normalização para 512×512 são reproduzíveis com `make regenerate-evolution-art`. Ao alcançar o nível 10, V alterna entre as formas. Evoluções ramificadas e mudanças de capacidades ainda não estão implementadas.

A cena `Mosslight Grove` testa vista superior oblíqua com tiles procedurais determinísticos e árvores desenhadas em 2D por código. A imagem é evidência de layout funcional inicial, ainda sem acabamento artístico de produção.

## Primeira animação de sprite integrada

A raposa Cinderpaw agora tem uma tira transparente de quatro quadros para respiração ociosa, gerada com a ferramenta interna `image_gen` usando o sprite-base como referência. A tira, referência, prompt e hashes estão em `assets/art/animation_sources/ember-fox-idle-strip.png` e `assets/art/animation-provenance.json`. O jogo percorre os quatro quadros a 6,25 fps no estado Idle; outros estados voltam ao primeiro quadro e continuam com transformações procedurais. Uma captura real em 1280×720 confirma escala e alinhamento com a arena. A anatomia e a silhueta permanecem legíveis, mas a correspondência entre os quadros e o movimento são sutis; essa amostra não representa validação de animações para as outras famílias nem os estados mínimos completos.
