# Auditoria do projeto SIGUEMA Mobile

| Campo | Valor |
|---|---|
| Data da auditoria | 30/11/2026 |
| Branch auditada | `feat/alpha-0.0.1` (último commit `b40a6c1`) |
| Escopo | Código Flutter (`lib/`, `test/`), BFF em Dart (`bff/`), scripts, documentação (`docs/`, `AGENTS.md`), repositório e segurança de segredos |
| Método | Leitura do repositório, `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test`, `dart analyze` e `dart test` no BFF, `git status`, `git diff`, busca por padrões sensíveis |
| Situação | Auditoria técnica e documental. **Não substitui** auditoria de segurança externa, parecer jurídico de LGPD, teste em aparelho nem revisão de acessibilidade. |

## 0. Declaração sobre o frontend (visual)

**O visual do app ainda está em desenvolvimento no Figma.** As telas do alfa são protótipo: seguem o Figma nas partes marcadas como "oficiais" em docs/DESIGN-SYSTEM.md, e o restante é extrapolação da equipe. Nenhuma tela foi aprovada pela chefia nem testada com alunos ou docentes. Esta auditoria não avalia o visual final.

## Atualização de 30/11/2026 (após o PR #14)

| Achado | Situação |
|---|---|
| AUD-01 (controle de versão) | Tratado: 5 commits por tema, .claude/ e docs/figma-previews/ fora do PR. Mudança em core/ sinalizada no PR. PR tem ~64 arquivos, acima da meta de 400 linhas. |
| AUD-02 (debug do BFF e painel) | Parcial: teste impede o uso do backend de debug em homologação, produção e alfa. O modo debug do BFF continua disponível em teste local. Decisão pendente (pergunta 18 do relatório). |
| AUD-04 (CTIC sem resposta) | Sem alteração. Inventário de rotas em docs/API-ROTAS.md. |
| AUD-05 (assinatura de release) | Sem alteração. Pendente. |
| AUD-10 (.env local) | Sem alteração. .env não está no Git (conferido). |
| Novo: URLs e nomes de serviço em documentos | Corrigido: host da intranet, nome do serviço e URL do portal foram retirados de .env.example, docs/BFF.md, docs/PERGUNTAS-CTIC.md e ADR 0002. Varredura do diff staged sem ocorrências. |
| Novo: APK de demonstração | Gerado do main_alpha. Verificado que não contém token, host do serviço nem nomes de segredo. |
| Novo: branch local main desatualizada | A origin/main tem mais commits (merges de PRs #8 a #13 e correções de CI). O PR usa a origin/main; teste de mesclagem sem conflito. Limpeza da main local: a fazer. |
| Novo: correções de CI repetidas na origin/main | Há 7 commits com a mesma mensagem ("corrigir flag do dart format e fixar Flutter 3.44.9"). Não afeta o código, mas polui o histórico. |

---
## 1. Resumo executivo

O projeto está **tecnicamente saudável no que é verificável**: formatação, análise estática e todos os testes passam, o BFF tem testes de log sem dado pessoal, e nenhum segredo está versionado. Os problemas estão em **processo e governança**, e em um ponto de **privacidade**.

| Área | Situação | Semáforo |
|---|---|---|
| Qualidade de código (format, analyze, testes) | Tudo verde; 275 testes do app e 21 do BFF passam | Verde |
| Segredos e credenciais | `.env` ignorado e não versionado; scripts não gravam CPF, senha ou token | Verde |
| Privacidade (LGPD) | Modo debug do BFF expõe o objeto completo do SIGWS ao app; painel de dados reais no app | **Vermelho** |
| Controle de versão | ~1.500 arquivos não rastreados e 57 arquivos alterados ou em stage na mesma branch | **Vermelho** |
| Aderência a AGENTS.md (PR pequeno, mudanças separadas) | Alpha, BFF, docs e scripts misturados numa branch | **Amarelo** |
| Dependências e build de release | `freezed` pré-lançamento; release assinado com chave de debug | **Amarelo** |
| Integração com o SIG | Bloqueada: 13 perguntas à CTIC sem resposta | **Amarelo** |
| Governança e escopo | 15 decisões em aberto; prazo do alpha sem registro de entrega | **Amarelo** |
| Acessibilidade | Recursos implementados, sem auditoria nem teste com usuários | **Amarelo** |

**Três ações antes de qualquer outro passo:**
1. Separar o trabalho em PRs pequenos e commitar (AUD-01).
2. Remover ou bloquear o modo debug e o painel de dados reais de qualquer build que não seja de desenvolvimento local (AUD-02).
3. Decidir escopo e aprovador do MVP (AUD-06).

## 2. Verificação técnica

| Verificação | Comando | Resultado |
|---|---|---|
| Formatação do app, testes e BFF | `dart format --output=none --set-exit-if-changed lib test bff` | OK. 272 arquivos, nenhum alterado |
| Análise estática do app | `flutter analyze` | OK. Sem problemas (31 s) |
| Testes do app | `flutter test` | OK. 275 testes passaram |
| Análise estática do BFF | `dart analyze` em `bff/` | OK. Sem problemas |
| Testes do BFF | `dart test` em `bff/` | OK. 21 testes passaram |
| Geração de código | `build_runner` | Não rodado nesta auditoria. Arquivos `*.g.dart` e `*.freezed.dart` estão ignorados pelo Git (regra do AGENTS.md) |
| CI | `.github/workflows/ci.yml` existe | Não verificado no GitHub. Último commit corrige o CI para Flutter 3.44.9 |

Pontos verificados nos testes do BFF: senha errada devolve 401 no formato do contrato; SIGWS fora do ar devolve 502; rotas futuras devolvem 401 sem sessão definitiva e 501 com ela; **o log não contém CPF, senha nem token** (teste `integracao_test.dart`).

## 3. Achados

Severidade: **Alta** (bloqueia piloto ou gera risco de privacidade), **Média** (corrigir antes do piloto), **Baixa** (melhoria).

### AUD-01 · Alta · Controle de versão e tamanho dos PRs
**Evidência:**
- `git diff --cached`: 37 arquivos, +2.093 linhas em stage.
- `git diff`: 20 arquivos alterados, +231 e −75.
- `git ls-files --others`: 1.537 arquivos não rastreados. Desses, **1.518 estão em `.claude/`** (pastas de skills: `better-design`, `logo-design`, `make-interfaces-feel-better`). Os demais são `docs/gerenciamento/`, `docs/PERGUNTAS-CTIC.md`, `docs/figma-previews/`, arquivos novos de `lib/` e `bff/`.
- Entradas `AM` e `M ` misturadas no índice: parte do trabalho está em stage e parte não.
- Avisos de final de linha (CRLF e LF) em 20 arquivos.

**Por que importa:** `AGENTS.md` pede branches curtas, PR de ~400 linhas e mudança em `pubspec.yaml`, `core/` ou contrato da API em PR separado. Hoje alpha, BFF, scripts, documentação e um arquivo de `core/` (`lib/core/error/app_error.dart`) estão na mesma branch, sem commit.

**Recomendação:**
1. Não commitar `.claude/` como está. Decidir se essas skills entram no repositório, com licença verificada, ou se ficam fora (adicionar ao `.gitignore`).
2. Separar em PRs: (a) alpha e telas; (b) BFF; (c) documentação (`docs/gerenciamento/`, PRD, ARCHITECTURE); (d) scripts; (e) mudança em `core/`.
3. Criar `.gitattributes` para fixar final de linha e eliminar os avisos.

### AUD-02 · Alta · Modo debug do BFF e painel de dados reais expõem dados pessoais
**Evidência:**
- `bff/lib/src/config.dart`: `BFF_DEBUG=true` faz o login devolver o objeto completo do SIGWS em `debugSigws`.
- `bff/lib/src/sigws/mascara_debug.dart`: o modo debug mascara só o CPF (`***.456.789-**`) e omite o hash do CPF. **Os demais campos seguem como vieram**. O próprio comentário diz: "por isso o modo debug nunca vai para produção".
- `scripts/bff-iniciar.ps1` tem o parâmetro `-DadosDebug`, que liga o modo debug.
- `lib/features/auth/data/login_dto.dart`: o app aceita o campo `debugSigws`.
- `lib/backend_indisponivel.dart:75`: `painelDebugProvider.overrideWithValue(true)` liga um painel que mostra dados reais no Início.

**Por que importa:** o objeto do SIGWS tem nome, nome do pai e da mãe, data de nascimento, sexo, endereço, e-mail e certificado militar (lista observada em `docs/PERGUNTAS-CTIC.md`). Isso é muito mais do que a tela usa. Viola a minimização (LGPD, art. 6, III) e a regra do AGENTS.md de nunca registrar dado de aluno fora do necessário. O risco é concreto: se o flag for ligado em um servidor de homologação compartilhado, ou se um aparelho de teste receber dados reais, a informação vaza.

**Recomendação:**
1. Remover o `debugSigws` do contrato do app, ou tirá-lo do build de homologação e produção por compilação (não só por variável de ambiente).
2. Garantir que o painel de dados reais só exista em build de desenvolvimento local, com teste automatizado que falhe se o provider for sobrescrito em `main_homologacao` ou `main_producao`.
3. Registrar no `docs/gerenciamento/` (F, seção 6.1) que o modo debug é um risco aceito somente para desenvolvimento local.

### AUD-03 · Média · Vínculos do login são provisórios
**Evidência:** o login real do SIGWS não devolve token nem vínculos (`docs/PERGUNTAS-CTIC.md`). O BFF monta vínculos provisórios (`docs/PRD.md`, `docs/BFF.md`).

**Por que importa:** o aluno pode ver um vínculo que não existe no SIG, e a escolha de vínculo (RF-002) fica sem base real.

**Recomendação:** rotular os vínculos como provisórios na tela de homologação e não liberar a escolha de vínculo ao piloto até que a CTIC responda as perguntas 10 e 11.

### AUD-04 · Média · Integração com o SIG bloqueada
**Evidência:** `docs/PERGUNTAS-CTIC.md` tem 13 perguntas e a tabela de respostas está vazia. Não há resposta sobre rotas de dados (notas, turmas, frequência), refresh de token, ambiente de homologação ou exposição à internet.

**Por que importa:** sem as rotas de dados, as telas de Turmas, Frequência e Notas funcionam só com dados fictícios. Esse é o principal caminho crítico do projeto (risco R-01).

**Recomendação:** enviar as perguntas formalmente, com data de retorno, e registrar a data de envio. Enquanto não houver resposta, não prometer prazo de piloto.

### AUD-05 · Média · Release Android assina com chave de debug
**Evidência:** `docs/ARCHITECTURE.md` (Armadilhas): "O `release` Android ainda assina com a chave de debug (TODO do Gradle padrão)."

**Por que importa:** um APK de release assinado com a chave de debug não pode ser publicado na Play Store e não é seguro para distribuição no piloto.

**Recomendação:** criar `key.properties` fora do repositório (já ignorado pelo `.gitignore`), configurar a assinatura de release e registrar a configuração em `docs/ARCHITECTURE.md`.

### AUD-06 · Média · Escopo, aprovador e prazos sem registro
**Evidência:**
- `docs/gerenciamento/decisoes-pendentes.md`: 15 decisões abertas. As mais críticas são D-01 (papel do ESIGH), D-02 (escopo do MVP), D-03 (aprovador).
- `docs/ALPHA-0.0.1.md` e `docs/PRD.md`: alpha previsto para 26/11/2026. Não há registro de entrega nem de aceite.
- `docs/PRD.md`: "Sem previsão de publicação nas lojas", mas as plataformas são Play Store e App Store.
- `docs/PRD.md`: público é discente e docente, mas o MVP lista apenas itens de discente.

**Por que importa:** sem escopo e aprovador, o alpha não pode ser aceito e o piloto não tem data.

**Recomendação:** levar D-01, D-02 e D-03 à chefia em uma reunião com pauta fixa e registrar a ata em `docs/`.

### AUD-07 · Média · Dependência pré-lançamento
**Evidência:** `pubspec.yaml`: `freezed: ^4.0.0-dev.3`. `docs/ARCHITECTURE.md` registra que é versão de teste.

**Por que importa:** versão de desenvolvimento pode mudar o código gerado e quebrar o build sem aviso.

**Recomendação:** fixar a última versão estável antes do piloto (pendência DT-07 em `F-tecnica.md`). Mudança em `pubspec.yaml` vai em PR próprio.

### AUD-08 · Média · Acessibilidade implementada, não verificada
**Evidência:** `docs/DESIGN-SYSTEM.md` e `docs/ALPHA-0.0.1.md` registram alto contraste, texto ajustável, redução de animação e alvo de 44 px. O próprio documento marca o modo de alto contraste como "proposta implementada, a confirmar com o design".

**Por que importa:** o público inclui pessoas com baixa visão e dificuldade motora (P-04). Sem verificação, o app pode não atender ao nível que a UEMA exigir.

**Recomendação:** auditar contraste (ferramenta automática), testar com TalkBack e VoiceOver, e validar com 5 a 8 discentes. Definir o nível-alvo (D-05).

### AUD-09 · Média · Testes de privacidade cobrem só o BFF
**Evidência:** `bff/test/integracao_test.dart` verifica que o log não contém CPF, senha ou token. Não há teste equivalente no app para o que é armazenado localmente nem para o que é impresso no console do Flutter.

**Por que importa:** o app também registra e guarda dados. Sem teste, uma regressão pode passar despercebida.

**Recomendação:** adicionar testes de armazenamento (apenas `PerfilLocal` mascarado e token) e de saída de log no app, em `test/`.

### AUD-10 · Baixa · Segredo local em texto puro
**Evidência:** `.env` existe na raiz com três chaves preenchidas (`SIGWS_URL`, `SIGWS_APPNAME`, `SIGWS_APPTOKEN`). Está no `.gitignore` (linha 44) e não é rastreado.

**Por que importa:** não há vazamento pelo Git, mas o `apptoken` fica em texto puro no computador do desenvolvedor. Se o arquivo for copiado, enviado por chat ou incluído em um print, o token vaza.

**Recomendação:** não colar o conteúdo do `.env` em chat, issue ou PR. Se o token for exposto, pedir a rotação à CTIC.

### AUD-11 · Baixa · Um TODO no código
**Evidência:** `TODO|FIXME` encontrado uma vez em `lib/` e `bff/lib/`.

**Recomendação:** registrar o item em issue ou remover.

## 4. Itens verificados como conformes

| Regra | Verificação | Resultado |
|---|---|---|
| Cor fora de `AppColors` (AGENTS.md) | Busca por `Color(0x...)` e `#RRGGBB` fora de `core/theme/` | 0 ocorrências |
| `*.g.dart` e `*.freezed.dart` não versionados (AGENTS.md) | `git check-ignore` e `git ls-files` | Ignorados; nenhum rastreado |
| `.env` fora do Git (AGENTS.md) | `git ls-files .env` | Não rastreado; ignorado |
| Sem segredo nos scripts | Leitura de `scripts/*.ps1` | Os scripts leem `.env`; CPF e senha são digitados de forma oculta e não são gravados nem impressos |
| Dados de exemplo fictícios | Busca por padrão de CPF no código | Apenas `999.999.999-99` em teste do BFF, e padrões de máscara em formatadores |
| `dio` só em `*_api.dart` (AGENTS.md) | Não verificado nesta auditoria em detalhe | A checar na próxima revisão |
| Repository devolve `Result<T>` | Não verificado em detalhe | A checar na próxima revisão |
| Limite de tentativas de login no BFF | `bff/lib/src/auth/limitador.dart` existe; a regra específica não foi lida linha a linha | Existe; comportamento não verificado em detalhe |
| Token em armazenamento seguro | `flutter_secure_storage` no `pubspec.yaml` e `TokenStore` | Conforme na declaração; não verificado em aparelho |
| ADRs | `docs/adr/0001` e `0002` | Existem |
| Sem senha no aparelho | Busca no código | Nenhuma senha gravada no app |

## 5. Plano de ação priorizado

| # | Ação | Severidade | Dono sugerido | Prazo |
|---|---|---|---|---|
| 1 | Separar a branch em PRs e commitar; decidir o destino de `.claude/` (AUD-01) | Alta | Devs | A definir |
| 2 | Tirar o `debugSigws` e o painel de dados reais de builds que não são de desenvolvimento local, com teste (AUD-02) | Alta | Devs | Antes de qualquer homologação |
| 3 | Decidir D-01, D-02 e D-03 em reunião com a chefia (AUD-06) | Média | Chefia | A definir |
| 4 | Enviar perguntas à CTIC com data de retorno (AUD-04) | Média | Gestor | A definir |
| 5 | Configurar assinatura de release (AUD-05) | Média | Devs | Antes do piloto |
| 6 | Fixar `freezed` estável (AUD-07) | Média | Devs | Antes do piloto |
| 7 | Auditoria de acessibilidade e teste com usuários (AUD-08) | Média | Designer e gestor | Antes do piloto |
| 8 | Testes de privacidade no app (AUD-09) | Média | Devs | Antes do piloto |
| 9 | Rotular vínculos provisórios (AUD-03) | Média | Devs | Antes da homologação |
| 10 | `.gitattributes` e revisão do TODO (AUD-09, AUD-11) | Baixa | Devs | Próxima sprint |

## 6. Anotações sobre o projeto até agora

### 6.1 Estado das funções (conforme `docs/PRD.md`, 30/11/2026)
| Função | Estado | Dados |
|---|---|---|
| Login por CPF e senha | Feito no alpha. Login real via BFF em teste local | Fictícios no alpha; real no teste do BFF |
| Escolha de vínculo | Feito no alpha | Provisório no BFF |
| Token seguro e interceptor Bearer | Feito | — |
| Início e Turmas | Feito no alpha | Fictícios (JSON) |
| Turma virtual (Resumo, Frequência, Notas) | Feito no alpha; Notas sem design | Fictícios |
| Documentos com busca | Feito no alpha; PDF não gerado | Fictícios |
| Perfil, Meus dados, Configurações e Ajuda | Feito no alpha | Fictícios; preferências só em memória |
| Entrar com a digital | Em andamento (`feat/login-biometria`); não ligado ao router | — |
| Avisos e Horários | Planejado (pastas vazias) | — |
| Push, cache offline, Sentry | Planejado | — |
| Docente (Turmas, lançamento) | Wireframe no Figma; não implementado | — |

### 6.2 Histórico de commits relevantes
| Commit | Mensagem |
|---|---|
| `96aaf72` | telas de login e escolha de vínculo |
| `d894dd9` | contrato OpenAPI e mock da API em Docker |
| `3e8a89a` | sessão no Riverpod e navegação com go_router |
| `648c078` | token seguro e interceptor Bearer no dio |
| `87a0748` | troca do token ao escolher o vínculo |
| `5381600` | cores e tema da UEMA em `core/theme` |
| `cea7ae7` | login com cabeçalho de borda curva e filete laranja |
| `9df8af9` | entrar com a digital (retorno, falha e convite) |
| `aee1868` | alpha v0.0.1 navegável do discente com dados fictícios |
| `9671c66`, `b40a6c1` | correções do CI (format e versão do Flutter) |

### 6.3 Decisões registradas
| Decisão | Onde está | Data |
|---|---|---|
| Stack: Flutter, Riverpod, go_router, dio, freezed, secure storage | ADR 0001 (proposta) e `ARCHITECTURE.md` | — |
| BFF em Dart, entre o app e o SIGWS | ADR 0002 | Teste de 30/11/2026 |
| Navegação de 3 abas | `DESIGN-SYSTEM.md` | 25/11/2026 |
| Fonte Public Sans e ícones Lucide | `DESIGN-SYSTEM.md` | 25/11 e 26/11/2026 |
| Estilo Flat 2.0 e filete laranja no cabeçalho | `DESIGN-SYSTEM.md` | 25/11/2026 |
| Perfil com identidade centralizada (variação C) | `DESIGN-SYSTEM.md` | 26/11/2026 |
| MVP: turmas, notas, matrícula e perfil | `PRD.md` | 25/11/2026 |
| Biometria faz parte do app | `PRD.md` (confirmado pelo autor) | — |
| Push e cache ficaram fora do primeiro corte | `PRD.md` (ata de 04/11/2026) | 04/11/2026 |
| Build iOS no Codemagic | `ARCHITECTURE.md` (ata de 04/11/2026) | 04/11/2026 |

### 6.4 Pendências abertas (resumo)
- 15 decisões em `docs/gerenciamento/decisoes-pendentes.md`.
- 13 perguntas em `docs/PERGUNTAS-CTIC.md`, sem resposta.
- 9 pendências de arquitetura em `docs/ARCHITECTURE.md` (seção "Em aberto").
- Desenho da Notas, escolha do vínculo e tela de retorno no Figma.

## 7. Limitações desta auditoria
- Não houve execução em aparelho Android ou iOS.
- Não foram lidos todos os 214 arquivos de `lib/`. A revisão cobriu os pontos de risco, a configuração e os fluxos de login.
- Não houve teste de penetração nem análise de tráfego de rede real.
- Não há parecer jurídico sobre LGPD. A análise é técnica.
- Não foi verificado o estado do CI no GitHub.
- Não foi verificado o Figma nesta auditoria.
- Não foi verificado o status das contas de loja (Play e App Store).

## Histórico de versões
| Versão | Data | Alteração |
|---|---|---|
| 1.0 | 30/11/2026 | Primeira auditoria do projeto |
| 1.1 | 30/11/2026 | Declaração do frontend (Figma) e atualização após o PR #14 |
