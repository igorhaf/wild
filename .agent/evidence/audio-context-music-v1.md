# Evidência — seleção musical contextual v1

- Data: 2026-12-04. Unidade `audio.context_music_runtime_v1`. Nenhum gate promovido.
- `AudioSettings` mantém um player de música no autoload e troca a faixa conforme a cena; cada stream WAV é duplicado, configurado em loop e enviado ao bus Music. Em headless, registra a seleção para os testes sem iniciar playback, preservando os smokes que exigem silêncio nesse modo.
- Rotas em runtime: exploração → Mosslight; arena → Verdant Ring; torneio local → Clash of Clans (ao terminar retorna a Verdant Ring); chefe Rootback → Ancient Guardian; fase 2 → Rootback Awakening; corrida aquática → Reedwater; circuito aéreo → Skycanopy; obstáculos → Sunmeadow; expedição → Together Through Mosslight; ring-out → Crystal Trial; Ground Race/Flags/Survival/Football → Wildgames; caça ao tesouro → Hollow Hearth; memória elemental e precisão → Seedmoon.

## Verificações

- `tests/scene_flow_smoke.gd`: percorre as 12 modalidades e confirma a seleção musical de cada contexto, arena e bosque.
- `tests/tournament_flow_smoke.gd`: confirma mudança ao torneio e retorno para o tema de arena.
- `tests/audio_settings_smoke.gd`: confirma tema de arena, troca para tema Rootback e avanço para Awakening na fase 2, além de buses e mixer.
- `make test`: exit code 0, Godot 4.6.1 import, smokes de arena/progressão/exploração e 12 minigames, fluxo de cenas, validadores e teste unitário de benchmark.

## Pendências

- O jogo ainda não tem cenas de menu, festival ou comunidade, nem biomas cavernoso/pântano; os temas existem no catálogo, mas não há contexto real para seleção.
- A revisão de transição/qualidade auditiva e o restante dos efeitos da seção 42 ainda não foram realizados. GATE-15 permanece `IN_PROGRESS`.
