# Evidência — estados e sinergias declarativas do RPG v1

- Data: 2026-12-04. Unidade `rpg.status_synergy_v1`, sobre o motor e formação dos checkpoints 0082/0083. Catálogo de receitas versionado em `content/rpg_synergies.json` 0.1.0; regras do motor em `content/rpg_rules.json` 0.3.0.
- Receitas elementais usam elementos dos companheiros: fogo+vento (`cinder_squall`) causa bônus e `burn`; água+vento (`riptide_mist`) causa bônus e `dampened`. Receita de classe guardião+místico (`roottide_bulwark`) cura e concede guarda. Receitas indicam alvo, custo de energia e carga por criatura; `available_synergies()` só expõe receitas com parceiro vivo, energia e carga disponíveis, e `legal_targets()` respeita equipe/formação.
- `burn` aplica 4 de dano no início das próximas duas ativações do alvo. `dampened` reduz em 3 os próximos dois golpes do alvo. Refresh de mesmo status mantém o maior tempo restante em vez de acumular cópias. Cada disparo/tick é serializado no histórico e incluído no SHA-256 do estado.
- `rpg_battle_smoke` valida custo/carga, formação, combo, status e tick, proteção/expiração, cura/guarda de classe e replay determinístico idêntico da sequência elemental. `make test` integral final terminou com exit 0; os validadores e smokes existentes passaram.
- `audio_effects_smoke` continua mostrando um aviso não fatal de instância ObjectDB na saída, sem erro de recurso, após o teardown explícito dos players. O wrapper e a suíte completa terminaram com sucesso; não foi usada essa execução para afirmar limpeza auditada de todos os objetos do motor.
- SHA-256: `content/rpg_rules.json` `cdc03ae105dcfa7f21556de4e965ca8a223482e9b8b016937321c1668e99e7c8`; `content/rpg_synergies.json` `e13137574e4d87c7c447005368c3c3d8d959256b2488062f6567f60fd74c1a4b`; `scripts/rpg_battle.gd` `927cbfe8bcb696e750e76967b0d0847bae4f9005a73f78ae06546d5775737c7c`; `tests/rpg_battle_smoke.gd` `40d77cf9e96221dbb6a6e797e14d29e94960eccf8849b11be1cce85392abc72d`; `tests/audio_effects_smoke.gd` `10a9384b6a1a064b2aca21ce03c713929d163856c4271f5a7fa7ac0c61493e25`.

## Limites ainda abertos

Três receitas de exemplo não cobrem todas as sinergias ou as 66 fusões do catálogo. Os dois estados são protótipos de regra, sem balanceamento estratégico comprovado. Efeitos ambientais, ações conjuntas, IA tática, tela jogável, persistência de resultado e gate 10 permanecem pendentes.
