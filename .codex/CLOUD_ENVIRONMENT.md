# Ambiente Codex Cloud — Anima Wilds

Use este roteiro ao criar um ambiente reutilizável para `igorhaf/wild`.

## Criar e publicar

1. No Codex, escolha **Work in → Cloud → Create environment** e selecione o repositório `igorhaf/wild`.
2. Use `bash tools/setup_godot_4_6_1.sh` como **Install script**.
3. No **Start skill**, cole as instruções abaixo.
4. Ative o acesso aos domínios de package managers e aos downloads do GitHub (`github.com`, `release-assets.githubusercontent.com` e `github-cloud.s3.amazonaws.com`).
5. Salve e publique o ambiente; inicie uma nova tarefa usando esse ambiente publicado.

## Start skill

> Trabalhe em `/home/oai/share` ou no diretório do repositório que o ambiente fornecer. Confira `AGENTS.md`, `.agent/state.json`, `.agent/tasks.json`, `ROADMAP.md`, `PROGRESS.md` e `RESUME.md` antes de continuar. A especificação canônica é `PROJECT_SPEC.md`. Use exclusivamente Godot 4.6.1 stable, 2D. Para a build local Linux/X11 de depuração, execute `make smoke-linux-debug GODOT="$HOME/.local/bin/godot"`. A instalação do ambiente usa `bash tools/setup_godot_4_6_1.sh`. Go e Python seguem as versões e dependências do projeto. Registre cada unidade e suas evidências nos arquivos exigidos por `AGENTS.md`. Não declare gates completos sem evidências. O artefato do GitHub Actions é uma build de depuração Linux para testes, não um release final.

O script prepara a versão fixada do editor e somente o template Linux/X11 x86_64 necessário ao preset existente. Não são necessários tokens ou segredos para compilar.
