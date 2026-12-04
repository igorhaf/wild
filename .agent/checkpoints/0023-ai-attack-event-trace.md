# Checkpoint 0023 — trace de eventos do espelho AI-only

Date: 2026-12-04
Implementation commit: `100c857`

## Entregue

- As intenções de ataque azul/vermelho no modo AI-only são avaliadas no mesmo início de tick e cada lado usa o mesmo baseline de ataque básico.
- O relatório de matriz armazena trace por tick para Ember Fox × Amber Beetle: início de golpe, hitbox conectada, posição, HP, elapsed de ataque e hitstun.

## Verificação

- `make benchmark-mirror`: 12/12 combates completos, zero timeouts; duas execuções produziram JSON idêntico, SHA-256 `dd675782898d0c2bec201a2385a4ed6abf70d1e96aed13314fb7000a550f2b30`.
- Trace comprova ordem diferente de startup/interrupção no matchup Ember/Amber, mas não identifica ainda um ajuste correto. O mismatch segue explícito.
- `make test`: PASS — import Godot, onze smokes de gameplay, validadores de ativos/proveniência e conteúdo.

## Limites

A alteração não resolveu o viés observado. O trace só cobre um par e não representa o motor competitivo final. Investigar a ordem dos ataques, interrupção, knockdown, cooldown, dano e caso de KO próximo antes de calibrar atributos. O laboratório diverso e as 100.000 partidas da especificação continuam pendentes.
