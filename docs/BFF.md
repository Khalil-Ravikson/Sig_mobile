# BFF do SIGUEMA Mobile (prototipo) — passo a passo

> Decisao e motivos: `docs/adr/0002-bff-em-dart.md`. Atualize este arquivo quando algo mudar.
> **Prototipo de teste**: roda no PC dentro da rede da UEMA, sem acesso total ao SIGWS. Dados de exemplo sao sempre ficticios.

## O que e
Servico em Dart (`bff/`) entre o app e o SIGWS. O app fala o contrato de `mock/openapi.yaml` (`POST /auth/login`, `POST /auth/vinculo`); o BFF guarda o `apptoken`, chama o SIGWS e devolve so o necessario.

```
App  --(contrato do app)-->  BFF (Dart)  --(appname + apptoken)-->  SIGWS (intranet)
```

## Estrutura (um arquivo, uma responsabilidade)
| Arquivo | Papel | Custo |
|---|---|---|
| `bin/bff.dart` | monta as pecas e sobe o servidor | — |
| `lib/src/config.dart` | le `.env` + ambiente; falha citando so nomes | O(n) linhas |
| `lib/src/sigws/sigws_fachada.dart` | **Fachada**: unica porta para o SIGWS | — |
| `lib/src/sigws/sigws_http.dart` | implementacao HTTP (`dart:io`) e parse minimo | O(1) |
| `lib/src/auth/servico_auth.dart` | fluxo: validar → limitar → SIGWS → vinculos → token | O(1) |
| `lib/src/auth/token.dart` | token HMAC-SHA256 (`crypto`) | O(tamanho do token) |
| `lib/src/auth/limitador.dart` | limite de tentativas por hash do CPF | O(1), memoria limitada |
| `lib/src/auth/vinculos.dart` | vinculos (**provisorio**) | O(1) |
| `lib/src/http/servidor.dart` | rotas num `Map` ("MET /caminho") | O(1) por rota |
| `lib/src/recursos/servico_recursos.dart` | rotas futuras (`/semestre`, `/documentos`, `/aluno`, `/ajuda`): exige sessão e responde 501 | O(1) |

Sobre "ordem log N": nao ha busca nem ordenacao sobre colecoes grandes; todas as operacoes quentes sao **O(1)** (mapa hash), melhor que O(log N). A memoria do limitador e limitada (10 000 chaves; descarta a mais antiga).
Comentarios: Dart usa `///` e `//` (nao existe `#`). Cada arquivo lista as bibliotecas que usa no topo; os scripts PowerShell usam `#`.

## Decisoes (resumo)
1. **Dart + so `crypto`** (menos dependencias) em vez de Node/framework.
2. **Fachada + interface** para o SIGWS: troca de fonte sem mexer no resto; testes sem rede.
3. **`apptoken` so no servidor**, via `.env` (nao versionado).
4. **Token proprio** (5 min o temporario, 15 min o definitivo) no contrato do app; **sem dado pessoal** dentro do token.
5. **Minimizacao:** o parse guarda so `id_pessoa`, `nome`, `funcionario`; o resto e descartado.
6. **400 do SIGWS = credencial recusada** (observado no teste); validamos a entrada antes, entao 400 nao deve ser requisicao malformada.
7. **Log sem dado sensivel:** so metodo, rota, status e ms (ha teste que garante).
8. **Vinculos provisorios** ate a CTIC informar a rota real.
9. **Limite de tentativas:** 5 falhas por CPF em 15 min → HTTP 429.
10. **Rotas futuras já existem como "planejadas":** com sessão definitiva respondem 501 `RECURSO_INDISPONIVEL`; sem sessão, 401. Ligar uma rota real é trocar o corpo dela, sem mudar o app.
11. **Fachada também no app** (`lib/backend_indisponivel.dart`): enquanto o backend não entrega um dado, cada tela existe e mostra o erro amigável. Cada repositório sai da fachada quando a rota real chega.
12. **Painel de alpha/debug no Início** (`painelDebugProvider`, só ligado em `main_dev`): mostra os dados reais recebidos (nome, vínculo) e as funções do app. É extrapolação de debug, **fora do Figma**; sai antes do piloto.

