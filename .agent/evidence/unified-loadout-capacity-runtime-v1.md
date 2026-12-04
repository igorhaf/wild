# Runtime de capacidade unificada por loadout

Data: 2026-12-04
Matriz v18 SHA-256: `5dd3fb1656968b124fe8f4733ae6636d1f2b2e2391ea1f1609b0a351bbb2af0e`

## Resultado

O laboratório AI-only cria um único orçamento de 45 pontos por combatente e mapeia os 15 ratings configurados para os efeitos de combate existentes. Cada lado e todos os perfis usados na equipe passam pelo normalizador; os pools parciais legados não são aplicados nesta matriz. Os smokes conferem limites, total, determinismo e efeitos de vida, energia, dano, mobilidade, defesa, alcance, controle, recuperação, combo, invulnerabilidade, cura, sinergia e passivos.

Fontes verificadas: espécie, classe, elemento e fusões de classe/elemento. Equipamento e progressão ainda não são fontes do vetor. O cliente competitivo ainda não entrega loadouts emprestados.

## Evidência

- `make test`: passou; importação Godot, smokes de gameplay, validadores de assets e conteúdo.
- `unified_capacity_runtime_smoke`: passou com vetor aplicado, fusões e hash estável.
- `competitive_capacity_smoke`: passou com neutralidade, limites, soma e determinismo.
- `make benchmark-styles`: duas execuções idênticas, 432/432 partidas completas, zero pendências; SHA-256 `5dd3fb1656968b124fe8f4733ae6636d1f2b2e2391ea1f1609b0a351bbb2af0e`.
- Combates: 288 duelos e 144 lutas de equipe. Vitórias: duelos 168 vermelho/120 azul; equipe 92 vermelho/52 azul. Houve 32 espelhos laterais divergentes.

Os resultados continuam diagnósticos. Não há aprovação de balanceamento ou gate da especificação. O projeto permanece ativo e em desenvolvimento.
