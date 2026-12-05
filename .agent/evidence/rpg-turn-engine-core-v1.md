# Evidência — núcleo determinístico do RPG por turnos v1

- Data: 2026-12-04. Unidade `rpg.turn_engine_core_v1`; primeiro slice de GATE-10, sem declarar o modo estratégico completo.
- `scripts/rpg_battle.gd` carrega `content/rpg_rules.json` e o elenco de combate compartilhado. Inicia confrontos locais de 1×1 a 4×4; constrói atributos a partir dos dados de espécie existentes; ordena iniciativa por velocidade, equipe e slot; valida turno/alvo; resolve golpe, guarda até ser consumida ou próxima ativação, cura com duas cargas por criatura, passagem, nocaute e vitória por eliminação.
- Cada ação produz histórico, estado e SHA-256 reproduzível. Não há aleatoriedade atualmente; a semente é registrada no estado para evolução futura do protocolo.

## Verificações reproduzíveis

- `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/rpg-battle-smoke.log --headless --path . --script res://tests/rpg_battle_smoke.gd`: PASS para 1×1, 2×2, 3×3 e 4×4, incluindo ordem de velocidade, jogador fora de turno, alvos inválidos, guarda, cura limitada, eliminação e sequência idêntica de hashes em replay.
- `make test`: exit 0 com importação, novo smoke RPG, smokes existentes e validadores de assets, áudio, conteúdo e benchmark.
- `git diff --check`: PASS.
- SHA-256: `content/rpg_rules.json` `7663f3ccb65ad8769f16a2d66fbddfe988833e2211fbe879536e3db65414fe7d`; `scripts/rpg_battle.gd` `f484dcb94703e9da0ecc7efc4a3897c405c46becffca2b9baad3cd04bc78cd8c`; `tests/rpg_battle_smoke.gd` `bb516de3d606d4b6efe8105b56c20731be33c68d447c4545f4b4755748ea62b0`.

## Limites desta unidade

Ainda não implementa grade/posições, trocas, proteção de companheiros, status, sinergias elementais ou de classes, efeitos ambientais, ações conjuntas, apresentação visual, fluxo de equipe ou persistência do resultado. O combate usa valores-base PvE atuais e não representa balanceamento estratégico. `GATE-10` permanece em progresso.
