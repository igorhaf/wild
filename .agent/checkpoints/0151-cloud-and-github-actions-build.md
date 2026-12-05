# Checkpoint 0151 — ambiente Cloud e build no GitHub Actions

- Escopo deste checkpoint: preparar o ambiente reutilizável do Codex Cloud e automatizar a build de teste Linux/X11 no GitHub Actions. O Goal de desenvolvimento do jogo continua pausado; nenhuma tarefa de gameplay foi retomada.
- Codex Cloud: `.codex/CLOUD_ENVIRONMENT.md` contém o repositório, Install script, Start skill e destinos de rede para criar/publicar o ambiente na interface do Codex. Esse ambiente ainda precisa ser publicado pela interface da conta.
- GitHub Actions: `.github/workflows/build-linux-debug.yml` executa em `push` para `main`, pull requests e acionamento manual. Usa Godot 4.6.1 stable, exporta o preset existente, roda o binário por 120 frames headless e em Xvfb/OpenGL, e publica executável + SHA-256 + manifesto como artefato de Actions por 30 dias.
- Instalador compartilhado: `tools/setup_godot_4_6_1.sh` fixa a release oficial e instala somente o template Linux/X11 x86_64 requerido.
- Limites: a build permanece debug Linux x86_64. O artefato do Actions não é release público nem fecha gates do jogo. A configuração/execução do ambiente Codex Cloud requer a interface web/desktop, indisponível neste terminal.
- Verificação local: YAML parse, `bash -n`, instalador idempotente com Godot/template 4.6.1 presentes, `git diff --check` e `make smoke-linux-debug GODOT="$HOME/.local/bin/godot"` passaram. A build foi exportada e abriu por 120 frames em modo headless e Xvfb/OpenGL. A execução remota do workflow será registrada após o push.
