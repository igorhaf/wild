# Arquitetura — decisões iniciais

- Engine: Godot 4 estável; confirmar versão disponível antes do bootstrap.
- Cliente: projeto Godot 2D, cenas e recursos versionados no repositório.
- Linguagem do cliente: GDScript tipado.
- Núcleo autoritativo do servidor: Go estável.
- Persistência inicial: SQLite para dados locais e servidores pequenos; manter caminho de migração a PostgreSQL.
- Servidor, persistência, rede e conteúdo serão definidos em documentos de fase própria antes de sua implementação.
- Recursos gerados devem ser locais, versionados e funcionar sem serviços externos durante o jogo.
- Interfaces entre domínio, simulação e apresentação devem permitir modo offline e testes determinísticos.
- `GameState` mantém a criatura selecionada durante a troca entre arena e exploração. `ProfileStore` mantém progressão local versionada; nenhum dos dois é autoridade para rankings ou partidas online.

Decisões e revisões ficam em `DECISIONS.md`.
