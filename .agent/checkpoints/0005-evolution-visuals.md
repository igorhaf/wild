# Checkpoint 0005 — primeiras formas evoluídas

- Data: 2026-12-03.
- Cindercrest e Bramblefort têm sprites próprios RGBA de 512×512, com arquivos-fonte, prompts, referências, licenciamento pendente de auditoria e hashes preservados.
- `tools/process_evolution_art.py` recorta e normaliza deterministicamente. `make regenerate-evolution-art` refaz os derivados; `validate_assets.py` audita fonte, script, saída e alpha.
- V pré-visualiza a evolução da raposa e do texugo; a troca de sprite e nome aparece na interface e é testada pelo smoke test.
- Capturas OpenGL renderizadas e inspecionadas em `.agent/evidence/arena-cindercrest-1280x720.png` e `.agent/evidence/arena-bramblefort-1280x720.png`.
- A prova visual das duas formas está atendida nesta fatia. Desbloqueio por XP/nível, estatísticas aplicadas, ramificações e evolução das demais espécies seguem pendentes.
- Validação: `make test` passou após os novos assets.
