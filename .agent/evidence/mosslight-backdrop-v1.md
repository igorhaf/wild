# Mosslight Grove — cenário artístico v1

Data: 2026-12-04. Escopo desta unidade: substituir os tiles e árvores primitivas que cobriam a área principal da cena de exploração, sem substituir o gerador determinístico além da placa ilustrada.

## Implementação

- Fonte gerada originalmente para o projeto e arquivada em `assets/backgrounds/mosslight-grove-source.png` (1672×941).
- `make regenerate-background` (`tools/process_mosslight_background.py`) aplica resize Lanczos, quantização MEDIANCUT com dithering Floyd–Steinberg e exporta `assets/backgrounds/mosslight-grove-background.png` em 640×360 RGB, com 96 cores únicas.
- A proveniência em `assets/backgrounds/mosslight-grove.provenance.json` registra hashes, pipeline, resumo do prompt e status de licença.
- `scripts/exploration.gd` desenha a imagem atrás dos personagens, suprime tiles que se sobreporiam à placa e alinha o acesso à arena ao portal em `(232, -100)`.

## Verificações

- Duas execuções do processador produziram o mesmo hash de saída: `e0b8508c0f2589643f7e6da9bec2dfb719a4f005b4c94b687afcd112c91c0db1`.
- `make import` — passou; o recurso de imagem foi importado pelo Godot 4.6.1.
- `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/exploration-background-smoke.log --headless --path . --script res://tests/exploration_smoke.gd` — passou: criatura, NPC, câmera, seleção compartilhada, tiles determinísticas, movimento, nova placa e alcance do portal.
- `python3 tools/validate_assets.py` — passou com checagem da fonte, gerador, dimensões, cores e hash final.
- Captura real via OpenGL em `.agent/evidence/exploration-mosslight-1280x720.png`, revisada visualmente: bosque e criaturas ficam legíveis; o rótulo coincide com o portal. SHA-256 `b7511cd1ec0b76e4798857c0cd55699fb465948cb2c21f39248c8a2fb34e8835`.

Uma tentativa inicial do smoke ocorreu antes da importação da nova imagem e falhou porque o Godot ainda não tinha criado o recurso importado. `make import` foi executado e o smoke foi repetido com sucesso. Não foi executado `make test` integral nesta unidade: a campanha de 100.000 combates está ativa e paralelizar a suíte poderia afetar o limite por lote. A suíte focal da cena e o validador passaram.

## Limites e licença

Esta unidade não atende a exigência global de cenários por bioma, variações, elementos ambientais animados nem inspeção artística completa. A imagem foi criada pelo gerador disponível no Codex sem imagem de terceiros fornecida; os Termos de Uso da OpenAI consultados em 2026-12-04 dizem que, entre usuário e OpenAI e na medida permitida por lei, o usuário possui o Output; também registram que outputs podem não ser únicos e que o usuário responde pelo uso legal. A licença de redistribuição do projeto ainda não foi definida. Fonte: https://openai.com/policies/terms-of-use/. Nenhum gate global foi aprovado.
