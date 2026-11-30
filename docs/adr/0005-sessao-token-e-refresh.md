# ADR 0005 — Sessão, token e refresh

**Status:** proposta (token do BFF implementado; refresh depende da CTIC)
**Data:** 2026-11-30
**Relacionadas:** [ADR 0002](0002-bff-em-dart.md), `docs/ARCHITECTURE.md` (seção Sessão)

## Contexto
- Hoje o fluxo é: login no SIGWS (CPF e senha) → BFF guarda o `apptoken` e emite token de sessão HMAC-SHA256 → app guarda o token em armazenamento seguro.
- O app não tem refresh de token nem logout que revogue no servidor.
- A CTIC não informou tempo de vida de token nem se o SIGWS emite token próprio (`docs/PERGUNTAS-CTIC.md`, perguntas 1 a 3).
- Regra inegociável (`AGENTS.md`): **senha nunca no aparelho**; só token de curta duração em armazenamento seguro.

## Decisão proposta
1. **Token do app de curta duração.** Proposta: 30 minutos de acesso.
2. **Refresh no BFF, não no SIGWS.** Um refresh token opaco, de uso único, guardado no armazenamento seguro, troca por novo par de tokens. A troca fica no BFF, então o `apptoken` nunca sai do servidor.
3. **Logout revoga no BFF.** `POST /auth/logout` invalida o refresh token. Com isso, um aparelho roubado perde o acesso.
4. **Sessão expirada** leva o usuário ao login preservando a tela de destino (ver o relatório do projeto, seção de telas).
5. **Sem "lembrar senha".** Entrada rápida só por digital (RF-016), que destrava o refresh token local, não gera um novo token de SIG.
6. **Reinício do BFF invalida sessões** enquanto o `BFF_SEGREDO` não for fixo. Em homologação o segredo é fixo.

## Alternativas consideradas
- **Token do SIGWS repassado ao app.** Não existe hoje e, se existir, precisa de decisão da CTIC.
- **Sessão longa (dias).** Mais cômodo, mas aumenta o risco de aparelho perdido. Descartada como padrão; pode ser revista por decisão da chefia.
- **Sessão só em memória (sem refresh).** Obriga novo login a cada abertura. Aceitável no alfa, não no piloto.

## Consequências
- Mais um endpoint (`/auth/refresh`) e um armazenamento de refresh no BFF. Em múltiplas instâncias, o armazenamento precisa ser comum (ADR 0004).
- O app ganha um interceptor que tenta o refresh uma vez antes de mandar para o login.
- Com 30 minutos, usuários que deixam o app aberto precisarão entrar de novo com frequência. Isso pode ser ajustado pela chefia.

## Perguntas para decidir
1. Você aceita 30 minutos de acesso e refresh no BFF? Ou prefere outro prazo?
2. Logout deve revogar no servidor (recomendado) ou só limpar o aparelho?
3. Vamos incluir refresh já no alfa 0.2, ou só depois da resposta da CTIC?

## Histórico
| Data | Alteração |
|---|---|
| 2026-11-30 | Proposta inicial |
