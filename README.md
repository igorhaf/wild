# Anima Wilds

RPG original de criaturas animais, exclusivamente 2D. O escopo obrigatório está em [`PROJECT_SPEC.md`](PROJECT_SPEC.md).

## Estado atual

A primeira arena local está jogável, com quatro criaturas iniciais selecionáveis. Esta ainda é uma fatia inicial, não a versão 1.0; o Goal único permanece ativo.

## Executar

Com Godot 4.6.1 instalado, execute `godot --path .` ou `make run`. A primeira execução importa os recursos.

Controles: WASD/setas para mover, Espaço para golpear, Shift para esquivar, E para Solar Burst, Q para alternar entre as quatro criaturas iniciais e Enter para revanche.

## Desenvolvimento e validação

Requisitos de ferramenta: Godot 4.6.1 e Python 3.12; Pillow 10.2.0 é usado somente nos scripts de arte.

- `make test` importa o projeto, executa o teste da arena e valida os recursos/proveniência.
- `make regenerate-art` separa as criaturas do PNG-base preservado.
- `make regenerate-audio` reproduz os efeitos e ambiência com síntese local determinística.

Consulte [`AGENTS.md`](AGENTS.md), [`ROADMAP.md`](ROADMAP.md) e [`RESUME.md`](RESUME.md). Não há executáveis distribuíveis nesta etapa.
