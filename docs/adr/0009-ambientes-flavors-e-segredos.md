# ADR 0009 — Ambientes, flavors e segredos

**Status:** proposta (flavors Android já existem; regra de segredos vale desde já)
**Data:** 2026-11-30
**Relacionadas:** `docs/ARCHITECTURE.md` (ambientes), [ADR 0004](0004-servidor-e-exposicao.md), [ADR 0010](0010-build-distribuicao-e-contas.md)

## Contexto
- Existem três entradas (`main_dev`, `main_homologacao`, `main_producao`) e uma de alfa (`main_alpha`).
- As URLs reais de homologação e produção ainda são placeholders (`*.invalid`).
- O `apptoken` do SIGWS e as URLs da intranet são sensíveis. Já há um `.env` local (fora do Git) e um `.env.example`.
- Pedido explícito do time: **nenhum token, `.env` ou URL de API (mesmo de teste) pode ir para o repositório, para PR, para capturas de tela ou para o APK de demonstração.**

## Decisão proposta
1. **Cada ambiente tem sua URL por `--dart-define=API_BASE_URL`**, nunca fixa no código. Os valores reais ficam no cofre do CI ou no servidor, não no repositório.
2. **`.env` só na máquina do desenvolvedor**, nunca commitado (já no `.gitignore`). `.env.example` contém apenas nomes de variáveis e placeholders (`<host-da-intranet>`), sem valor real.
3. **Alfa de demonstração não lê segredo nenhum.** `main_alpha` usa só JSON, então o APK de reunião não pode conter URL nem token. Verificado por teste (ver seção de build do relatório).
4. **Nunca colar valores** de `.env`, de logs do BFF ou de URLs internas em chat, issue, PR ou documento. Escrever `<placeholder>`.
5. **Se um segredo vazar**, a CTIC revoga o `apptoken` e o time troca o valor em todos os ambientes no mesmo dia.
6. **Flavors:** `dev` (mock local), `homologacao` (API de homologação), `producao` (API de produção). Os nomes de `applicationId` seguem o `ARCHITECTURE.md`.

## Alternativas consideradas
- **URL fixa no código por ambiente:** simples, mas expõe a URL no repositório. Descartada.
- **Arquivo de configuração versionado com valores reais:** descartada pela regra de não versionar segredo.
- **Flavor iOS agora:** adiado até haver build iOS (ADR 0010).

## Consequências
- Cada desenvolvedor precisa do próprio `.env` para falar com o BFF real.
- O CI não consegue testar integração real sem um segredo de CI (a definir com a CTIC). Até lá, o CI roda só com mock.

## Perguntas para decidir
1. Onde ficam os segredos de homologação: cofre do GitHub Actions ou servidor da CTIC?
2. Você confirma que o APK de demonstração deve ser gerado só com `main_alpha`, sem qualquer configuração de API?

## Histórico
| Data | Alteração |
|---|---|
| 2026-11-30 | Proposta inicial |
