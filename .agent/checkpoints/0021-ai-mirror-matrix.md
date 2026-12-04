# Checkpoint 0021 — matriz de confrontos espelhados AI-only

Date: 2026-12-04
Implementation commit: `499e0b5`

## Entregue

- Ferramenta headless `tools/run_ai_mirror_matrix.gd` e alvo `make benchmark-mirror`.
- Testa todos os seis pares entre quatro criaturas-base, em ambos os lados: 12 combates reais no simulador fixo; timeout explícito, sem fabricar vencedor.
- Salva relatório estruturado com resultado, HP, duração, telemetria e hash final em `.agent/evidence/ai-mirror-matrix-v1.json`.
- Runner limpa arquivos de perfil/telemetria temporários e encerra recursos de áudio.

## Verificação

- `make benchmark-mirror`: 12 partidas concluídas, zero timeout.
- Duas execuções produziram o mesmo SHA-256 do relatório: `17e10e4ba0a6b2be8692fe8174ba4af169775fbe744178a8c56a1dd25d75534a`.
- `make test`: PASS — import Godot, onze smokes de gameplay e validadores de conteúdo/ativos.
- Cinco pares de seis foram invariantes à troca de lado. Ember Fox × Amber Beetle não foi: o resultado favoreceu a criatura no lado vermelho nas duas orientações. Vitória observada na amostra: Ember 5, Amber 5, River Otter 2, Moss Badger 0.

## Limites

Esta é só uma matriz diagnóstica de criaturas-base e ataques básicos. O mismatch e a diferença de vitórias são achados abertos, não ajustes aprovados. Agentes diversos, classes/loadouts, intervalo de confiança, orçamento competitivo, balanceamento e o requisito de 100.000 combates completos permanecem pendentes. Nenhum gate foi aprovado; o Goal único permanece ativo.
