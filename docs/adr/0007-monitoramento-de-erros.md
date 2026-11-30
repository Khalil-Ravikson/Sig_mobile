# ADR 0007 — Monitoramento de erros: Sentry self-hosted

**Status:** proposta (recomendação: adiar a instalação até o servidor existir; decidir a ferramenta agora)
**Data:** 2026-11-30
**Relacionadas:** ADR 0001 (Sentry self-hosted), `docs/ARCHITECTURE.md` (decisão 5)

## Contexto
- A ADR 0001 propõe Sentry self-hosted. Não há servidor para isso (ADR 0004).
- Erros de app e de BFF precisam ser vistos sem vazar dado pessoal (`AGENTS.md`: nada de CPF, senha, token ou dado de aluno em log).
- Hoje o app e o BFF gravam log no console, com a regra de não registrar dado pessoal (teste `integracao_test.dart` do BFF).

## Decisão proposta
1. **Agora:** manter log no console, com regra e teste de privacidade (já existe no BFF; falta no app, ver auditoria AUD-09).
2. **Quando houver servidor (ADR 0004):** instalar Sentry self-hosted, com: envio **desligado** para dados pessoais (`sendDefaultPii = false`), filtro que remove CPF, senha, token e e-mail antes do envio, e retenção curta (a definir).
3. **Se o Sentry não for aprovado pela CTIC**, a alternativa é um log estruturado no servidor, com as mesmas regras de filtro.

## Alternativas consideradas
- **Sentry SaaS (nuvem):** envia dados para fora da UEMA. Descartado.
- **Crashlytics (Firebase):** mesmo problema de operador externo da ADR 0006.
- **Só log no servidor:** mais simples; não agrupa erros do aparelho.

## Consequências
- Sem monitoramento no alfa, a equipe depende de relatos e do console. Aceito para demonstração.
- A instalação do Sentry é um PR separado, com `pubspec.yaml` (regra do `AGENTS.md`).

## Perguntas para decidir
1. Você aceita adiar a instalação do Sentry até o servidor da CTIC existir?
2. A CTIC aceita o Sentry self-hosted no servidor dela?

## Histórico
| Data | Alteração |
|---|---|
| 2026-11-30 | Proposta inicial |
