# ADR 0002 — BFF em Dart entre o app e o SIGWS

**Status:** proposta (prototipo local; aguardando a CTIC)
**Data:** 2026-11-30

## Contexto
Teste real da rota `POST /api/login` do SIGWS (intranet, HTTP, cabecalhos `appname` e `apptoken`):
- Credencial errada: HTTP 400, corpo vazio. Credencial certa: HTTP 200 com dados pessoais.
- A resposta **nao traz token nem sessao** e **nao traz lista de vinculos** (so o booleano `funcionario`).
- A resposta traz mais dado pessoal do que o app precisa (nome da mae, nascimento, e-mail, endereco).
- `cpf_cnpj` perde o zero a esquerda (10 digitos).
- O `apptoken` identifica o sistema; dentro de um app ele seria extraivel.

## Decisao proposta
Criar um BFF (`bff/`) que:
1. guarda o `apptoken` (so no servidor);
2. emite o token de sessao do app (HMAC-SHA256, curta duracao), no contrato de `mock/openapi.yaml`;
3. devolve ao app so `nome` e vinculos (minimizacao de dados);
4. traduz erros (400 do SIGWS -> 401 `CREDENCIAIS_INVALIDAS`) e limita tentativas de login por CPF.

**Linguagem: Dart**, com a unica dependencia `crypto`. Servidor com `dart:io`, sem framework.
**Padrao:** Fachada (`SigwsFachada`) com inversao de dependencia: o resto do BFF nao conhece HTTP nem o formato legado.

## Alternativas consideradas
- **Node/TypeScript:** a CTIC ja opera um servico Node. Descartado por ora por pedido de menos dependencias e uma linguagem so para os 2 devs.
- **Apptoken no app (`--dart-define`):** so serve em teste local; qualquer APK/IPA o expoe.
- **Framework (shelf, dart_frog):** mais conveniente, mais dependencias. Revisitar se o BFF crescer.

## Consequencias
- O app nao muda: `AuthApi` ja fala o contrato do BFF; so a `API_BASE_URL` muda.
- Vinculos sao **provisorios** (`funcionario` -> SERVIDOR, senao ALUNO) ate a CTIC indicar a rota real.
- Limitador de tentativas e o segredo temporario vivem em memoria: reiniciar zera/invalida. Para varios servidores ou producao, usar segredo fixo (`BFF_SEGREDO`) e um armazenamento comum.
- Custo: mais uma peca para hospedar, monitorar e atualizar na UEMA (pergunta 4b ao CTIC).

## Em aberto
Hospedagem e exposicao (HTTPS), rota real de vinculos e demais dados (turmas, notas), refresh de token, ambiente de homologacao, aceitar ou nao Dart no servidor da CTIC.
