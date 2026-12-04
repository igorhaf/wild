# Checkpoint 0004 — conteúdo declarativo de combate

- Data: 2026-12-03.
- A arena agora carrega quatro perfis e catálogos JSON versionados para 12 classes e 12 elementos.
- `tools/generate_fusions.py` produz de forma determinística as 66 combinações não ordenadas de classe e as 66 elementais. O validador verifica completude, chaves, nomes, referências e hashes.
- Teclas F/G ativam fusão de classe/elemento. Ataque, movimento, recuperação, custo, cor e estados elementais consultam o conteúdo carregado. O smoke cobre Vanguarda das Brasas/Magma e Névoa.
- Validação realizada: `make test` passou; captura real da arena em `.agent/evidence/arena-content-1280x720.png` foi inspecionada.
- Este checkpoint não fecha a fatia vertical. Faltam exploração, evoluções visíveis/jogáveis, diversidade mecânica completa, balanceamento, animações desenhadas e polimento audiovisual.
- Recuperação: `make test`; regenere pares com `make regenerate-content`; consulte `IMPLEMENTATION.md` e `.agent/state.json`.
