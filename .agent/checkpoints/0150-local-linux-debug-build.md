# Checkpoint — primeira build local de PC compilável e testável

- Data: 2026-12-05
- Tarefa: `distribution.local_linux_debug_build_v1`
- Solicitação do proprietário: pausar o Goal assim que houvesse uma versão compilável e testável. O marco foi alcançado; o Goal será pausado, não concluído.

## Build

- Godot 4.6.1 stable exportou preset Linux/X11 x86_64 debug com PCK embutido: `build/anima-wilds-linux-debug.x86_64`.
- Tamanho: 101,575,856 bytes; SHA-256: `5951cb5e6d4af8e0cebb634694e62cdb2eafb2f7fa3054dd62542afdcd670160`. Diretório `build/` é ignorado pelo Git e artefato local.
- Reprodução: `make smoke-linux-debug` importa/exporta e roda o executável por 120 frames em modo headless e Xvfb/OpenGL.

## Verificação

- Export terminado com status 0; `.agent/logs/export-linux-debug.log`.
- Runtime headless: 120 frames, exit 0; `.agent/logs/local-linux-debug-headless-smoke.log`.
- Runtime gráfico OpenGL sob Xvfb: 120 frames, exit 0; `.agent/logs/local-linux-debug-graphical-smoke.log`. Nenhum SCRIPT ERROR, Parse Error ou ERROR. Permanecem avisos não fatais de XCreateIC/VSync e ObjectDB no encerramento gráfico.
- O projeto também executou testes focados da arena nesta retomada; logs e critérios estão registrados nas tarefas de animação 0147–0149.

## Escopo preservado e retomada

Esta é a primeira build local de teste, não um release distribuível nem Anima Wilds 1.0. A especificação integral segue obrigatória; fases, plataformas, testes e gates pendentes permanecem no Goal. Ao retomar, continuar `arena.vertical_slice` e o restante do caminho crítico registrado em `.agent/state.json`; não substituir o objetivo por este marco.

Evidência de build: `.agent/evidence/local-linux-debug-build-v1.txt`.
