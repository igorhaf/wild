# Benchmark AI v2 — varredura intermediária de anomalias

Esta nota é uma leitura parcial do manifesto em andamento, não o relatório final do laboratório nem aprovação de balanceamento.

## Amostra reproduzível observada

- Manifesto: `.agent/evidence/ai-combat-benchmark-100k-v2-progress.json`; 4.752 partidas completas em 11 lotes de 432. seeds 2026–2036; 0 timeouts. Faltam dezenas de milhares de partidas para a aceitação de 100k.
- Total: azul 2402 / vermelho 2350 (50.55% azul; IC Wilson 95% 49.1–52.0%). Duelos: 1626/3168 vitórias azuis; equipes: 776/1584. O viés agregado de lado está pequeno nesta amostra.

## Sinais preliminares que merecem revisão final

- Classes base (240 exposições cada, apenas duelos): Elementalist 94/264 = 35.6% (IC 95% 30.1–41.6%) e Controller 170/264 = 64.4% (IC 58.4–69.9%). A diferença é grande o bastante para priorizar a auditoria estratificada quando a coleta terminar.
- Elementos base: Nature 112/264 = 42.4% (IC 36.6–48.5%), Earth 152/264 = 57.6% (IC 51.5–63.4%). Tratar como hipótese a confirmar.
- Algumas fusões extremas nesta amostra só têm 42–44 exposições por configuração; não suportam ajuste nem decisão de balanceamento.

## Limites e próxima decisão

- São intervalos marginais sem correção de múltiplas comparações. O próprio runner registra dados por estilo, classe, elemento, fusão, equipamento e confronto; correlação entre estilos, criaturas e loadouts pode explicar parte do sinal.
- Não modificar arena, IA ou conteúdo para reagir a este corte parcial. Continuar a coleta v2 com hashes imutáveis; ao concluir, priorizar auditoria independente de duelos base por classe e elemento, comparar estilos/loadouts e reproduzir as anomalias em pares espelhados antes de qualquer calibração. Se houver edição nos arquivos hashados, iniciar nova coleta versionada para demonstrar o baseline resultante.
- Esta evidência não fecha GATE-07, GATE-08 nem o balanceamento global/humano.
