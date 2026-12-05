# Anima Wilds

RPG original de criaturas animais, exclusivamente 2D. O escopo obrigatório está em [`PROJECT_SPEC.md`](PROJECT_SPEC.md).

## Estado atual

A cena inicial agora é um menu 2D em pixel art, com acesso funcional à exploração de Mosslight, arena rápida, corrida terrestre, hub com os doze minigames, coleção das quatro espécies do elenco e configurações de áudio. A coleção mostra progresso local por criatura e permite escolher a ativa. O jogo ainda é uma fatia inicial, não a versão 1.0; o Goal único está pausado pelo proprietário após o marco da primeira build testável.

## Executar

Com Godot 4.6.1 instalado, execute `godot --path .` ou `make run`. A primeira execução importa os recursos.

No menu, escolha Explorar Mosslight, Quick Arena, Ground Race, Mini-games, Open Creature Collection ou Sound Settings. O hub lista os doze minigames implementados. A coleção exibe nível, XP, partidas, vitórias e caminho evolutivo; “Use This Creature” muda a seleção compartilhada da sessão. Na exploração, WASD/setas movem a criatura; Enter abre o portal da arena; T abre arena rápida; M inicia corrida terrestre; Escape retorna ao menu. Na arena, Espaço golpeia, Shift esquiva, E usa Element Burst, Q alterna criaturas, F/G ativam fusões de classe/elemento e V alterna uma evolução desbloqueada. XP e resultados ficam no perfil local `user://anima_wilds_profile.json`.

## Desenvolvimento e validação

Requisitos de ferramenta: Godot 4.6.1 e Python 3.12; Pillow 10.2.0 é usado somente nos scripts de arte.

- `make test` importa o projeto, executa smoke tests de menu, arena/exploração/transição, minigames e valida recursos, proveniência e conteúdo.
- `make regenerate-art` separa as criaturas do PNG-base preservado.
- `make regenerate-audio` reproduz os efeitos e ambiência com síntese local determinística.
- `make regenerate-content` reconstrói as 66 fusões de classe e as 66 elementais.
- `make regenerate-evolution-art` reconstrói os dois sprites evoluídos a partir das fontes preservadas.

Consulte [`AGENTS.md`](AGENTS.md), [`ROADMAP.md`](ROADMAP.md) e [`RESUME.md`](RESUME.md). Ainda não há release distribuível da versão 1.0.

Para gerar uma build local de depuração Linux/X11, execute `make export-linux-debug`; o arquivo sai em `build/anima-wilds-linux-debug.x86_64` (diretório ignorado pelo Git). `make smoke-linux-debug` exporta e abre o executável em modo headless por 120 frames. Essa build confirma compilação e inicialização do runtime, não é release nem distribuição final.

O workflow **Build Linux debug game** repete `make smoke-linux-debug` no GitHub Actions em pushes para `main`, pull requests e execução manual. Ao terminar, baixe `anima-wilds-linux-debug-<commit>` na seção **Artifacts** daquela execução; inclui o executável, checksum SHA-256 e manifesto. O artefato expira após 30 dias e é destinado a testes, não é um release público.

Para preparar o [ambiente reutilizável do Codex Cloud](.codex/CLOUD_ENVIRONMENT.md), use `bash tools/setup_godot_4_6_1.sh` como Install script e copie a instrução de Start skill indicada no arquivo.

A especificação integral da seção 34 ainda exige destinos e sistemas que não aparecem no menu atual; consulte `RESUME.md` para a próxima unidade.
