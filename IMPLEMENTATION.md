# Implementação

## Fatia inicial — arena local

- Godot 4.6.1; projeto 2D com viewport virtual 640×360.
- Arena local com Fox Cinderpaw e Badger Brambleback; arte-base acompanhada e separável com script determinístico.
- Movimento WASD/setas, esquiva com Shift, golpe com Espaço, Solar Burst com E, IA de aproximação/ataque, vida, efeitos, revanche e áudio sintetizado localmente.
- Hitboxes retangulares de ataque e hurtboxes determinísticas; direção, alcance e profundidade controlam colisão. Esquiva concede 0,22 s de invulnerabilidade e acertos aplicam flash visual.
- Máquina de estados testada para idle, movimento, ataque, esquiva, dano e nocaute. Os estados usam transforms procedurais no sprite estático; não substituem animações desenhadas por frames.
- Cobertura automatizada inicial em `tests/arena_smoke.gd`.
- Catálogos JSON versionados cobrem as quatro criaturas jogáveis, 12 classes, 12 elementos e matrizes completas de 66 pares para cada tipo de fusão. `tools/generate_fusions.py` gera os pares deterministicamente e `tools/validate_content.py` verifica cardinalidade, referências, nomes e hashes.
- F/G ativam as fusões de classe e elemento no combate. A arena aplica modificadores de classe e elemento, custo/recuperação maiores na fusão, e estados elementais; o smoke test cobre Magma (queimadura/desequilíbrio) e Névoa (lentidão/empurrão).
- As 12 classes têm mecânicas especiais distintas: impacto e empurrão, proteção, marca, onda de área, attunement, cura, ataque eco, acúmulo de impulso, esquiva reposicionada, raiz, alcance e camuflagem adaptativa. Fusão de classe ativa as duas mecânicas componentes. `tests/class_mechanics_smoke.gd` verifica os efeitos individuais e uma combinação de alcance; valores seguem preliminares e sem validação competitiva.
- Cindercrest e Bramblefort têm sprites próprios, selecionáveis com V após o nível 10. Cada criatura registra nível, XP, partidas e vitórias no perfil local `user://`; participação em luta concede 25 XP e vitória ativa concede bônus de 100 XP. A progressão atual chega a 100 e tem teste isolado de persistência, mas ainda não implementa maestria, XP ponderado por dificuldade, ramificações ou atributos de evolução.
- A cena `scenes/exploration.tscn` traz um bosque 2D com tiles determinísticos consultados na área visível, trilha de entrada, portal para arena, câmera que segue a criatura, troca do elenco com Q e texugo NPC errante. T alterna entre arena e bosque; Enter abre o portal próximo. É uma demonstração local limitada, ainda sem chunks persistentes, biomas, descobertas, missões ou colisão ambiental.
- A fatia vertical ainda não está completa: faltam balanceamento de todas as classes/fusões, comportamentos das 66 fusões de cada matriz, animações desenhadas por espécie, colisores de física, iluminação de produção e inspeção audiovisual ampla.
- As quatro espécies da arena usam tiras artísticas RGBA distintas de quatro quadros (idle respirando) em `assets/art/animation_sources/`; cada uma tem escala própria para manter proporções. O tempo do estado Idle seleciona os quadros. O smoke test percorre o ciclo e wrap da raposa, verifica o frame ocioso do texugo e seleciona as quatro tiras no roster. Formas evoluídas continuam usando seus sprites individuais. Locomoção e estados de combate ainda usam transforms procedurais.
- O estado Move tem parâmetros por criatura em `movement_profile`: ritmo de passada, balanço vertical, squash/stretch horizontal e vertical e inclinação. `arena_smoke` garante que as quatro combinações geram movimentos distintos; capturas por espécie foram analisadas. São perfis procedurais iniciais, não ciclos de corrida desenhados nem implementação dos demais estados exigidos.

Detalhes, comandos e hashes aprovados serão adicionados conforme cada unidade termina.

- Golpes básicos agora usam perfis de ataque por espécie com windup, janela ativa, duração, avanço e pose próprios. O acerto do jogador e do rival só é resolvido no quadro ativo; dash tem carga antes de deslocamento e imunidade, e hit recoil decai até idle. `arena_smoke` verifica timing/interruptibilidade e `validate_content.py` limita os perfis. Isso usa poses procedurais sobre os sprites de Idle; a habilidade especial continua sem animação por fases.
- A arena aceita golpe leve com Espaço, pesado com Alt e guarda segurada com Ctrl. Golpe pesado tem windup e recuperação estendidos, alcance +18 e multiplicador de dano 1,7; guarda frontal reduz dano recebido em 75%, consome movimento e deixa o flanco/traseira expostos. `arena_smoke` cobre timing, dano e orientação da guarda.
