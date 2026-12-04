# Checkpoint 0025 — doze estilos de agente e runner rápido

Date: 2026-12-04  
Implementation commit: `06adf55`

## Entregue

- As doze categorias de agente citadas na especificação têm políticas de decisão conectadas ao duelo AI-only.
- `combo_specialist` pode iniciar uma cadeia após um acerto conectado na janela válida, nos lados azul e vermelho; estado da cadeia vermelha entrou no hash determinístico.
- O runner reutiliza uma cena de arena e `combat_benchmark_fast_mode` desativa gravação por tick, HUD, áudio, partículas e telemetria em disco para benchmark. O resolver de combate continua igual.
- Matriz de 12 estilos × 6 pares do elenco × 2 lados = 144 partidas completas.

## Verificação

- Duas execuções atuais da matriz: 144/144 completa, zero timeout, relatório idêntico; SHA-256 `336be00be6485cb291b061aa959047f30dbbee6e17a19e57ba4e130eb3d88ba8`.
- 58/72 pares laterais invariantes; 14 divergentes. Vitórias observadas: Amber 66, Ember 47, River 28, Moss 3.
- `ai_only_smoke`: doze estilos resolvem o duelo; combo conectado verificado para ambos os lados; fast mode comparado com execução normal por telemetria e hash final.
- `make test`: PASS — import Godot, onze smokes de gameplay e validadores de arte/proveniência e conteúdo.

## Limites

A matriz ainda usa quatro espécies com loadout padrão. O suporte não usa papéis/alvos de equipe; longa distância não tem ataque de projétil implementado; as políticas técnica, controle e adaptativa são heurísticas iniciais. Não foram executadas 100.000 partidas, estratos de classe/elemento/fusão/progressão, intervalos de confiança ou análise completa de anomalias. Viés de criatura e assimetria lateral seguem abertos; nenhum gate foi aprovado. O resto do Goal permanece obrigatório.
