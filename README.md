# Anima Wilds

RPG original de criaturas animais, exclusivamente 2D. O escopo obrigatório está em [`PROJECT_SPEC.md`](PROJECT_SPEC.md).

## Estado atual

A primeira arena local está jogável, com quatro criaturas iniciais selecionáveis. Esta ainda é uma fatia inicial, não a versão 1.0; o Goal único permanece ativo.

## Executar

Com Godot 4.6.1 instalado, execute `godot --path .` ou `make run`. A primeira execução importa os recursos.

Controles: WASD/setas para mover, Espaço para golpear, Shift para esquivar, E para Element Burst, Q alterna criaturas, F/G ativam fusões de classe/elemento, V seleciona evolução desbloqueada no nível 10 e Enter reinicia a luta. T entra/sai do bosque; nele, Enter abre o portal da arena e T inicia uma arena rápida. XP e resultados ficam no perfil local `user://anima_wilds_profile.json`.

## Desenvolvimento e validação

Requisitos de ferramenta: Godot 4.6.1 e Python 3.12; Pillow 10.2.0 é usado somente nos scripts de arte.

- `make test` importa o projeto, executa smoke tests de arena/exploração/transição e valida recursos, proveniência e conteúdo.
- `make regenerate-art` separa as criaturas do PNG-base preservado.
- `make regenerate-audio` reproduz os efeitos e ambiência com síntese local determinística.
- `make regenerate-content` reconstrói as 66 fusões de classe e as 66 elementais.
- `make regenerate-evolution-art` reconstrói os dois sprites evoluídos a partir das fontes preservadas.

Consulte [`AGENTS.md`](AGENTS.md), [`ROADMAP.md`](ROADMAP.md) e [`RESUME.md`](RESUME.md). Não há executáveis distribuíveis nesta etapa.
