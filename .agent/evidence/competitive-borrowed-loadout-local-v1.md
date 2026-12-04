# Loadout competitivo emprestado — protótipo local

Data: 2026-12-04  
Ruleset: `content/competitive_trial_rules.json` v0.1.0  
Matriz v19 SHA-256: `787b0d54f74eb3ed7065563b64c54d241ba37b5d2df95b62e5827cfc0a8a4b2e`  
Captura OpenGL 1280×720 SHA-256: `ffce9d6a91ea483c678042a6bd5ce327c1a4f811336a6c9bd3b66fafce5396dc`

## Implementação

A arena ganhou um botão **COMPETE** separado do torneio de exibição. O jogador escolhe qualquer um dos quatro animais iniciais, uma das 12 classes-base e um dos 12 elementos-base, sem depender de XP ou propriedade desbloqueada. A IA recebe a mesma combinação emprestada de classe e elemento; as duas espécies e os dois lados passam pelo vetor unificado de 15 ratings/45 pontos. A partida é humana contra agente local real, e usa o dano, mobilidade, cura, energia e demais valores normalizados de ambos os lutadores.

O trial desativa fusões/evolução e progresso. Não concede XP, vitórias de perfil ou mudança de rating. O botão permite sair da luta e restaura roster, criatura selecionada e tamanho de equipe anteriores. O ruleset é público e marcado como protótipo não ranqueado. O torneio público existente continua sendo uma exibição distinta.

## Verificação

`competitive_borrowed_loadout_smoke` confirma o draft, as opções disponíveis, configuração espelhada, 15 dimensões com limites 1–5 e soma 45 nos dois lados, saúde/energia iniciais, combate humano/IA real, isolamento do perfil e restauração ao sair. `make test`, validadores de assets/conteúdo e duas execuções completas de `make benchmark-styles` passaram. A matriz repetiu byte a byte: 432/432 partidas, 288 duelos + 144 equipes, zero resultados pendentes; hash `787b0d54f74eb3ed7065563b64c54d241ba37b5d2df95b62e5827cfc0a8a4b2e`.

Captura renderizada inspecionada em `.agent/evidence/arena-competitive-loadout-1280x720.png`.

## Limites

Este é um trial local não ranqueado, não os modos competitivos completos. O draft ainda não oferece fusões; equipamento e progressão não alimentam o orçamento; não há matchmaking casual/online, servidor autoritativo, ranking ou aprovação de balanceamento. A matriz continua com vantagem vermelha e 32/144 espelhos laterais divergentes. Nenhum gate da especificação foi aprovado.

## Regressão de restauração

A primeira tentativa de reforçar a restauração encontrou que `_reset_match()` limpa flags de fusão/evolução. A restauração foi movida para depois do reset; o smoke agora define fusões prévias e confirma que elas voltam após sair. O `make test` completo foi executado novamente e passou.
