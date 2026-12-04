# Orçamento parcial de ratings de classe v1

- Regra: 15 pontos entre cinco ratings de classe; cada rating permanece em [1,5]. Projeção determinística `bounded_water_filling` preserva a soma.
- Aplicação: somente no laboratório AI-only, nos loadouts-base, fusões de classe e classe de suporte. O estado da regra entra no hash da simulação.
- Verificação: smoke verifica soma/limites; validator verifica esquema/faixas; matriz 432/432 sem timeout e repetida byte-idêntica.
- Resultado: duelos vermelho 168–120, equipe vermelha 91–53; 112/144 espelhos de duelo invariantes, 48/72 espelhos de equipe inverteram o lado vencedor.
- Exclusões: HP/perfil de espécie, energia, dano base, alcance, recuperação, combos, invulnerabilidade, passivos e sinergias. O jogo ainda não tem modo competitivo normalizado no cliente.
- Status: evidência de uma sub-regra, não comprovação de justiça/ equilíbrio; gates continuam abertos.
- Dados: `competitive-class-capacity-v1.json`; matriz completa em `ai-style-matrix-v1.json`.
