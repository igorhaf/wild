# Implementação

## Fatia inicial — arena local

- Godot 4.6.1; projeto 2D com viewport virtual 640×360.
- Arena local com Fox Cinderpaw e Badger Brambleback; arte-base acompanhada e separável com script determinístico.
- Movimento WASD/setas, esquiva com Shift, golpe com Espaço, Solar Burst com E, IA de aproximação/ataque, vida, efeitos, revanche e áudio sintetizado localmente.
- Hitboxes retangulares de ataque e hurtboxes determinísticas; direção, alcance e profundidade controlam colisão. Esquiva concede 0,22 s de invulnerabilidade e acertos aplicam flash visual.
- Máquina de estados testada para idle, movimento, ataque, esquiva, dano e nocaute. Os estados usam transforms procedurais no sprite estático; não substituem animações desenhadas por frames.
- Cobertura automatizada inicial em `tests/arena_smoke.gd`.
- Ainda não é a fatia vertical completa do Goal: faltam evolução, classes e fusões integradas, frames de animação produzidos por espécie, colisores de física e inspeção audiovisual ampla.

Detalhes, comandos e hashes aprovados serão adicionados conforme cada unidade termina.
