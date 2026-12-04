# Efeitos de atributos de classe v1

- Defesa reduz dano recebido em 4% por ponto acima do rating neutro 3; rating 1 aumenta dano em 8%, rating 5 reduz em 8%.
- Controle modifica duração de status em 5% por ponto a partir do rating 3; valores limitados pelos multiplicadores gerais 0,8–1,2.
- Suporte modifica cura em 5% por ponto a partir do rating 3; valores limitados pelos mesmos multiplicadores.
- Ataque e mobilidade já incidiam sobre dano e velocidade; as fusões consultam seus atributos combinados.
- Configuração versionável em `content/combat_tuning.json`; validação de faixas em `tools/validate_content.py`.
- Smokes verificam fórmulas, dano recebido, duração de controle, cura de suporte em equipe, efeitos especiais e impacto no stagger.
- A matriz após a mudança concluiu 432/432 partidas duas vezes com SHA-256 `51d0b16e8d81bcda8bfdd97ed6af8f882a7457051d41abb745e586b11f0fcb76`.
- Limite: coeficientes são protótipos. A equipe ainda mostra 92 vitórias vermelhas/52 azuis e o duelo 168/120; nenhum gate de equilíbrio ou normalização competitiva passou. Energia e várias dimensões da especificação ainda não existem no combate.
