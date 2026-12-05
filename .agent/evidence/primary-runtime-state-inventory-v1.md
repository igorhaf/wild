# Auditoria — estado restante da arena (unidade 0121)

- Data: 2026-12-05.
- Escopo: inventário estático de declarações de estado em `scripts/arena.gd:23–760`, chamadas/consumidores e snapshot/hash em `scripts/arena.gd:1520–1725`; nenhuma mudança de gameplay nesta unidade.
- Estado canônico individual: os campos HP/energia, espécie, engajamento, classes/fusões, movimento físico, fases de ataque/especial, impacto, status, stacks, cooldowns, facing e animação dos combatentes primários já são registros por lutador. Os nomes `player_*`/`rival_*` correspondentes são aliases de compatibilidade.
- Entrada de controle: `player_input_direction`, `player_run_requested` e `guard_requested` são capturados por tick e persistidos no `command_log`; são intenção de entrada, não estado duradouro do lutador. `player_is_moving` é derivado do vetor de entrada e usado para movimento/animação.
- Estado global compartilhado de simulação: `simulation_tick`, `hitstop_ticks_remaining`, projectiles, fim da partida e marcadores temporais de modalidades; sobrevivência (`survival_wave_*`), chefe (`boss_*`) e treino (`training_*`) pertencem aos sistemas de modo, não ao primário comum.
- Orquestração/configuração: tamanho da equipe, FFA, survival, treino, coop boss, AI-only, casual/free, regras competitivas, torneio/trial, matchmaking, roster e telemetria. Agentes/trace e posições de snapshot são auxiliares da lógica AI-only/benchmark.
- Apresentação/derivados: nós/sprites/UI, partículas, efeitos, texto, barras, contadores de áudio/visual e temporizadores de animação que não participam do hash quando dependem do relógio de renderização.
- Achado acionável: `guard_input_held` (declaração na linha 324 no estado auditado) persiste entre ticks e é consultado antes de ser sobrescrito para obter `guard_just_pressed`; essa borda abre a janela de contra (`counter_window_timer`). O campo é atualizado inclusive antes do retorno por hitstop, é limpo no reset e ainda não entra em `_simulation_state_hash` nem pertence ao registro primário.
- Próxima unidade delimitada: migrar somente essa trava de entrada para o registro do primário azul, incluir na assinatura determinística e testar borda, hold, release, hitstop e reset, preservando a ordem atual do tick.
- Limite: auditoria estática; não valida a completude de todos os modos nem muda gates. GATE-08 permanece aberto.
