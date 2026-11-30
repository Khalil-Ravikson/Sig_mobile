# ADR 0006 — Push (FCM) com conteúdo genérico: adiado

**Status:** proposta (recomendação: adiar; decisão depende do encarregado de dados e da CTIC)
**Data:** 2026-11-30
**Relacionadas:** `docs/PRD.md` (fora de escopo), `docs/ARCHITECTURE.md` (decisão 4 em aberto)

## Contexto
- O PRD e a ata de 04/11/2026 deixaram push **fora do primeiro corte**.
- A ADR 0001 propõe FCM (Firebase) com conteúdo genérico, e o conteúdo real buscado no servidor da UEMA (`AGENTS.md`).
- FCM envia uma mensagem por servidor do Google. Mesmo com texto genérico, o token do aparelho é um identificador pessoal e a conta do Firebase é um operador de dados fora da UEMA. Isso precisa de análise de LGPD.
- Não há conta Firebase, `google-services.json` nem decisão de uso no repositório, e isso é correto (o arquivo não pode ir ao Git).

## Decisão proposta
1. **Não implementar push no alfa 0.2 nem no piloto.** O aluno vê avisos ao abrir o app (sino e Início), o que cobre o caso de uso sem push.
2. **Quando push entrar**, usar FCM somente com: (a) texto genérico ("Você tem uma novidade no SIGUEMA"); (b) conteúdo buscado no BFF após abrir o app; (c) token do aparelho guardado no BFF, com finalidade declarada e exclusão ao sair; (d) análise de LGPD e contrato com o operador antes do uso.
3. **Alternativa de servidor próprio** (APNs e FCM diretamente da UEMA ou gateway institucional) fica registrada, sem recomendação agora.

## Alternativas consideradas
- **FCM agora:** mais cedo, mas exige análise de LGPD e conta de operador.
- **Notificação local (sem servidor):** só dispara quando o app já está em uso. Não serve para avisos novos.
- **Sem notificações:** escolha atual, coerente com o PRD.

## Consequências
- O sino de notificações (RF-015) funciona só ao abrir o app, até decisão.
- O pacote `firebase_messaging` não entra no `pubspec.yaml` até esta ADR ser aceita (regra: pacote novo se avisa antes).

## Perguntas para decidir
1. Você concorda em adiar push para depois do piloto?
2. Se for preciso push no piloto, a UEMA aceita FCM (operador fora da instituição) ou prefere gateway institucional?
3. Quem é o encarregado de dados da UEMA para a análise de LGPD?

## Histórico
| Data | Alteração |
|---|---|
| 2026-11-30 | Proposta inicial (recomenda adiar) |
