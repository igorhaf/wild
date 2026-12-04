# Checkpoint 0022 — decisões AI-only sobre estado do início do tick

Date: 2026-12-04
Implementation commit: `330003f`

## Entregue

- Blue e red guardam as posições dos dois combatentes no começo do tick de simulação.
- Decisões AI-only de movimento, alcance e início de ataque consultam o mesmo estado anterior às atualizações sequenciais dos atores.
- Matriz JSON reproduzida após a alteração e SHA-256 registrado em `.agent/evidence/ai-mirror-matrix-v1.md`.

## Verificação

- `make benchmark-mirror`: 12/12 combates completos, 0 timeouts, mesmo JSON em duas execuções.
- Resultado não mudou: 5/6 pares invariantes; Ember Fox × Amber Beetle continua mismatch (red vence nas duas orientações e a espécie vencedora muda).
- `make test`: PASS — importação Godot, onze smokes de gameplay, validadores de ativos/proveniência e conteúdo.

## Limites

A fotografia de tick remove uma condição sequencial, mas não resolve o mismatch. Permanecem por investigar as diferenças no ciclo de ataque/dano e no ator principal, com trace por tick e propriedades do combate. Nenhum ajuste de balanceamento nem gate foi aprovado. A tarefa `arena.combat_lab` e o Goal único permanecem ativos.
