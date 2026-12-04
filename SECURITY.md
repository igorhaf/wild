# Segurança

Aplicar validação de entradas, limites de tamanho e frequência, serialização versionada, isolamento de saves/importações, logs sem segredos e autoridade do servidor para resultados competitivos. Imports de criaturas nunca concedem XP, inventário ou vantagens. Documentar riscos e mitigação em cada gate relevante. Nenhum serviço externo ou credencial é requisito para jogar.
# Perfil local

O perfil JSON em `user://anima_wilds_profile.json` é dado local editável pelo proprietário do dispositivo. O loader limita níveis, XP, partidas e vitórias ao intervalo esperado; o arquivo temporário evita escrita parcial no fluxo normal. Esse perfil não é confiável para partidas online, comércio ou rankings. Assinatura, migração/backup de dados inválidos, armazenamento de credenciais e autoridade de servidor ainda não foram implementados.
