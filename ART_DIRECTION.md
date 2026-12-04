# Direção artística inicial

HD pixel art original, exclusivamente 2D, com silhuetas animais claras, paletas controladas, animação expressiva e leitura competitiva. Exploração em vista superior oblíqua; arenas laterais com profundidade simulada em 2D. Não usar humanos, anatomia humanoide ou placeholders como conteúdo final.

Referência técnica inicial da especificação: tiles 32×32 e resolução virtual próxima de 640×360, ajustáveis após captura e inspeção no jogo. A produção em massa só começa depois de uma fatia vertical aprovada visualmente.

Proveniência e hashes de recursos devem ser registrados; o pipeline final não depende de geração remota.

## Primeiras evoluções visuais

Cindercrest e Bramblefort têm sprites transparentes originais derivados das referências de raposa e texugo. Fontes, prompts e hashes ficam em `assets/art/evolution-provenance.json`; o corte e a normalização para 512×512 são reproduzíveis com `make regenerate-evolution-art`. Ao alcançar o nível 10, V alterna entre as formas. Evoluções ramificadas e mudanças de capacidades ainda não estão implementadas.

A cena `Mosslight Grove` testa vista superior oblíqua com tiles procedurais determinísticos e árvores desenhadas em 2D por código. A imagem é evidência de layout funcional inicial, ainda sem acabamento artístico de produção.

## Primeira animação de sprite integrada

As quatro criaturas da arena (raposa, texugo, lontra e besouro) agora têm tiras transparentes distintas de quatro quadros para respiração ociosa, geradas com `image_gen` usando os respectivos sprites-base como referência. Tiras, referências, prompts e hashes ficam em `assets/art/animation_sources/` e `assets/art/animation-provenance.json`. O jogo percorre os quatro quadros a 6,25 fps no estado Idle, usa escala por espécie e retorna ao primeiro quadro nos outros estados, que continuam com transforms procedurais. Capturas reais em 1280×720 confirmam escala e legibilidade para as quatro criaturas. A correspondência entre os quadros e o movimento ainda é sutil; a cobertura se limita a Idle, não às outras animações mínimas exigidas.

## Locomoção específica do elenco

O estado Move usa perfis de dados individuais (`step_rate`, `body_bob`, squash horizontal/vertical e inclinação) para a raposa, o texugo, a lontra e o besouro. Os perfis produzem cadências leves, pesadas, onduladas e rápidas/baixas, respectivamente; cada uma continua sendo uma transformação 2D procedural sobre a tira Idle. O smoke test compara as saídas dos quatro perfis e as capturas OpenGL mostram cada pose. Isso não substitui ciclos de corrida desenhados, antecipação/recuperação de golpes nem as animações mínimas pendentes.

## Ações básicas de combate

Cada espécie tem um perfil de golpe distinto. A arena agora agenda antecipação, quadro ativo de impacto e recuperação; a esquiva mostra carga, avanço e assentamento, e o dano produz recuo que se dissipa. As poses são transforms temporizados do sprite atual, não novas tiras desenhadas. Seis capturas OpenGL de fases da raposa foram revisadas; os testes automatizados cobrem o agendamento e a ausência de dano antes do quadro ativo. Habilidades especiais ainda precisam de fases visuais próprias.

## Defesa e golpe pesado

A guarda usa uma pose compacta e um arco direcional verde; dano vindo da frente cai para 25%, enquanto ataques por trás não são mitigados. O golpe pesado (Alt) segura o jogador por mais tempo em antecipação e recuperação, alcança um pouco mais e causa dano maior. As poses usam transformações procedurais do sprite. Capturas OpenGL inspecionadas: impacto pesado e guarda.

## Golpes por pista da arena

W/↑+Espaço e S/↓+Espaço produzem golpes com arcos e poses para a pista superior ou inferior. As hitboxes são deslocadas no eixo vertical e não dependem da dimensão do sprite. Capturas distintas foram revisadas; a diferença visual agora acompanha a pista onde o golpe pode acertar.

## Canalização de habilidade elemental

Element Burst agora tem carga com anéis que crescem, impacto com dois anéis elementais e afterglow em expansão na recuperação. A criatura mantém silhueta identificável durante o efeito. A habilidade prende a criatura em canalização e pode ser interrompida por dano antes do quadro ativo. As três poses foram capturadas em OpenGL e revisadas.

## Feedback de combo

Após um impacto conectado, o jogador pode cancelar a recuperação dentro da janela por espécie. A interface mostra `2 HIT COMBO` ou `3 HIT COMBO` com a escala de dano; ataques para as pistas e espécies preservam a forma dos golpes. Capturas separadas de hits 2 e 3 foram revisadas.
