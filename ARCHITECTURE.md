# Arquitetura — decisões iniciais

- Engine: Godot 4 estável; confirmar versão disponível antes do bootstrap.
- Cliente: projeto Godot 2D, cenas e recursos versionados no repositório.
- Linguagem de gameplay: GDScript inicialmente, salvo evidência técnica em contrário.
- Servidor, persistência, rede e conteúdo serão definidos em documentos de fase própria antes de sua implementação.
- Recursos gerados devem ser locais, versionados e funcionar sem serviços externos durante o jogo.
- Interfaces entre domínio, simulação e apresentação devem permitir modo offline e testes determinísticos.

Decisões e revisões ficam em `DECISIONS.md`.
