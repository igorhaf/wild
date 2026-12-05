# Evidência — buses e controles de áudio v1

- Data: 2026-12-04. Unidade `audio.mixer_controls_v1`; GATE-15 continua `IN_PROGRESS`.
- Autoload `AudioSettings` garante buses independentes Music, SFX, Ambience e UI, carrega níveis de `user://audio_settings.cfg`, limita níveis a 0–1 linear e salva as alterações. F2 alterna o overlay com quatro sliders; botões `SOUND F2` existem na arena e no bosque.
- Roteamento auditado: música Verdant Ring da arena → Music; Mosslight Grove → Music; cama sonora da arena → Ambience; impactos, avisos de boss e efeitos dos doze minigames → SFX. UI está disponível como bus independente, ainda sem efeitos atribuídos.

## Verificações reproduzíveis

- `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/audio-settings-smoke.log --headless --path . --script res://tests/audio_settings_smoke.gd` — PASS: quatro buses, persistência/reload, alteração independente, quatro sliders, botão de acesso, playback da música de arena e rotas Music/Ambience/SFX.
- `make test` — exit 0 após integrar autoload, roteamento, painel e smoke na suíte; import Godot 4.6.1, testes de arena/progressão/exploração, 12 minigames, validadores de assets/áudio/conteúdo e unidade de benchmark.
- `git diff --check` — PASS.

## Limitações

- Só a faixa Verdant Ring foi selecionada em runtime para arena; os demais 14 contextos novos e o tema Mosslight precisam de seleção musical baseada na cena/bioma/evento.
- O bus UI ainda não recebe sons; continuam pendentes efeitos de guarda/esquiva, habilidades elementais/fusões/evoluções, vocalizações e atmosferas ambientais específicas.
- Controles e roteamento têm validação automática; não houve revisão perceptiva de volume/timbre nem avaliação humana da transição de loop. GATE-15 não é aceito por esta unidade.
