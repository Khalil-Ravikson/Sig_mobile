# ADR 0008 — Cache offline (drift): adiado

**Status:** proposta (recomendação: não adotar drift no alfa 0.2; revisar antes do piloto)
**Data:** 2026-11-30
**Relacionadas:** ADR 0001 (drift "só onde necessário"), `docs/PRD.md` (fora do primeiro corte)

## Contexto
- A ata de 04/11/2026 deixou cache offline fora do primeiro corte.
- O drift guardaria no aparelho dados acadêmicos (notas, frequência) em banco local. Isso é dado pessoal persistente e precisa de regra de retenção e limpeza ao sair.
- Hoje o app não tem dado de backend para cachear (ADR 0003: rotas ausentes).

## Decisão proposta
1. **Não instalar drift** (`pubspec.yaml` continua sem ele) até existir rota real e decisão de retenção.
2. **Cache em memória por sessão** é aceito para evitar chamadas repetidas.
3. **Quando o cache entrar** (antes do piloto, se a chefia pedir "sem conexão com dados"), guardar somente o necessário para a tela, cifrado se possível, apagado no logout e com prazo máximo (a definir).
4. **Sem conexão** mostra o estado de erro, até a decisão sobre o comportamento sem conexão (pendente).

## Alternativas consideradas
- **drift agora:** resolve offline, mas cria persistência de dado pessoal sem rota para alimentá-la.
- **Hive ou shared_preferences:** mais simples, sem consulta relacional e com a mesma exigência de proteção.

## Consequências
- Usuário sem rede não vê a última consulta. Aceito no alfa.
- Pacote novo só entra com aviso prévio (`AGENTS.md`).

## Perguntas para decidir
1. Você aceita adiar o cache offline até depois da primeira integração real?
2. Se a chefia exigir "ver a última nota sem internet" no piloto, aceitamos cache com apagamento no logout?

## Histórico
| Data | Alteração |
|---|---|
| 2026-11-30 | Proposta inicial |
