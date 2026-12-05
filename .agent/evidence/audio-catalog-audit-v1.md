# Auditoria inicial de áudio — GATE-15

- Data: 2026-12-04.
- Escopo: seção 42 de PROJECT_SPEC.md. Esta auditoria identifica implementação e lacunas; não aprova GATE-15.
- Base: Godot 4.6.1; 27 WAVs mono PCM 16-bit/22.05 kHz, síntese local determinística e manifesto com hashes/tamanho/fonte. `python3 tools/validate_assets.py` passa.

## Inventário existente

- Música de exploração: Mosslight Theme (16 s), toca em Mosslight Grove.
- Cama de arena: Arena Ambience (8 s), em loop. O arquivo tem caráter de ambiente e não conta como faixa composta no mínimo de 16.
- Efeitos de combate/boss: impacto genérico, aviso e impacto Rootback.
- Minigames: largada/colecionáveis/acertos/gols/bandeiras/ondas/ring-out/expedição; todas as 12 modalidades têm ao menos um efeito original.
- Proveniência: `assets/audio/manifest.json` lista os 27 recursos com caminho, papel, SHA-256, tamanho, gerador e declaração de síntese local sem samples externos.

## Lacunas da especificação

- Faixas musicais compostas: 1 de pelo menos 16. Faltam temas de menu, demais biomas, arenas, chefes, eventos/festivais, minigames e comunidades.
- Cobertura de efeitos incompleta: faltam efeitos identificados para interface, defesa/guarda, esquiva, elementos/fusões/evoluções, vocalizações animais, água/vento/chuva/cavernas e alguns contextos de chefe.
- Não há buses/controles separados para música, efeitos, ambiente e interface. Players usam Master e aplicam volumes locais fixos.
- A duração e existência de um loop não comprovam uma emenda imperceptível; não existe teste quantitativo de fronteira nem revisão auditiva sistemática.
- Os WAVs atuais são mono; faixa dinâmica, volume percebido e audição em diferentes configurações ainda não foram avaliados.

## Plano de unidades

1. Produzir catálogo de pelo menos 16 composições originais estruturadas, cobrindo menu, exploração, biomas, arenas, chefes, eventos, minigames e comunidades; adicionar metadados de andamento, tonalidade, duração, loop e proveniência.
2. Implementar buses/mixagem com sliders independentes para Music, SFX, Ambience e UI, persistindo as preferências localmente.
3. Completar a matriz de efeitos exigidos pela seção 42, integrar a categorias de bus e atualizar manifesto/validadores.
4. Verificar reprodução, limites de pico, loop boundary, reprodutibilidade, controles e todos os contextos antes de avaliar GATE-15.

GATE-15 permanece pendente. Nenhuma qualidade auditiva subjetiva está declarada como aprovada.
