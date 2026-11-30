# ADR 0011 — Padrões de desenvolvimento e escalonamento

**Status:** proposta (recomendada para o time de 2 devs; aceitar na próxima revisão de sprint)
**Data:** 2026-11-30
**Relacionadas:** `AGENTS.md` (fluxo de trabalho), [ADR 0003](0003-dados-sem-rota-capacidades.md), [ADR 0001](0001-stack-e-arquitetura.md)

## Contexto
- Time de 2 devs, 1 designer, 1 infra e 1 chefia. Sem PO nem Scrum Master formais.
- O projeto já tem regras boas no `AGENTS.md` (camadas, `Result<T>`, PR pequeno, revisão cruzada). Faltava dizer **como** elas se aplicam quando o projeto crescer (alfa 0.2, piloto, depois).
- Risco observado na auditoria: trabalho grande sem commit e branch com alfa, BFF, docs e scripts misturados (AUD-01).

## Decisão proposta

### 1. Fluxo de trabalho (trunk-based com PR curto)
- `main` é a branch oficial. Toda mudança entra por PR revisado pelo outro dev.
- Branches curtas: `feat/`, `fix/`, `docs/`, `chore/`, `test/`, `refactor/` (já no `AGENTS.md`).
- Uma branch = um assunto. Se passar de ~400 linhas, dividir.
- Alfa por marco: `alpha-0.0.1` (demonstração, tag na `main`), `alpha-0.2` (capacidades e planos B; ver goal no relatório).

### 2. Contrato antes da tela (contract-first)
- Antes de uma tela consumir dado, o contrato entra no `mock/openapi.yaml` e no mock WireMock.
- Tela só é dada como pronta com: (a) contrato, (b) mock, (c) teste de widget com estados (carregando, vazio, erro, sem conexão, indisponível).
- Rota ausente: a tela usa a capacidade (ADR 0003), nunca uma rota presumida.

### 3. Camadas e fronteiras (já existentes; reforçar)
- `presentation → domain ← data`. Só `*_api.dart` usa `dio`. Repository devolve `Result<T>`.
- Uma feature não importa a `data/` de outra.
- Dados do SIG passam por DTO e Mapper. O modelo de domínio não herda o formato do SIG.

### 4. Padrões que sustentam o escalonamento
| Padrão | Onde aplicar | Por quê |
|---|---|---|
| Repository com implementações trocáveis (API, mock JSON, mock WireMock) | Toda feature de dados | Alfa e piloto usam a mesma tela |
| Capacidades e feature flags vindos do BFF | Turmas, notas, docente | Liga e desliga função sem novo build |
| Adapter (anti-corruption layer) no BFF | Entre SIG e contrato do app | Mudança no SIG não quebra o app |
| Sealed classes / `AsyncValue` para estados | Toda tela | Estados de erro e vazio não são esquecidos |
| Configuração por `--dart-define` | Ambientes | ADR 0009 |
| Teste de privacidade (log e armazenamento) | BFF e app | Regra de LGPD vira teste, não só texto |

### 5. Critérios de pronto (Definition of Done)
- `dart format`, `flutter analyze` e `flutter test` limpos (CI).
- Estados de tela cobertos por teste.
- Nenhum segredo, URL real ou dado pessoal em código, teste, print ou documento.
- Documentação e ADR atualizadas quando a decisão mudar.

### 6. Papéis no fluxo (sem cargo novo)
- Quem escreve não aprova o próprio PR.
- Quem toca `core/`, `pubspec.yaml` ou contrato da API abre PR separado e avisa o outro dev antes.
- Decisão de produto fica com a chefia; decisão técnica fica com o time e vira ADR.

## Alternativas consideradas
- **Git Flow com `develop`:** mais cerimônia do que 2 devs precisam.
- **Feature branches longas:** é o padrão que gerou o trabalho grande sem commit hoje. Descartada.
- **Microserviços e Clean Architecture completa:** descartados pela ADR 0001 (complexidade desnecessária para o porte).

## Consequências
- O primeiro PR de cada feature é pequeno e o contrato vem junto.
- Escalar para mais devs depende de manter as fronteiras (`presentation → domain ← data`) sem exceção.

## Perguntas para decidir
1. Você aceita `main` como branch oficial e PRs curtos com revisão cruzada?
2. Aceita `alpha-0.0.1` e `alpha-0.2` como tags de marco?
3. Quem é o outro dev revisor de cada PR (nome e papel)?

## Histórico
| Data | Alteração |
|---|---|
| 2026-11-30 | Proposta inicial |
