# Progresso

## 2026-12-03

- Goal único nativo criado e ativo.
- Especificação integral copiada para `PROJECT_SPEC.md` (80.307 bytes; SHA-256 `9735540430b82d34cca8588da594d162914739f03b1c25d7393812a7bfa331b6`).
- Confirmado diretório sem código preexistente e sem repositório Git.
- Fase 0 concluída localmente: Git iniciado, documentação persistente, Godot 4.6.1 confirmado e bootstrap 2D importado.
- Primeiro slice funcional de arena implementado; quatro criaturas-base produzidas/derivadas, todas selecionáveis no combate.
- Teste automatizado da arena passou para configuração, seleção das quatro criaturas (Q), aproximação da IA, esquiva, golpe, habilidade especial, resultado e revanche. Um erro de sintaxe durante a implementação foi corrigido antes do último teste aprovado.
- Hit/hurt boxes determinísticas agora verificam direção, alcance e profundidade; a IA usa a mesma regra. A esquiva concede invulnerabilidade breve e acertos mostram flash. `make test` passou cobrindo os casos.
- Máquina de estados visuais adicionada e coberta pelo teste: idle, movimento, ataque, esquiva, hit e nocaute, incluindo retorno a estado ativo na revanche. Os estados atuais transformam um único sprite, ainda sem spritesheets de animação.
- Capturas reais renderizadas em 960×540, 1280×720 e 1920×1080 e inspecionadas; evidências em `.agent/evidence/`.
- O Goal geral continua ativo. GATE-01 ainda exige pipeline de build realmente reproduzível; GATE-02 e os demais permanecem em progresso.
- Catálogos de combate em JSON agora contêm 12 classes, 12 elementos, quatro perfis jogáveis e todas as 66 combinações não ordenadas para cada sistema de fusão; gerador determinístico e validador verificam as matrizes e seus hashes.
- A arena lê os perfis declarativamente. F/G ativam fusões; atributos modificam dano, movimento e recarga, e o golpe elemental executa estados. Teste cobre Magma (queimadura e desequilíbrio) e Névoa (lentidão e empurrão). `make test` passou com importação, arena, ativos e conteúdo.
- Nova captura renderizada do HUD foi inspecionada em `.agent/evidence/arena-content-1280x720.png` (1280×720). A cena atual ainda não cumpre toda a prova de qualidade visual da especificação.
- `arena.combat_content_catalog`, arte de evolução, XP local e a cena-grove estão registrados como subitens concluídos. `arena.vertical_slice` continua em progresso: faltam evolução ramificada, comportamentos distintos e balanceados em toda a matriz, animações por frames e polimento de iluminação/áudio.
- Produzi e integrei as evoluções Cindercrest (raposa) e Bramblefort (texugo), com alpha, fontes/prompt/hashes e normalização determinística 512×512. As formas ficam selecionáveis com V a partir do nível 10; o smoke test valida sprite, nome e bloqueio até atingir nível. Capturas OpenGL inspecionadas: `.agent/evidence/arena-cindercrest-1280x720.png` e `arena-bramblefort-1280x720.png`.
- Teste novamente passou após a integração: import Godot, smoke de arena, validação dos seis sprites de criaturas, dois áudios e pipelines, e validação dos catálogos. Evoluções ramificadas e mudanças de capacidades continuam pendentes.
- A primeira fatia de progressão individual está integrada: partidas ativas concedem XP, vitórias acrescentam bônus, nível sobe até 100, perfil local preserva XP/nível/partidas/vitórias, e a evolução da raposa/texugo fica selecionável a partir do nível 10. Smoke test verifica bloqueio pré-requisito, desbloqueio, salvamento e recarga usando arquivo isolado removido ao final.
- Ajustei a captura para exibir a linha de nível no céu livre, sem cobrir os personagens. Capturas foram refeitas e revisadas depois da mudança.
- `scenes/exploration.tscn` oferece o bosque Mosslight: tiles determinísticos em coordenadas mundiais, câmera seguindo a criatura, troca de elenco compartilhada entre cenas, portal de arena e texugo errante. T alterna entre bosque e arena rápida; Enter abre o portal próximo.
- `exploration_smoke` passou verificando tile repetível, movimento, seleção preservada, proximidade do portal e movimento autônomo do NPC. A captura OpenGL `.agent/evidence/exploration-mosslight-1280x720.png` foi inspecionada; o cenário ainda é protótipo, sem biomas, streaming ou persistência ambiental.
- O último `make test` passou com os três smoke tests (`arena`, `exploration`, `scene_flow`), importação Godot, validação de arte/proveniência e matrizes 66+66 de fusão. O fluxo arena → bosque → arena preserva a criatura selecionada.
- As 12 classes receberam mecânicas especiais únicas, consumidas pelo combate e herdadas em pares pela fusão: proteção, marca, cura, controle, alcance, esquiva, impulso e demais assinaturas do catálogo. `class_mechanics_smoke` confere os efeitos e a interação de alcance Elementalista+Atirador. O `make test` completo passou após a integração. Os valores ainda não estão balanceados e as matrizes completas de fusão continuam pendentes.
