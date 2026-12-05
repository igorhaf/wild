# ADENDO PRIORITÁRIO III — ANIMA WILDS
## REUTILIZAÇÃO TECNOLÓGICA, UNIFICAÇÃO DE MECÂNICAS E ELIMINAÇÃO DE RETRABALHO

### 1. Continuidade operacional

Este adendo complementa o GOAL original, o adendo artístico e os adendos anteriores de aceleração.

Não crie outro Goal.

Não reinicie o desenvolvimento.

Não descarte implementações válidas.

Não reduza o escopo, a qualidade ou os critérios de aceitação.

Aplique as novas estratégias exclusivamente onde apresentarem benefício líquido para a conclusão do trabalho restante.

O objetivo é eliminar a necessidade de desenvolver componentes desnecessariamente, impedir duplicações e reduzir a probabilidade de retrabalho.

### 2. Política de reutilização prioritária

Antes de implementar um componente, verifique, de maneira proporcional à sua complexidade, se a necessidade pode ser atendida por:

1. Código já existente no repositório.
2. Componentes internos reutilizáveis.
3. Funcionalidades nativas do Godot.
4. Bibliotecas padrão do Go.
5. Dependências já instaladas.
6. Componentes open source compatíveis.
7. Adaptação de implementações existentes.
8. Composição de comportamentos declarativos.
9. Implementação original.

Não desenvolva do zero aquilo que pode ser reutilizado com qualidade equivalente ou superior e menor custo total.

Não transforme essa verificação em pesquisa prolongada para tarefas triviais.

### 3. Reaproveitamento estratégico de projetos open source

Quando houver benefício concreto, pesquise componentes open source maduros para necessidades ainda não atendidas, especialmente:

- Navegação e pathfinding.
- Máquinas de estados.
- Behavior trees.
- Inteligência artificial de NPCs.
- Geração procedural.
- Sistemas de inventário.
- Gerenciamento de atributos.
- Sistemas de efeitos.
- Partículas.
- Animação 2D.
- Serialização.
- Multiplayer.
- Reconciliação de estados.
- Replays.
- Persistência.
- Interfaces.
- Acessibilidade.
- Internacionalização.
- Editores de conteúdo.
- Minigames.
- Testes automatizados.
- Empacotamento.

Avalie cada candidato considerando:

- Compatibilidade arquitetural.
- Licenciamento.
- Segurança.
- Maturidade.
- Desempenho.
- Dependências transitivas.
- Portabilidade.
- Facilidade de manutenção.
- Tempo de integração.
- Benefício líquido comparado à implementação própria.

Priorize componentes pequenos, maduros, auditáveis e substituíveis.

Não importe engines completas ou frameworks extensos quando apenas uma funcionalidade específica for necessária.

Fixe versões e hashes quando aplicável.

Não execute scripts externos desconhecidos sem verificar sua procedência e comportamento.

### 4. Preservação do licenciamento e identidade do projeto

Respeite integralmente o licenciamento AGPLv3 previsto para o código e CC BY 4.0 para recursos originais, quando juridicamente aplicável.

Verifique a compatibilidade efetiva das licenças dos componentes incorporados.

Preserve avisos legais, créditos, atribuições e obrigações de distribuição.

Atualize os inventários de dependências, recursos e licenças existentes.

Não utilize código ou recursos sem autorização adequada.

Não importe personagens, músicas, sprites, mapas ou outros recursos proprietários de jogos comerciais.

As referências externas não deverão comprometer a identidade original do Anima Wilds.

### 5. Unificação das mecânicas fundamentais

Consolide, quando vantajoso, um núcleo compartilhado de regras capaz de atender diferentes modalidades do jogo.

Identifique oportunidades de reutilização entre:

- Arena em tempo real.
- RPG estratégico 4x4.
- Mundo aberto.
- Combates contra chefes.
- Eventos cooperativos.
- Minigames aplicáveis.
- Laboratório de combate.
- Replays.
- Simulações automatizadas.

Compartilhe, conforme compatibilidade:

- Atributos.
- Experiência individual.
- Progressão.
- Evolução.
- Classes.
- Poderes.
- Fusões.
- Equipamentos.
- Efeitos.
- Resistências.
- Estados temporários.
- Regras de dano.
- Regras de cura.
- Regras de recompensa.
- Modificadores.
- Persistência.
- Identificadores.
- Definições de conteúdo.

Mantenha adaptadores específicos para as diferenças de execução entre modalidades.

