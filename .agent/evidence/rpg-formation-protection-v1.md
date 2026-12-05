# Evidência — formação, proteção e trocas no RPG v1

- Data: 2026-12-04. Subunidade `rpg.formation_protection_v1`, dependente do motor determinístico de turnos 0082.
- A formação utiliza quatro posições nomeadas em duas linhas: frente esquerda/direita e retaguarda esquerda/direita. As espécies do catálogo ocupam a posição correspondente ao slot. Enquanto houver criaturas vivas na linha de frente inimiga, ataques corpo a corpo não podem selecionar a retaguarda; as classes `elementalist` e `sharpshooter` podem. `legal_targets()` expõe a mesma regra para uma futura interface.
- A ação `swap` troca o slot de formação de duas criaturas aliadas vivas. `protect` escolhe um aliado; o próximo golpe inimigo direcionado a ele é interceptado pelo protetor. A proteção expira após ser consumida ou quando o protetor age novamente. Golpes na formação atingem um alvo individual e podem ser protegidos por aliado.
- Ação inválida é validada antes de limpar guardas/proteções ou alterar a ordem; não consome turno. Regras versionadas em `content/rpg_rules.json` v0.2.0. Guarda, cura e cargas são lidas do JSON.

## Verificações reproduzíveis

- `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/rpg-battle-smoke.log --headless --path . --script res://tests/rpg_battle_smoke.gd`: PASS; formação 4×4, restrição de retaguarda, classe de alcance, troca de posições, seleção de protetor, interceptação, expiração, rejeição sem mutação e replays determinísticos 1×1–4×4.
- `make test`: exit 0 após as regras finais; todos os smokes e validadores passaram.
- `GODOT_BIN=godot tools/run-godot-check.sh .agent/logs/audio-effects-smoke.log --headless --path . --script res://tests/audio_effects_smoke.gd`: PASS após limpeza explícita de players transient no teardown. Isso removeu um erro intermitente de recurso em uso observado na primeira execução integral.
- `git diff --check`: PASS.
- SHA-256: `scripts/rpg_battle.gd` `02955685bf22df415b730fab61d705db040fa3e3761ae2f11fffeab4f3f392b8`; `content/rpg_rules.json` `7cb0501dc1f30b32c2424a88dfd51a38d502f4fbd7b021a1314bd091a510a667`; `tests/rpg_battle_smoke.gd` `25f6377a6a21a357b50fd6a79168d7fb77b3b7003a4a9c2880b838d025045896`; `tests/audio_effects_smoke.gd` `10a9384b6a1a064b2aca21ce03c713929d163856c4271f5a7fa7ac0c61493e25`.

## Limites ainda abertos

Sem efeitos de estado, sinergias de classes/elementos, ambiente, habilidades conjuntas, troca ativa de equipe fora da ação de swap, interface visual, seleção/tela de equipes, IA tática, persistência de resultados ou balanceamento estratégico. GATE-10 permanece em progresso.
