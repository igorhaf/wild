# Segurança

Aplicar validação de entradas, limites de tamanho e frequência, serialização versionada, isolamento de saves/importações, logs sem segredos e autoridade do servidor para resultados competitivos. Imports de criaturas nunca concedem XP, inventário ou vantagens. Documentar riscos e mitigação em cada gate relevante. Nenhum serviço externo ou credencial é requisito para jogar.

## Protótipo local de rede

O lobby aceita somente bind loopback. Cada conexão tem framing/tamanho/sequência validados, idle read timeout de 30 s e token bucket independente com burst de 180 mensagens e reposição de 120 mensagens/s. Excesso recebe `rate_limited` e encerra a conexão. O orçamento suporta até 60 inputs/s do cliente atual.

`client_id` é rótulo, nonce do Hello é ecoado e não prova identidade. Não há autenticação de conta, TLS, proteção para rede pública, rate limit global por IP, persistência de identidade ou moderação. Os controles locais reduzem abuso acidental e sustentam testes; não satisfazem segurança de um serviço multiplayer público nem aprovam GATE-07.
# Perfil local

O perfil JSON em `user://anima_wilds_profile.json` é dado local editável pelo proprietário do dispositivo. O loader limita níveis, XP, partidas e vitórias ao intervalo esperado; o arquivo temporário evita escrita parcial no fluxo normal. Esse perfil não é confiável para partidas online, comércio ou rankings. Assinatura, migração/backup de dados inválidos, armazenamento de credenciais e autoridade de servidor ainda não foram implementados.