Não obrigue sistemas com necessidades fundamentalmente distintas a utilizar uma abstração inadequada.

Não refatore componentes já concluídos apenas para obter uniformidade estética do código.

### 6. Autoridade de regras e consistência entre cliente e servidor

Preserve o Go como núcleo autoritativo de servidor e simulação, conforme a arquitetura original.

Preserve o Godot 4 e GDScript tipado como tecnologias centrais do cliente.

Evite implementações independentes e divergentes da mesma regra de negócio.

Utilize, quando adequado:

- Schemas compartilhados.
- Definições declarativas.
- Código gerado.
- Vetores de teste comuns.
- Testes de contrato.
- Fixtures compartilhadas.
- Seeds reproduzíveis.
- Testes de conformidade.

Garanta consistência entre simulação autoritativa, previsão do cliente, replays e laboratório de combate.

Não comprometa a segurança do multiplayer para simplificar a implementação.

### 7. Composição de comportamentos

Priorize composição sobre multiplicação desnecessária de implementações.

Construa unidades reutilizáveis de comportamento para representar:

- Dano direto.
- Dano contínuo.
- Projéteis.
- Áreas de efeito.
- Escudos.
- Cura.
- Mobilidade.
- Controle.
- Invocação.
- Transformação.
- Modificadores.
- Interações elementais.
- Reações em cadeia.
- Combos.
- Efeitos condicionais.

Utilize combinações dessas unidades para implementar classes, poderes, habilidades, evoluções e fusões.

Permita implementações especializadas quando necessárias para produzir mecânicas realmente distintas.

Não force todos os poderes a funcionarem como simples variações numéricas de um mesmo comportamento.

### 8. Geração combinatória inteligente

Aproveite a diversidade combinatória prevista no DNA digital, nas classes e nos poderes.

Evite armazenar ou implementar individualmente combinações que possam ser produzidas corretamente por composição local.

Centralize regras de compatibilidade, exclusão, sinergia e diferenciação.

Garanta que todas as combinações obrigatórias sejam acessíveis, funcionais, reproduzíveis e verificáveis.

Utilize geração sob demanda quando apresentar vantagens de desempenho e armazenamento.

Não substitua conteúdo explicitamente obrigatório por possibilidades teóricas jamais implementadas ou testadas.

### 9. Desenvolvimento por contratos

Antes de iniciar trabalhos concorrentes que dependam de interfaces compartilhadas, estabeleça contratos mínimos verificáveis.

Priorize:

- Formatos de recursos.
- Estruturas de dados.
- Protocolos de rede.
- Identificadores.
- Interfaces de módulos.
- Estados de simulação.
- Eventos.
- Persistência.
- Versionamento.
- Critérios de aceitação.

Valide automaticamente a compatibilidade dos consumidores.

Evite contratos excessivamente detalhados para funcionalidades ainda experimentais.

Quando um contrato precisar mudar, identifique os impactos e atualize seus consumidores de forma coordenada.

### 10. Validação antecipada por unidades representativas

Antes de expandir qualquer pipeline para produção massiva, valide uma unidade representativa completa.

A unidade deverá percorrer todas as etapas necessárias:

- Definição.
- Geração.
- Implementação.
- Integração.
- Execução.
- Validação.
- Correção.
- Registro de evidências.

Aplique esse princípio a criaturas, animações, poderes, classes, fusões, biomas, NPCs, chefes, multiplayer, interfaces e demais sistemas de produção repetitiva.

Preserve integralmente a vertical slice artística obrigatória prevista no adendo artístico original.

Somente amplie a produção quando o processo representativo demonstrar qualidade e funcionamento suficientes.

### 11. Detecção antecipada de incompatibilidades

Utilize verificações automatizadas para identificar problemas antes que se propaguem.

Priorize:

- Alterações incompatíveis de schemas.
- Mudanças de protocolo.
- Referências quebradas.
- Divergências entre cliente e servidor.
- Incompatibilidades de animação.
- Inconsistências de atributos.
- Dependências circulares.
- Recursos incompatíveis.
- Regressões de desempenho.
- Problemas de exportação.
- Vulnerabilidades.

Execute verificações rápidas durante o desenvolvimento e verificações completas nos gates correspondentes.

Não permita que centenas de recursos sejam gerados com base em um contrato já identificado como incorreto.

### 12. Congelamento progressivo de componentes estáveis

Classifique os componentes relevantes utilizando estados equivalentes a:

