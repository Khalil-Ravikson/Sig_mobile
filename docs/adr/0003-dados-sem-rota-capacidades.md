# ADR 0003 — Integração com o SIG e dados sem rota: capacidades e plano B

**Status:** proposta (aguardando decisão de Khalil e da chefia)
**Data:** 2026-11-30
**Relacionadas:** [ADR 0001](0001-stack-e-arquitetura.md), [ADR 0002](0002-bff-em-dart.md), `docs/API-ROTAS.md`

## Contexto
- O app precisa de turmas, frequência, notas, resumo do semestre, documentos e perfil. **Nenhuma dessas rotas existe hoje.**
- O login real (SIGWS) devolve dados pessoais, mas não devolve token nem vínculos (ADR 0002).
- O contrato `mock/openapi.yaml` cobre só `POST /auth/login` e `POST /auth/vinculo`. Não há contrato para dados acadêmicos.
- Não há confirmação de que a CTIC vá expor notas ou frequência por API. Se não expuser, o app não pode depender delas.
- Risco que esta ADR evita: escrever telas contra uma rota imaginária, descobrir que ela não existe e refazer o app.

## Decisão proposta
1. **O app só fala com capacidades, nunca com rotas presumidas.** O BFF expõe `GET /capacidades`, com um booleano por recurso (`turmas`, `frequencia`, `notas`, `resumo`, `documentos`, `perfil`, `docente`). Cada tela consulta sua capacidade antes de chamar a rota.
2. **Quando a capacidade é `false`, a tela mostra o estado "Em breve" ou "Indisponível no momento".** Não há tela quebrada e não há reescrita de tela. Esse padrão já existe no app (`RecursoIndisponivel`, `lib/backend_indisponivel.dart`).
3. **Cada recurso tem um plano B documentado** antes de entrar no escopo de uma entrega (tabela abaixo).
4. **Scraping das páginas do SIGAA com a senha do usuário não é permitido** (LGPD e fragilidade). Só entra com autorização formal e por escrito da CTIC.
5. **A `Definition of Ready` de uma história de dados exige:** rota confirmada pela CTIC **ou** plano B escolhido. Sem uma das duas, a história não entra no sprint.

### Planos B por recurso (proposta)
| Recurso | Plano A (preferido) | Plano B (sem API da CTIC) | Plano C (demonstração) |
|---|---|---|---|
| Turmas e horário | Rota da CTIC | Consulta somente leitura fornecida pela CTIC (exportação ou visão do banco) exposta pelo BFF | JSON fictício (alpha) |
| Frequência | Rota da CTIC | Idem | JSON fictício |
| Notas | Rota da CTIC | Idem; se nada existir, a função fica "Em breve" no piloto | JSON fictício |
| Resumo (CR, integralização) | Rota da CTIC | Idem; sem dado, mostrar "Em breve" | JSON fictício |
| Documentos em PDF | Rota da secretaria | Link para a solicitação ("Sob pedido") e orientação de retirada | Botão sem PDF real |
| Vínculos | Rota da CTIC | BFF com vínculo provisório, rotulado na tela | Mock |
| Perfil (dados de leitura) | Rota da CTIC | Só o nome e o vínculo, vindos do login | Mock |

### Opção de último recurso (não recomendada agora)
Abrir a página correspondente do portal do SIGAA dentro do app (navegador embutido). Exige login único (SSO) ou cookie compartilhado com a CTIC e tem experiência ruim. Só considerar se a CTIC aprovar formalmente.

## Alternativas consideradas
- **Esperar a API para desenhar as telas.** Descartada: trava o projeto em um bloqueio externo.
- **Ler as páginas do SIGAA com a senha do aluno.** Descartada: viola a LGPD e os próprios princípios do projeto, e quebra a cada mudança de página.
- **Montar o app inteiro sobre o JSON fictício.** Aceita só para demonstração (alpha). Não serve de base para o piloto.

## Consequências
- O app ganha uma camada de capacidades e um teste de "tela em breve" para cada recurso. Custo pequeno.
- A demonstração em reunião mostra o fluxo completo com dados fictícios e deixa explícito o que depende da CTIC.
- O BFF precisa do endpoint `GET /capacidades`. Hoje as rotas futuras respondem 501 (`aindaNaoDisponivel`), o que já funciona como base.
- Os planos B podem mudar o escopo do piloto (por exemplo, sem notas no piloto). A decisão de escopo fica com a chefia.

## Perguntas para decidir
1. Você aceita o princípio "capacidade antes da rota" e a regra de não usar scraping?
2. Para o piloto, aceita **liberar sem notas** (e mostrar "Em breve") se a CTIC não expuser notas a tempo?
3. Quem pede à CTIC a lista de rotas e a visão de leitura (plano B): você, o gestor ou a chefia?
4. O endpoint `GET /capacidades` pode entrar já no alfa 0.2?

## Histórico
| Data | Alteração |
|---|---|
| 2026-11-30 | Proposta inicial |
