# ADR 0004 — Servidor do BFF e exposição à internet

**Status:** proposta (aguardando a CTIC)
**Data:** 2026-11-30
**Relacionadas:** [ADR 0002](0002-bff-em-dart.md), [ADR 0009](0009-ambientes-flavors-e-segredos.md)

## Contexto
- A hospedagem da UEMA é on-premises (`AGENTS.md`). O SIGWS só responde na intranet.
- O BFF precisa alcançar a intranet e ser alcançado pelo celular do aluno.
- Os dois caminhos de exposição têm custos diferentes: VPN exige que o aluno instale e use VPN; HTTPS público exige certificado, proteção e decisão institucional.
- O BFF roda como container Docker (`bff/Dockerfile`, `bff/docker-compose.yml`). Não há servidor definido.

## Decisão proposta
1. **Sistema operacional e runtime:** servidor Linux com Docker, a ser disponibilizado pela CTIC. A imagem do BFF é a mesma usada em teste.
2. **Homologação primeiro, produção depois.** Homologação com acesso só pela rede da UEMA (intranet ou VPN do time). Produção só após aprovação da CTIC.
3. **HTTPS obrigatório** em qualquer ambiente acessível fora da intranet. HTTP só na máquina de desenvolvimento (regra já existente no app, debug apenas).
4. **Segredos fora da imagem:** `apptoken` e `BFF_SEGREDO` entram por variável de ambiente no servidor, nunca dentro da imagem nem no repositório.
5. **Sem exposição pública no piloto** se a CTIC ainda não aprovar. Nesse caso, o piloto usa VPN institucional.

## Alternativas consideradas
- **BFF na intranet, sem celular.** Não atende o uso real.
- **BFF público sem VPN.** Exige decisão de segurança da CTIC e proteção de borda (limite de taxa, WAF). Não recomendado sem a CTIC.
- **BFF em nuvem externa.** Descartada por `AGENTS.md` (hospedagem on-premises) e por LGPD.

## Consequências
- A homologação depende da CTIC. Sem servidor, o alfa continua local.
- Acesso por VPN limita o piloto a quem tem VPN, o que pode reduzir o público de ~3 mil.
- O BFF precisa de monitoramento de saúde (`GET /saude`) e de reinício automático.
- O limitador de tentativas e o segredo temporário vivem em memória (ADR 0002). Em mais de uma instância, isso precisa de armazenamento comum.

## Perguntas para decidir
1. O piloto pode começar **por VPN** enquanto a CTIC decide sobre exposição pública?
2. A CTIC oferece Linux com Docker para o BFF? Se não, aceitamos Dart no servidor como processo direto?
3. Quem é o responsável operacional do BFF depois do piloto: CTIC, equipe do app ou os dois?

## Histórico
| Data | Alteração |
|---|---|
| 2026-11-30 | Proposta inicial |
