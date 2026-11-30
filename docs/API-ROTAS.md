# Inventário de rotas — o que temos e o que falta

> Atualizado em 30/11/2026. Fonte: código do BFF (`bff/`), contrato `mock/openapi.yaml`, repositórios do app (`lib/`) e `docs/PERGUNTAS-CTIC.md`.
> Hosts, caminhos internos e tokens **não** aparecem aqui. Ver ADR 0009.

## 1. O que temos hoje

| Rota | Onde | Estado | Observação |
|---|---|---|---|
| `GET /saude` | BFF | Pronta | Retorna `status: ok`. Usada para monitoramento. |
| `POST /auth/login` | BFF (contrato do app) | Pronta em teste local | Valida CPF e senha no SIGWS. Devolve nome, vínculos (provisórios) e token temporário. |
| `POST /auth/vinculo` | BFF (contrato do app) | Pronta em teste local | Troca o token temporário pelo definitivo. Vínculo ainda provisório. |
| Login no SIGWS | Serviço da CTIC | Confirmada | Credencial certa devolve dados pessoais; **sem token e sem vínculos**; credencial errada devolve 400 sem corpo. |
| Rotas futuras do BFF | BFF | 501 "ainda não disponível" | Respondem 501 com sessão definitiva e 401 sem sessão. Já mapeadas em `rotasPlanejadas`. |
| Alfa (JSON fictício) | App | Pronto | Turmas, frequência, documentos, perfil e ajuda vêm de `assets/mock/`. **Não há chamada de dados ao backend.** |

## 2. O que falta — por recurso

Coluna **Alfa 0.2**: entra no próximo marco se a CTIC responder ou se o plano B for aceito (ADR 0003).

| # | Recurso (função) | Rota proposta | Requisito | Precisa de | Alfa 0.2 | Plano B se não existir |
|---|---|---|---|---|---|---|
| R-01 | Capacidades do app | `GET /capacidades` | ADR 0003 | Só o BFF (nós decidimos) | **Sim** | — (é o próprio plano) |
| R-02 | Refresh e logout | `POST /auth/refresh`, `POST /auth/logout` | RF-003, RF-004 | BFF (refresh) | **Sim** (no BFF) | Sessão curta e novo login |
| R-03 | Vínculos reais | `GET /vinculos` | RF-002 | CTIC (rota de vínculos) | Não | Vínculo provisório, rotulado |
| R-04 | Turmas do semestre | `GET /turmas?semestre=` | RF-007 | CTIC | **Sim, se houver rota** | Mock (demo) ou "Em breve" |
| R-05 | Frequência por turma | `GET /turmas/{id}/frequencia` | RF-008 | CTIC | Sim, se houver rota | "Em breve" |
| R-06 | Notas por turma | `GET /turmas/{id}/notas` | RF-009 | CTIC | Sim, se houver rota | "Em breve" (sem notas no piloto, se a chefia aceitar) |
| R-07 | Resumo do semestre (CR, integralização) | `GET /aluno/resumo` | RF-005 | CTIC | Não | "Em breve" |
| R-08 | Provas e atividades marcadas | `GET /aluno/agenda` | RF-006 | CTIC | Não | "Em breve" |
| R-09 | Documentos (lista e PDF) | `GET /documentos`, `GET /documentos/{id}` | RF-010 | Secretaria e CTIC | Não | "Sob pedido" e orientação de retirada |
| R-10 | Perfil (leitura) | `GET /perfil` | RF-012 | CTIC (ou só o login) | Não | Nome e vínculo do login |
| R-11 | Notificações | `GET /notificacoes` | RF-015 | CTIC | Não (P2) | Sino sem conteúdo |
| R-12 | Ajuda e contatos | `GET /ajuda` | RF-014 | Equipe (conteúdo fixo) | Não | Conteúdo local (já existe) |
| R-13 | Docente: turmas e alunos | `GET /docente/turmas`, `GET /turmas/{id}/alunos` | RF-017 | CTIC e chefia (escopo) | Não | Fora do piloto |
| R-14 | Docente: lançar frequência e notas | `POST /turmas/{id}/frequencia`, `POST /turmas/{id}/notas` | RF-018 | CTIC, regra de permissão | Não | Fora do piloto |
| R-15 | Matrícula | a definir | RF-022 | Secretaria e CTIC | Não | Fora do piloto |

## 3. Como o app deve tratar uma rota ausente (regra)

1. A tela consulta a capacidade do recurso (R-01).
2. Se a capacidade for `false`, mostra **"Em breve"** ou **"Indisponível no momento"**, com o texto da ADR 0003.
3. Nunca chama uma rota presumida.
4. Para cada recurso, o plano B está escrito antes da história entrar no sprint.

## 4. Pedido à CTIC (rascunho do que pedir)

Pedir na mesma reunião, em uma lista só:
1. Lista de rotas que o `appname`/`apptoken` pode chamar (escopo).
2. Confirmação de **quais recursos existem**: vínculos, turmas, frequência, notas, resumo, documentos, perfil.
3. Para cada rota existente: formato, cabeçalhos e se exige token de usuário.
4. Se não houver rota para algum recurso: se existe **visão de leitura** ou exportação que o BFF possa consumir (plano B da ADR 0003).
5. Ambiente de homologação com dados fictícios e limite de chamadas.
6. Tempo de vida do token e se há refresh.

Perguntas detalhadas em `docs/PERGUNTAS-CTIC.md` (13 perguntas, sem resposta até 30/11/2026).

## 5. Resumo de disponibilidade

| Situação | Quantidade |
|---|---|
| Rotas prontas no BFF | 2 (+ `/saude`) |
| Rotas confirmadas pela CTIC | 1 (login, sem token e sem vínculos) |
| Recursos de dados sem rota confirmada | 13 (R-03 a R-15) |
| Rotas que o BFF pode criar sem a CTIC | 2 (R-01 e R-02) |

## Histórico
| Data | Alteração |
|---|---|
| 2026-11-30 | Primeiro inventário |
