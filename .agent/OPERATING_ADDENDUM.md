# Adendo operacional prioritário — Anima Wilds

Este adendo aplica a aceleração autônoma solicitada pelo proprietário ao Goal existente. Não cria um Goal separado, reinicia o trabalho nem altera conceito, arquitetura central ou aceitação. `PROJECT_SPEC.md` permanece canônico; todos os seus requisitos continuam obrigatórios. O esclarecimento anterior do proprietário sobre segurança proporcional continua registrado na seção 41.

O texto integral do primeiro adendo prioritário está preservado em `.agent/OPERATING_ADDENDUM_I.md`.
O texto integral do segundo adendo prioritário está preservado em `.agent/OPERATING_ADDENDUM_II.md`; suas diretivas complementam este resumo.
O terceiro adendo prioritário sobre reutilização, contratos e prevenção de retrabalho está preservado em `.agent/OPERATING_ADDENDUM_III.md`.
O quarto adendo prioritário sobre auto-otimização contextual, medições honestas e redução de overhead está preservado em `.agent/OPERATING_ADDENDUM_IV.md`.

Os quatro textos originais estão preservados. Esta política compacta consolida as instruções sobrepostas: manter o Goal e gates integrais; recuperar só o contexto da unidade; escolher tarefas pela dependência/caminho crítico; reutilizar implementações e evidências válidas por hash; medir ganhos e custo antes de automatizar; validar em camadas proporcionais; e corrigir/reverter otimizações sem benefício líquido. Este índice não substitui `PROJECT_SPEC.md`, contratos de domínio nem os critérios das tarefas.

## Execução orientada a dependências

- Use `.agent/tasks.json` como inventário incremental; represente dependências verdadeiras, mantenha em paralelo somente tarefas independentes e seguras, e atualize o caminho crítico/ação seguinte sem criar fases de planejamento prolongadas.
- Priorize arena como núcleo central. Não espere fechar uma fase para avançar outra linha independente.
- Linhas de produção subordinadas ao único Goal: combate; arte; progressão/conteúdo; servidor/multiplayer; mundo/exploração; RPG/minigames/ferramentas comunitárias; áudio; qualidade/distribuição.
- Delegue tarefas delimitadas a subagentes quando disponíveis e úteis. Defina arquivos exclusivos, contratos e critérios; não permita edição concorrente dos mesmos arquivos. O agente principal integra e valida cada resultado. Se a delegação não estiver disponível, use lotes de trabalho locais em paralelo quando seguros.

## Dados, arte e automação

- Prefira motores reutilizáveis, dados declarativos e geradores para conteúdo repetitivo, mantendo diferenciação funcional, anatômica e visual.
- Processe recursos em lotes incrementais, reutilize bases aprovadas e regenere somente o escopo alterado e dependências afetadas. Reserve inspeções integrais para gates/final.
- Automatize validação, simulação, benchmarks, inventário, hashes e atualização de evidências quando isso reduzir trabalho repetitivo.
- Reutilize cache apenas quando ferramentas, entradas e dependências tiverem os mesmos hashes; invalide após alterações relevantes.

## Testes, recursos e integração

- Nível 1: teste focado da unidade. Nível 2: integração dos módulos e contratos afetados. Nível 3: regressão ampla em checkpoints. Nível 4: suíte integral, benchmarks, jornadas e gates antes da entrega.
- Rode tarefas de teste independentes em paralelo quando não disputarem arquivos, processos ou recursos. Não omita testes obrigatórios e não use uma verificação estreita para aprovar critério amplo.
- Detecte processos existentes antes de iniciar trabalhos concorrentes. Preserve processos e arquivos preexistentes; evite saturação de memória, duplicação e compilações conflitantes.
- Antes de baixar/instalar ferramenta de desenvolvimento, confira primeiro os caminhos locais já documentados e suas versões; use caminho absoluto se só faltar no `PATH` (Go 1.27.4 já estava disponível localmente nesta retomada).
- Registre somente ganhos medidos. Mantenha builds internos jogáveis, preparando exportação e distribuição com antecedência; não publique nem faça push sem autorização.

## Persistência e comunicação

- Use buscas direcionadas, diffs e índices; não releia nem reescreva arquivos inalterados sem necessidade. Logs extensos ficam em evidências, com resumo curto nos documentos operacionais.
- Em cada unidade, atualize critérios/dependências, implementação, progresso, retomada, estado, checkpoint e evidências reproduzíveis.
- Não aprove gates sem evidência. Não use placeholders para satisfazer conteúdo e não reduza quantidades, qualidade, funcionalidades ou escopo para acelerar.
- Continue autonomamente até que a auditoria integral prove todos os requisitos e executáveis finais estejam disponíveis; mantenha o Goal ativo antes disso.
- Use execução determinística/por lotes onde houver benefício líquido, cache por identidade real de entradas, validação automática com autocorreção segura e simulação sem render quando use o mesmo núcleo de regras. Meça ganhos; 50–70% é meta, nunca resultado presumido.
- Classifique tarefas incrementalmente como determinísticas, parametrizáveis, paralelizáveis, criativas ou críticas. Priorize arena, motor de combate, progressão, criaturas, fusões, integração gráfica, multiplayer, persistência e empacotamento; geração não deve bloquear sistemas utilizáveis.
- Prefira testes focados, integração e regressão ampla em checkpoints, guardando a validação integral obrigatória para a entrega. Use geração visual especializada só quando adequada, inspecione amostras por família e nunca conte recolorações/variantes superficiais como arquétipos completos.
- Antes de construir componente novo, procure implementação local, API nativa, biblioteca/dependência já fixada e contratos/testes existentes; faça isso proporcionalmente à complexidade. Reuse/adapte quando reduzir o custo total sem degradar qualidade, licença, integridade do multiplayer ou arquitetura. Não faça refatoração estética de componente estável.
- Defina interfaces mínimas antes de dividir trabalho concorrente. Faça uma unidade representativa completa antes de escalar geradores, verifique consumidores e dependências antes de alterar schemas/contratos e preserve bases aprovadas com hashes, manifestos e checkpoints.
- No checkpoint, ajuste estratégia somente para gargalos observados no caminho crítico. Compare custos/benefícios com dados existentes; declare ganhos como medidos, estimados ou desconhecidos, nunca presuma os 50–70% de meta anteriores nem some ganhos teóricos. Reuse `.agent/dependencies.json`, decisões, reports e logs existentes; não crie dashboards/sistemas paralelos. Realoque agentes e processos conforme benefício/concorrência, valide integração e registre falhas corrigidas uma vez.
- Observação operacional deste checkpoint: runner v4 executa lotes Godot seriais (~um núcleo), enquanto processos Godot longos já existentes elevam contenção e podem causar timeout em smokes E2E. Manter o benchmark íntegro; executar testes focados e concorrentes apenas quando recursos/arquivos forem independentes. Uma colisão de kind entre AW v1 e v3 foi diagnosticada por E2E, corrigida com validação por versão e comprovada no rerun; não se atribuiu a falha à contenção.
