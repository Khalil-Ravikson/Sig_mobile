# Perguntas para a CTIC — SIGWS (`<servico-CTIC>`)

> Para enviar e ir preenchendo as respostas. Sem dado pessoal, sem token e sem CPF neste arquivo.
> Contexto técnico: `docs/BFF.md` e `docs/adr/0002-bff-em-dart.md`.

## O que já observamos (teste de 2026-11-30)
- `POST /api/login` (cabeçalhos `appname` e `apptoken`) com CPF e senha válidos devolve HTTP 200 com dados da pessoa (`id_pessoa`, `nome`, `cpf_cnpj`, `cpf_cnpj_hash`, `email`, `data_nascimento`, `sexo`, `endereco`, `nome_pai`, `nome_mae`, `numero_certificado_militar`, `funcionario`).
- **Não vem token, cookie nem lista de vínculos** (só o booleano `funcionario`), nem para quem tem mais de um vínculo.
- Credencial errada: HTTP 400 com corpo vazio.
- `cpf_cnpj` chega com 10 dígitos (perde o zero à esquerda).
- Uma rota de dados (ex.: `/api/notas`), aberta no navegador (sem os cabeçalhos `appname`/`apptoken`), responde "token inexistente". **Não sabemos** se isso significa só "faltou o `apptoken`" ou se existe também um token de usuário. Só temos o `apptoken`. (Teste pendente: chamar a rota com `appname` + `apptoken` e ver a resposta.)

## Perguntas

### 1. Identificação nas rotas de dados (bloqueia tudo)
1. Para chamar uma rota de dados (ex.: `/api/notas`), basta `appname` + `apptoken`, ou existe também um token de usuário? Se existir, qual rota o emite?
2. Em qual cabeçalho ele deve ir, qual o formato (Bearer, JWT, opaco) e quanto tempo dura? Existe refresh?
3. As rotas de dados identificam a pessoa pelo token, ou também por `id_pessoa` no caminho, no corpo ou em cabeçalho?

### 2. Documentação
4. Existe Swagger/OpenAPI ou coleção do Postman do `<servico-CTIC>`? Podem enviar?
5. Quais rotas o nosso `appname`/`apptoken` pode chamar (escopo)?
6. Existe ambiente de homologação com dados fictícios? Há limite de chamadas por minuto?

### 2b. Origem dos dados
- O portal atual (`<portal-SIGAA>`, páginas `.jsf`) entrega HTML e não parece usar uma API de JSON. A `<servico-CTIC>` lê os dados do SIGAA? Que rotas ela expõe hoje, além de `/api/login`?
- Para notas, turmas e frequência, vocês preferem expor rotas novas na `<servico-CTIC>` (ou outro serviço), ou existe outro caminho oficial? (Queremos evitar raspar páginas do SIGAA com a senha do usuário.)

### 3. Login
7. Credencial incorreta retorna HTTP 400 sem corpo. É o esperado? Há como diferenciar senha errada, usuário inexistente e conta bloqueada?
8. O `cpf_cnpj` perder o zero à esquerda é comportamento permanente?
9. Existe bloqueio por tentativas erradas?

### 4. Vínculos e dados do MVP
10. Qual rota devolve os vínculos de uma pessoa (discente, docente, servidor; com curso e matrícula)? `funcionario` basta para distinguir o perfil?
11. Quais rotas devolvem: turmas do semestre, notas por turma, frequência (data a data), horários e dados do curso (CR e integralização)?

### 5. Acesso e segurança
12. A API é acessível só pela intranet. Haverá exposição à internet (HTTPS) para o celular dos alunos, ou VPN?
13. O `apptoken` identifica o sistema e não pode ficar dentro do app. Aceitam um serviço intermediário (BFF) hospedado na UEMA? Quem hospedaria e em que ambiente?

## Respostas
| # | Resposta | Data | Quem |
|---|---|---|---|
| 1 | | | |