## Passo a passo

### 1. Configurar
`.env` na raiz (copie de `.env.example`): `SIGWS_URL`, `SIGWS_APPNAME`, `SIGWS_APPTOKEN`. Opcionais: `BFF_SEGREDO`, `BFF_PORTA` (4020).

### 2. Rodar os testes
```powershell
cd bff
dart pub get
dart format .
dart analyze
dart test
```

### 3. Subir o BFF no terminal
```powershell
.\scripts\bff-iniciar.ps1
```
Mostra as URLs para o celular e segue exibindo o log (`GET /saude 200 3ms`, `POST /auth/login 401 120ms`...). Teste rapido: abra `http://<ip-do-pc>:4020/saude` no navegador do celular.

### 4. (Opcional) Subir em Docker
```powershell
cd bff
docker compose up --build
docker compose logs -f bff
```
Atencao: o container precisa alcancar `<host-da-intranet>` (rede/VPN do PC).

### 5. Liberar a porta no Windows (uma vez, PowerShell como administrador)
```powershell
New-NetFirewallRule -DisplayName "SIGUEMA BFF" -Direction Inbound -Protocol TCP -LocalPort 4020 -Profile Private -Action Allow
```
Mexe na seguranca do PC: faca so se concordar. Remova depois com `Remove-NetFirewallRule -DisplayName "SIGUEMA BFF"`.

### 6. Rodar o app (emulador ou celular)
- Emulador Android: `flutter run --flavor dev -t lib/main_dev.dart --dart-define=API_BASE_URL=http://10.0.2.2:4020`
- Celular: troque `10.0.2.2` pelo IP do PC mostrado no passo 3.
- HTTP em texto puro so e liberado no build **debug** (ja configurado).
- O celular **nao** precisa estar na rede da UEMA: quem fala com o SIGWS e o PC.

### 7. Ver o log do app
```powershell
.\scripts\log-app-android.ps1          # so mensagens do Flutter
.\scripts\log-app-android.ps1 -Tudo    # log completo (barulhento)
```
Lado do servidor: o terminal do passo 3 (ou `docker compose logs -f bff`). Se CPF, senha ou token aparecerem em qualquer log, e bug: nao cole o log em issue/PR.

## Android Studio por Wi-Fi
Requisitos: Android 11+, PC e celular na **mesma rede Wi-Fi** (redes de campus costumam isolar aparelhos: se nao conectar, use um roteador/hotspot proprio ou USB).

1. Celular: Opcoes do desenvolvedor > **Depuracao sem fio** (ligar).
2. Android Studio: **Device Manager > Pair Devices Using Wi-Fi** e escaneie o QR (ou "Parear com codigo").
   Alternativa por terminal: `.\scripts\android-wifi.ps1 parear` e depois `.\scripts\android-wifi.ps1 conectar`.
3. Confira com `.\scripts\android-wifi.ps1 listar`: o aparelho deve aparecer como `device`.
4. Em **Run > Edit Configurations** (Flutter): *Build flavor* `dev`, *Dart entrypoint* `lib/main_dev.dart`, *Additional run args* `--dart-define=API_BASE_URL=http://<ip-do-pc>:4020`.
5. Rode. O log do app aparece na aba Run do Android Studio (ou no passo 7).

## Backend para rotas e erros futuros

**Fluxo de uma função que ainda não tem rota** (ex.: Turmas): o usuário toca → o app abre a tela de verdade → o repositório vem da fachada `BackendIndisponivel` → a tela mostra *"Não foi possível carregar — Algo deu errado. Tente de novo, fale com a CTIC ou abra um chamado."* (`RecursoIndisponivel`, em `core/error/app_error.dart`). Funciona sem rede e sem o BFF saber da tela.

**Catálogo de erros do BFF** (formato do contrato: `{codigo, mensagem}`; nunca dado pessoal):

