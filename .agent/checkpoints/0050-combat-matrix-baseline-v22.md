# Checkpoint 0050 — Linha de base do laboratório, matriz v22

- **Goal:** Anima Wilds 1.0 permanece ativo; projeto separado do Orbit. Não alterar nem incluir o arquivo preexistente `goal`.
- **Tarefa:** `arena.combat_lab`, ainda `in_progress`; requisito obrigatório de 100.000 combates não satisfeito.
- **Execução:** `make benchmark-styles` foi executado duas vezes após o hash de simulação passar a incluir o ruleset da arena. Cada execução concluiu 432 combates (288 duelos + 144 lutas de equipe), zero pendências. Relatórios idênticos, SHA-256 `fad1b408318c216155f487e1d6788102213225bcfe0ee7dbdaef55ed69b50859`.
- **Cobertura:** 12 estilos; 12 classes; 12 elementos; 66 fusões de classe; 66 fusões elementais; sete estados de equipamento e quatro faixas de progressão nas entradas normalizadas.
- **Diagnóstico:** azul/vermelho: 123/165 em duelos e 53/91 em equipes; 113/144 pares de espelho invariantes e 31 divergentes; zero timeout. A vantagem vermelha persiste. A repetição usa o mesmo seed: é evidência de determinismo, não replicação estatística independente. Nenhum gate de equilíbrio aprovado.
- **Evidências:** `.agent/evidence/ai-style-matrix-v22.md/json` e `.agent/evidence/ai-style-matrix-v22-runs.json`. A saída atual `ai-style-matrix-v1.json` também foi sincronizada.
- **Próxima ação:** criar runner com sementes variáveis, agregação streaming, limites e detecção de travamentos; executar incrementos estratificados até 100.000 combates completos, sem contabilizar repetição idêntica como evidência independente.
