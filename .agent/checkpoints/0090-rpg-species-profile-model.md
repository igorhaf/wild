# Checkpoint 0090 — perfis próprios para RPG

- Goal único ativo; unidade `rpg.species_balance_model_v1` concluída.
- `content/rpg_fighter_profiles.json` separa os atributos táticos do RPG do roster usado pela arena. Os quatro perfis começam com valores copiados, sem balanceamento numérico. Validadores testam cobertura exata e limites.
- O estado do motor e ledger schema 2 pinam a versão do perfil para hashes/replays. A matriz v3 reporta por espécie × tamanho × ambiente/slot.
- Duas execuções completas de 3.936 partidas deram hash idêntico `aaa419e452bda40e46628e0018402c1b50129da5ee8bc3388d69fc0c872f4fcd`; 0 timeout/empate; triagem de lado passou. Smokes, validadores e `make test` passaram.
- Evidência `.agent/evidence/rpg-species-profile-model-v1.md`; relatório `.agent/evidence/rpg-battle-balance-v3.json`. GATE-10 permanece parcial; nenhuma espécie foi calibrada.
- Próxima unidade: `rpg.ai_policy_balance_matrix_v1`, comparar três políticas determinísticas diferentes em confrontos espelhados e verificar a persistência dos outliers antes de alterar atributos.
