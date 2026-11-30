# Relatório do projeto SIGUEMA Mobile — alfa 0.0.1

| Campo | Valor |
|---|---|
| Responsável | Khalil Ravikson |
| Data | 30/11/2026 |
| Versão | 1.0 |
| Branch | `feat/alpha-0.0.1` (PR [#14](https://github.com/Khalil-Ravikson/Sig_mobile/pull/14) para `main`) |
| Próxima branch | `feat/alpha-0.2` (criada, sem commits) |
| Status | Alfa para demonstração em reunião. Não é versão de piloto. |

## 1. Resumo

- O app mobile do SIG-UEMA (discentes e docentes) está em **alfa**. O login real já funciona em teste, pelo BFF, contra o serviço de login da CTIC.
- **Os dados acadêmicos ainda não são reais.** Turmas, frequência, notas, documentos e perfil usam JSON fictício no alfa. Nenhuma rota de dados está confirmada pela CTIC.
- **O visual (frontend) ainda está em desenvolvimento no Figma.** As telas do alfa são protótipo e não foram aprovadas por usuários nem pela chefia.
- O bloqueio principal é a **liberação de rotas de dados pela CTIC**. Para não depender disso, propus a regra "capacidade antes da rota" (ADR 0003), com plano B por recurso.
- Hoje há **11 ADRs** (0001 a 0011): 0001 e 0002 existentes, 0003 a 0011 propostas nesta data, aguardando decisão.
- A auditoria de 30/11 está em `docs/relatorio/auditoria-2026-11-30.md`. Dos achados, o controle de versão foi tratado neste PR (commits por tema, sem arquivos locais). O achado de privacidade do modo debug foi tratado em parte: há teste que impede o uso em homologação e produção, mas o modo debug do BFF continua disponível para testes locais (ver pergunta 18).

## 2. Números

| Item | Valor |
|---|---|
| Testes do app | 278 passando |
| Testes do BFF | 21 passando |
| `dart format`, `flutter analyze` | Limpos |
| ADRs | 11 (2 existentes, 9 novas) |
| Rotas prontas no BFF | 2 de login, mais `/saude` |
| Recursos de dados sem rota confirmada | 13 (ver `docs/API-ROTAS.md`) |
| Commits neste PR | 5, por tema |
| APK de demonstração | 52,5 MB, sem segredo (checado) |

## 3. Estado das funções

| Função | Estado | Dados |
|---|---|---|
| Login por CPF e senha | Pronto no alfa; real via BFF em teste | Real no teste; fictício no alfa |
| Escolha de vínculo | Pronto no alfa | Vínculo provisório no BFF |
| Sessão e token seguro | Pronto | Token de curta duração |
| Início e Turmas | Pronto no alfa | Fictício |
| Turma virtual (frequência, notas) | Pronto no alfa; notas sem desenho final | Fictício |
| Documentos | Pronto no alfa; sem PDF real | Fictício |
| Perfil, Configurações, Ajuda | Pronto no alfa | Fictício |
| Entrar com digital | Em andamento; não ligado às rotas | — |
| Docente | Wireframe no Figma; não implementado | — |
| Push, cache offline, monitoramento | Adiados (ADRs 0006 a 0008) | — |

## 4. Declaração sobre o frontend (visual)

**O visual do app ainda está em desenvolvimento no Figma.** Isso vale para todas as telas.

- Fonte do design: [SIGUEMA Mobile — UI/UX Research (Figma)](https://www.figma.com/design/1mlDbgjkCV77fX1cJGnthM/SIGUEMA-Mobile-%E2%80%94-UI-UX-Research?node-id=190-2).
- As telas do alfa seguem o Figma nas partes marcadas como "oficiais" em `docs/DESIGN-SYSTEM.md`. As demais são extrapolações da equipe.
- Pendências visuais conhecidas: tela de Notas (sem desenho), tela de docente, tela de escolha de vínculo no estilo do login, tela de retorno com digital, modo de alto contraste (proposta, a confirmar), e textos de estado vazio e sem conexão.
- Não há teste de usabilidade com alunos ou docentes ainda.

## 5. API e integração — como explicar

**Hoje, o fluxo real é este:**

```
Celular (app)  ──►  BFF (servidor do projeto)  ──►  Serviço de login da CTIC (SIGWS)
                         │
                         └── guarda o segredo de integração; o app nunca vê
```

1. O app envia CPF e senha ao BFF.
2. O BFF repassa ao serviço da CTIC. A CTIC responde com dados da pessoa, **sem token e sem vínculos**.
3. O BFF guarda o segredo de integração (só no servidor), emite um token de sessão de curta duração e devolve ao app só nome e vínculos.
4. O app guarda o token no armazenamento seguro do aparelho. Senha nunca fica no aparelho.

**O que o BFF não faz ainda:** dados acadêmicos (turmas, frequência, notas), refresh, logout com revogação. Essas rotas respondem "ainda não disponível" (HTTP 501).

**Como o app vai lidar com rota ausente** (ADR 0003): cada tela consulta uma capacidade. Se não existir, mostra "Em breve" ou "Indisponível no momento". Nenhuma tela é reescrita quando a CTIC responder.

## 6. Rotas: o que temos e o que falta

Inventário completo em [`docs/API-ROTAS.md`](../API-ROTAS.md).

**Temos**
- `POST /auth/login` (BFF): pronta em teste local.
- `POST /auth/vinculo` (BFF): pronta em teste local, vínculo provisório.
- `GET /saude` (BFF): pronta.
- Login no serviço da CTIC: confirmado (sem token, sem vínculos).

**Faltam (prioridade para o alfa 0.2)**
1. `GET /capacidades` (BFF): hoje não existe. Eu recomendo criar já, porque não depende da CTIC.
2. `POST /auth/refresh` e `POST /auth/logout` (BFF): não dependem da CTIC.
3. Turmas, frequência e notas: dependem da CTIC. Pedido de rota ou de visão de leitura.
4. Resumo (CR e integralização), provas e atividades, documentos e perfil: dependem da CTIC e da secretaria.
5. Vínculos reais: dependem da CTIC.
6. Docente (turmas, alunos, lançamento): depende da CTIC e de decisão de escopo.

**Plano B para notas, caso a rota nunca exista:** a tela de notas fica "Em breve" no piloto (se a chefia aceitar); a CTIC pode oferecer uma visão de leitura; o scraping das páginas do SIGAA com a senha do aluno fica proibido sem autorização formal (ADR 0003).

## 7. Scripts do projeto

Ficam em `scripts/`. Nenhum imprime CPF, senha ou token.

| Script | Para que serve | Quando usar |
|---|---|---|
| `bff-iniciar.ps1` | Sobe o BFF neste computador e mostra o endereço que o celular deve usar | Testar o login com o BFF |
| `testar-login-sigws.ps1` | Chama o login do serviço da CTIC e mostra só a estrutura da resposta (nomes e tipos) | Verificar o contrato na rede da UEMA |
| `testar-rota-sigws.ps1` | Testa **uma** rota por execução, só as que a CTIC informou | Validar rotas novas quando forem liberadas |
| `log-app-android.ps1` | Mostra o log do app no celular ou emulador | Diagnóstico durante testes |
| `android-wifi.ps1` | Ajuda a conectar o celular ao computador por Wi-Fi | Quando não há cabo |
| `_comum.ps1` | Funções compartilhadas pelos outros scripts | Não rodar diretamente |

**Regra de segurança para os scripts:** o token e os dados de conexão vêm do arquivo `.env` local, que não vai para o Git. CPF e senha são digitados de forma oculta no momento do teste e não são gravados.

**Cuidado:** a opção `-Completo` (testar-login-sigws) e a opção `-DadosDebug` (bff-iniciar) mostram dados pessoais no terminal. Use só com CPF de teste e nunca cole essa saída em chat, PR ou documento.

## 8. Alfa 0.0.1 para reunião

- **Arquivo:** `build/app/outputs/flutter-apk/SIGUEMA-alfa-demo-2026-11-30.apk` (52,5 MB, gerado do `main_alpha`, sem API).
- **O que mostra:** login (com dados fictícios), Início, Turmas e turma virtual, Documentos, Perfil, Configurações e Ajuda.
- **O que não mostra:** dados reais, notas reais, PDF de documento, docente, digital.
- **Verificação feita:** o APK não contém o token, o host do serviço, nem os nomes de segredo do `.env`. A verificação usou o mesmo método com um texto de controle que foi encontrado, então a busca funciona.
- **Assinatura:** chave de debug. Serve para demonstração e não para distribuição.
- **Como enviar:** por canal interno da UEMA (ver ADR 0010). Confirmar quem recebe.

## 9. Decisões de arquitetura (ADRs)

| ADR | Assunto | Status |
|---|---|---|
| [0001](../adr/0001-stack-e-arquitetura.md) | Stack e arquitetura | Proposta, aguardando validação |
| [0002](../adr/0002-bff-em-dart.md) | BFF em Dart | Proposta; protótipo local |
| [0003](../adr/0003-dados-sem-rota-capacidades.md) | Dados sem rota: capacidades e plano B | Proposta (nova) |
| [0004](../adr/0004-servidor-e-exposicao.md) | Servidor e exposição | Proposta (nova) |
| [0005](../adr/0005-sessao-token-e-refresh.md) | Sessão, token e refresh | Proposta (nova) |
| [0006](../adr/0006-push-fcm-adiado.md) | Push adiado | Proposta (nova) |
| [0007](../adr/0007-monitoramento-de-erros.md) | Monitoramento de erros | Proposta (nova) |
| [0008](../adr/0008-cache-offline-adiado.md) | Cache offline adiado | Proposta (nova) |
| [0009](../adr/0009-ambientes-flavors-e-segredos.md) | Ambientes, flavors e segredos | Proposta (nova) |
| [0010](../adr/0010-build-distribuicao-e-contas.md) | Build, distribuição e contas | Proposta (nova) |
| [0011](../adr/0011-padroes-de-desenvolvimento-e-escalonamento.md) | Padrões de desenvolvimento | Proposta (nova) |

Nenhuma ADR foi aceita ainda. Cada uma termina com perguntas para decisão (seção 12 deste relatório consolida as perguntas).

## 10. Modo operante e padrões de desenvolvimento

Resumo da ADR 0011, para explicar em reunião:

1. **Branch oficial:** `main`. Toda mudança entra por PR revisado pelo outro dev. Ninguém aprova o próprio PR.
2. **Branches curtas:** `feat/`, `fix/`, `docs/`, `chore/`, `test/`, `refactor/`. Uma branch, um assunto.
3. **Contrato antes da tela:** a tela só é pronta com contrato, mock e testes de estado (carregando, vazio, erro, sem conexão, indisponível).
4. **Capacidade antes da rota:** tela nunca chama rota que não foi confirmada.
5. **Marcos de alfa:** `alpha-0.0.1` (demonstração), `alpha-0.2` (capacidades e planos B).
6. **Padrões para escalar:**
   - Repository com três implementações (API, JSON do alfa, mock WireMock), trocáveis sem mexer na tela.
   - Capacidades e feature flags vindos do BFF, para ligar uma função sem novo build.
   - Adapter no BFF, para que mudança no SIG não quebre o app.
   - Estados de tela com `AsyncValue` ou sealed classes, para não esquecer erro ou vazio.
   - Segredos e URLs só por `--dart-define` e cofre; nunca no repositório.
   - Teste de privacidade (log e armazenamento) como teste automatizado.
7. **Definição de pronto:** format, analyze e test limpos; estados cobertos; nenhum segredo ou dado pessoal; documentação atualizada.

## 11. Goal para o alfa 0.2 (ideias para escolher)

**Opção A — Capacidades e login completo (recomendada).**
- `GET /capacidades` no BFF.
- Refresh e logout no BFF.
- Telas de Turmas, Notas e Resumo ligadas à capacidade, com "Em breve" quando faltar rota.
- Mock WireMock alinhado ao contrato de dados, para testar integração sem a CTIC.
- Por que: não depende da CTIC e fecha o risco de arquitetura.

**Opção B — Demonstração completa com dados fictícios.**
- Tela de Notas desenhada e implementada.
- Tela de docente (wireframe do Figma).
- Testes de acessibilidade (contraste e TalkBack).
- Por que: melhora a demonstração em reunião, mas não reduz o risco técnico.

**Opção C — Pronto para homologação.**
- BFF em servidor de homologação (depende da CTIC).
- Assinatura de release Android (AUD-05).
- Monitoramento de erros (depende do servidor).
- Por que: é o caminho para o piloto, mas depende de decisões externas.

**Sugestão:** A como núcleo, com a parte de acessibilidade de B e a assinatura de release de C, que não dependem de ninguém de fora.

## 12. Perguntas para você responder

**Bloco 1 — Decisões que destravam o resto**
1. **ESIGH:** qual é o papel do ESIGH (quem administra o SIG geral) e quem na UEMA fala com ele sobre a API?
2. **Aprovador:** quem aprova o escopo do alfa e do piloto (nome e cargo)?
3. **Escopo do MVP:** docente entra no piloto? Matrícula entra? Documentos em PDF entram?
4. **Alfa 0.2:** você escolhe A, B ou C (ou combinação) para o goal?

**Bloco 2 — ADRs**
5. **Dados sem rota (ADR 0003):** aceita o princípio "capacidade antes da rota" e a regra de não usar scraping?
6. **Piloto sem notas (ADR 0003):** se a CTIC não liberar notas, o piloto pode seguir sem elas?
7. **Servidor (ADR 0004):** o piloto pode começar por VPN enquanto a exposição pública não é decidida?
8. **Sessão (ADR 0005):** 30 minutos de acesso com refresh está bom? Logout revoga no servidor?
9. **Push (ADR 0006):** concorda em adiar push para depois do piloto?
10. **Monitoramento (ADR 0007) e cache (ADR 0008):** concorda em adiar ambos?
11. **Segredos (ADR 0009):** os segredos de homologação ficam no cofre do GitHub ou no servidor da CTIC?
12. **Distribuição (ADR 0010):** o alfa de reunião pode ser enviado por canal interno? Quem é o titular das contas de loja?
13. **Padrões (ADR 0011):** aceita `main` como branch oficial, PRs curtos e as tags `alpha-0.0.1` e `alpha-0.2`? Quem revisa os PRs?

**Bloco 3 — Pedidos à CTIC (você ou o gestor encaminha)**
14. Lista de rotas que o acesso atual pode chamar e o que existe para turmas, frequência, notas, resumo, documentos e perfil (ver `docs/API-ROTAS.md`, seção 4).
15. Visão de leitura ou exportação, se não houver rota (plano B).
16. Ambiente de homologação com dados fictícios e limite de chamadas.
17. Tempo de vida do token e se há refresh.

**Bloco 4 — Pontos de cuidado**
18. **Modo debug do BFF:** confirma que o modo que devolve o cadastro completo do serviço da CTIC fica só para testes locais e pode ser desligado de vez antes do piloto?
19. **Telefone e e-mail de suporte:** o alfa mostra o e-mail de suporte (NTI) na tela de login. Esse endereço está correto para exibir ao aluno?
20. **Nome do alfa:** decidido: o alfa atual se chama 0.0.1, como no código. Confirma o próximo marco como 0.2, ou prefere 0.0.2?

## 13. Limitações deste relatório

- Não foi testado em aparelho físico Android nem iOS.
- Não há build iOS (não há Mac nem conta Codemagic).
- O PR #14 ainda não tem checks de CI reportados (o painel mostra zero checks). Confirmar no GitHub antes da revisão.
- A ramificação `main` local está atrás da `origin/main`. O PR usa a `origin/main`. Não há conflito no teste de mesclagem.
- Não há parecer jurídico sobre LGPD. A análise é técnica.
- O visual está em desenvolvimento no Figma (seção 4).

## 14. Histórico de versões

| Versão | Data | Alteração |
|---|---|---|
| 1.0 | 30/11/2026 | Primeiro relatório do alfa 0.0.1, por Khalil Ravikson |
| 1.1 | 30/11/2026 | Nome do alfa atual confirmado como 0.0.1 |