- Experimental.
- Em desenvolvimento.
- Em validação.
- Estável.
- Estável com regressão identificada.

Um componente estável deverá permanecer protegido contra alterações desnecessárias.

Sua modificação será justificada por:

- Falha comprovada.
- Vulnerabilidade.
- Requisito obrigatório pendente.
- Incompatibilidade.
- Problema mensurável de desempenho.
- Deficiência artística comprovada.
- Necessidade real de integração.

Não realize refatorações puramente estéticas em componentes aprovados.

Não confunda estabilidade com imutabilidade absoluta.

Permita alterações necessárias, acompanhadas de validação proporcional.

### 13. Prevenção de regressões por impacto

Mapeie as dependências reais dos componentes.

Antes de modificar um sistema estável, identifique consumidores, contratos, recursos derivados e testes afetados.

Execute verificações proporcionais ao impacto.

Preserve a suíte integral de validação final.

Evite tanto a ausência de testes quanto a repetição indiscriminada de todos os testes após pequenas alterações.

### 14. Preservação do trabalho aprovado

Proteja resultados previamente aprovados através de:

- Checkpoints Git.
- Identificadores estáveis.
- Hashes.
- Manifestos.
- Versões de geradores.
- Evidências.
- Testes de regressão.
- Recursos-base preservados.

Não regenere toda uma biblioteca devido a uma alteração localizada.

Não sobrescreva recursos válidos antes de validar seus substitutos.

Utilize publicação atômica quando necessário.

Preserve versões recuperáveis.

### 15. Produção artística sem retrabalho

Antes de expandir a geração gráfica:

- Confirme a direção artística.
- Valide as famílias anatômicas.
- Confirme as dimensões e pontos de ancoragem.
- Valide as animações.
- Confirme a legibilidade em combate.
- Verifique a integração real no Godot.
- Valide as composições evolutivas.
- Confirme a qualidade dos efeitos.

Reutilize recursos-base aprovados.

Mantenha a anatomia exclusivamente animal, a identidade visual premium e a diversidade exigida pelo GOAL.

Não introduza mudanças globais de direção artística após produção massiva, salvo deficiência grave comprovada e acompanhada de estratégia incremental de correção.

### 16. Política de decisões arquiteturais suficientes

Adote a solução mais simples que satisfaça integralmente os requisitos atuais e previsíveis da versão 1.0.

Evite:

- Abstrações especulativas.
- Frameworks internos desnecessários.
- Infraestrutura excessiva.
- Generalizações prematuras.
- Migrações tecnológicas sem benefício comprovado.
- Reescritas integrais evitáveis.
- Otimizações sem evidência.
- Refatorações contínuas.
- Expansão não solicitada do escopo.

Não implemente antecipadamente funcionalidades destinadas exclusivamente a versões futuras.

Preserve os requisitos de extensibilidade e modding definidos no GOAL.

### 17. Avaliação do custo total

Avalie alternativas segundo o custo restante total, incluindo implementação, integração, testes, correções, manutenção e distribuição.

Uma solução aparentemente rápida, mas que aumente significativamente o risco de regressões, não deverá ser considerada automaticamente superior.

Priorize soluções que reduzam o caminho crítico real do projeto.

Não persiga percentuais teóricos de aceleração em detrimento da entrega.

### 18. Protocolo imediato de aplicação

Ao receber este adendo:

1. Recupere o estado real do projeto.
2. Identifique duplicações e implementações evitáveis.
3. Localize componentes reutilizáveis.
4. Identifique oportunidades de compartilhamento de regras.
5. Detecte riscos concretos de retrabalho.
6. Priorize as oportunidades de maior benefício líquido.
7. Aplique melhorias incrementalmente.
8. Valide e integre os resultados.
9. Continue desenvolvendo o jogo.

Não paralise o desenvolvimento para promover uma reorganização arquitetural completa.

Não transforme esta atividade em um projeto independente.

Persista somente as decisões e informações operacionais necessárias.

### 19. Diretiva permanente

Reutilize antes de implementar.

Componha antes de duplicar.

Valide antes de expandir.

Proteja antes de modificar.

Meça antes de refatorar.

Corrija a causa antes de repetir a tentativa.

Preserve todos os requisitos originais.

Mantenha o GOAL ativo e continue autonomamente até sua conclusão efetiva.

**O CÓDIGO MAIS RÁPIDO DE DESENVOLVER É AQUELE QUE NÃO PRECISA SER ESCRITO NOVAMENTE.**