| Status | `codigo` | Quando | O app mostra hoje* |
|---|---|---|---|
| 400 | `DADOS_INVALIDOS` | CPF fora de 11 dígitos, senha vazia, JSON ruim | erro genérico |
| 401 | `CREDENCIAIS_INVALIDAS` | SIGWS recusou (HTTP 400 dele) | `NaoAutorizado` |
| 401 | `TOKEN_INVALIDO` | token ausente, expirado ou de outra etapa | `SessaoExpirada` (no vínculo) |
| 403 | `VINCULO_INVALIDO` | vínculo que a pessoa não tem | erro genérico |
| 429 | `MUITAS_TENTATIVAS` | 5 falhas por CPF em 15 min | erro genérico |
| 501 | `RECURSO_INDISPONIVEL` | rota planejada, ainda sem implementação | `ErroServidor` (ver pendência) |
| 502 | `SERVICO_INDISPONIVEL` | SIGWS fora do ar, lento ou resposta inesperada | `ErroServidor` |

\* Pelo `core/network/dio_error_mapper.dart` atual. **Pendência:** mapear 429 e 501 para mensagens próprias (`MUITAS_TENTATIVAS`, `RecursoIndisponivel`) quando as telas passarem a usar `*_api.dart` reais.

**Como ligar uma rota real (receita)**
1. CTIC informa a rota do SIGWS e o formato (pergunta 3 da mensagem).
2. BFF: criar o método na `SigwsFachada` (+ DTO mínimo na `SigwsHttp`), um caso de uso que chama `exigirSessao`, e trocar o handler da rota (hoje `aindaNaoDisponivel`). Tirar o caminho de `rotasPlanejadas`. Teste com SIGWS falso.
3. App: `*_api.dart` + DTO + Mapper + `*_repository_impl.dart` (padrão de `features/auth`). Remover esse repositório de `backendOverrides()`.
4. Atualizar `mock/openapi.yaml`, este arquivo e a ADR 0002.

Rotas com parâmetro (`/turmas/:id`, frequência por turma) ainda não têm "planejada" no BFF: o roteador é por caminho exato. Quando entrarem, trocar a chave do `Map` por um casamento de padrão simples (ainda O(1) por segmento).

## Pendencias
- Perguntas a CTIC (login, vinculos, rotas de turmas e notas, HTTPS, homologacao): texto enviado separadamente; registrar as respostas aqui e na ADR.
- Imagem Docker: `Dockerfile` e `docker-compose.yml` escritos, **mas o build nunca rodou** (o Docker Desktop estava desligado). Valide com o passo 4 antes de confiar.
- CI do `bff/` (format, analyze, test) ainda **nao** esta no workflow; entra num PR separado.
- `bff/` fica fora do `flutter analyze` da raiz (`analysis_options.yaml` exclui `bff/**`).

## Teste real (2026-11-30, emulador Android)
Login com credencial de teste pelo app → BFF → SIGWS real: o app entrou e mostrou o nome. Log do BFF (sem dado sensível):
```
GET  /saude         200   4ms
POST /auth/login    200  82ms
POST /auth/vinculo  200   4ms
```
`/auth/vinculo` veio logo em seguida porque só há 1 vínculo (provisório) e o app pula a escolha. O Início mostrava "Não foi possível carregar" porque ainda não há rota de semestre; isso virou o comportamento descrito em "Backend para rotas e erros futuros".

## Verificacao (2026-11-30)
`dart format`, `dart analyze` e `dart test` do `bff/` limpos (19 testes, incluindo ponta a ponta com um SIGWS falso local e as rotas futuras). BFF executado de verdade com SIGWS inalcancavel: `/saude` 200 e login 502 `SERVICO_INDISPONIVEL`. Raiz do projeto: `dart format`, `flutter analyze` e `flutter test` (274) limpos. **Nao testado:** build Docker, senha errada no app, rodar o app com o painel novo ate o fim (ver relato da sessao), celular fisico, Android Studio por Wi-Fi, scripts `android-wifi` e `log-app-android` (so a sintaxe foi checada; o `adb` existe em `%LOCALAPPDATA%\Android\Sdk\platform-tools`).
