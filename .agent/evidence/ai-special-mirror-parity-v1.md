# Evidência — paridade de efeitos especiais AI-only v1

Data: 2026-12-05. Godot 4.6.1. Resultado diagnóstico; não aprova equilíbrio nem GATE-05.

## Diferenças corrigidas

- No status elemental `push`, o caminho vermelho usava o sinal inverso e movia o alvo em direção à criatura atacante. O caminho azul o afastava. Para Amber Beetle (Vento), o smoke agora aplica o mesmo empurrão a Ember Fox nos dois lados e compara a posição X canônica resultante; ambos os casos afastam o alvo em 30 px.
- O teste de alcance do especial azul usava `<`, enquanto o vermelho usava `<=`. O azul agora também inclui a fronteira. O smoke põe Amber Beetle em exatamente seu alcance normalizado nos dois lados e exige um acerto de cada lado.
- A ativação do especial AI-only vermelho é aplicada depois de consumir a intenção azul e antes do avanço das fases especiais do tick. O custo/cooldown é aplicado após regen e redução dos cooldowns, no mesmo tick.

## Verificações

- `ai_only_smoke` — PASS, incluindo empurrão espelhado, limite exato de alcance, repetição de replay, estilos e ausência de progresso.
- Trace canônico de três pares, duas execuções byte idênticas; SHA-256 `14a383311a0c69b7a431b527e8e97c322274620f28cd1f65c71aa5737315d11e`.
- Matriz completa, 12/12 concluídas, zero unresolved; duas saídas idênticas (SHA-256 dos logs `05291d3e3efd0689ff6dba92528be0bedfdef90f216c22db02230656d682baa9`), JSON `.agent/evidence/ai-mirror-matrix-v3.json` SHA-256 `4df2d478b0987a5ebb5291de65f13d9fc33ca40880888c512c485f90ecbc7b08`.
- `make test GO=/tmp/anima-go/go/bin/go GODOT=/home/meada/.local/bin/godot` — PASS, saída 0, após todas as alterações desta unidade.

## Resultado residual

- A matriz registra três pares com vencedor de espécie invariável e três com Red vencendo nas duas orientações; esse total não mudou. Os vencedores das partidas específicas Ember Fox × River Otter, Ember Fox × Amber Beetle e River Otter × Amber Beetle continuam Red/Red.
- Nos dois pares com Amber Beetle, a divergência de posição deixou de aparecer primeiro: o trace passa a divergir apenas no estado do especial no tick do impacto/interrupção. Ember Fox × River Otter continua divergindo em HP, estado, posição e métricas no impacto dos especiais. A janela de fase ainda precisa de investigação; esta unidade não identifica a causa das vitórias terminais.
- Nenhum atributo de espécie foi ajustado. GATE-05 e `arena.multifighter_modes` seguem abertos.
