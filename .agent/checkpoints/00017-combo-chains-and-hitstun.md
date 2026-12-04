# Checkpoint 0017 — combos limitados e hitstun

- Cada criatura define `max_hits`, janela de cancelamento, escalas decrescentes de dano e hitstun em `combo_profile`. O limite atual é de três hits, escalas por espécie e uma janela curta na recuperação.
- Só um golpe conectado abre a janela. Whiff, golpe pesado, janela expirada ou quarto hit não estendem a sequência. Dano recebido cancela combo do jogador; impacto cancela ataque pendente do rival. Hitstun impede movimento/ações e a IA não anda nem ataca enquanto estiver atordoada.
- HUD mostra número do hit e escala percentual nos hits 2 e 3. `arena_smoke` cobre dano decrescente, hitstun, pausa da IA, whiff, tentativa de hit 4 e label. `validate_content.py` confere os limites do catálogo. `make test` passou.
- Capturas OpenGL 1280×720 de combo 2 e 3 foram revisadas; hashes no relatório de evidências. O runtime ainda usa `_process(delta)` variável; simulação fixa de 60 Hz, replays e autoridade de servidor permanecem pendentes.
