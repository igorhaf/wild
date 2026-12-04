# Retomada

1. Ler `.agent/state.json` e `.agent/tasks.json`; verificar `git status` e preservar o arquivo `goal` preexistente.
2. Última unidade: runner determinístico percorreu os seis pares do elenco-base nos dois lados (12 partidas completas, zero timeout); repetição byte-idêntica. Cinco pares passaram o espelho e Ember Fox × Amber Beetle não passou. Evidências `.agent/evidence/ai-mirror-matrix-v1.md` e `.json`; `make test` passou.
3. Próximo: investigar a exceção Ember/Amber (snapshot/fila compartilhada e trace por tick não a resolveram) e ampliar agentes/classes/fusions; construir o laboratório headless estratificado e completar 100.000 combates. Depois implementar arenas casual, competitiva normalizada por orçamento e livre com aviso. Nenhum gate de balanceamento aprovado.
4. Permanecem obrigatórios os demais modos/regras, bots/equipes e multiplayer humano, outros 15 chefes e chefes de exploração, RPG estratégico 4x4, mundo aberto/NPCs, minigames/ferramentas comunitárias, replays completos, fases 2–10, todos os gates e builds de PC finais.
5. Atualizar implementação, progresso, estado, evidências e checkpoint por unidade. O torneio é protótipo local não ranqueado; nenhum gate está aprovado. Não publicar nem distribuir externamente.

O Goal nativo permanece ativo.

- Nova subunidade do laboratório: cinco estilos de agente determinísticos ligados à arena e matriz com 5 estilos × 6 pares do elenco-base × 2 lados = 60 partidas completas, sem timeouts. Duas execuções geraram JSON byte-idêntico (SHA-256 `c0d5dcf4bc03235399b7cb0e711c0b1f2c243f936e36e52bc33d3d6fbcc434c3`). 27/30 pares espelhados passaram; três seguem divergentes. `make test` passou. Evidência `.agent/evidence/ai-style-matrix-v1.md`. Isto não é gate de balanceamento: faltam sete estilos requeridos, estratificação por classes/elementos/fusões, intervalos/análise de anomalias e 100.000 partidas completas. Retomar em `arena.combat_lab`; modo casual/competitivo/livre e todo o restante da especificação permanecem pendentes.
