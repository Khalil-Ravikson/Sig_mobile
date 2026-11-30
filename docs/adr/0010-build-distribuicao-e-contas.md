# ADR 0010 — Build, distribuição e contas de loja

**Status:** proposta (depende de decisão da chefia sobre lojas e de conta de desenvolvedor)
**Data:** 2026-11-30
**Relacionadas:** `docs/PRD.md` ("sem previsão de publicação"), `docs/ARCHITECTURE.md` (armadilhas: assinatura de release), ata de 04/11/2026 (build iOS no Codemagic)

## Contexto
- O PRD cita Play Store e App Store como alvo, mas também diz "sem previsão de publicação". Conflito registrado.
- O release Android ainda assina com a chave de debug.
- Não há Mac: o build iOS foi decidido para o Codemagic (ata de 04/11/2026). Não há conta Codemagic nem flavor iOS.
- Não há conta de desenvolvedor Google Play nem Apple confirmada.

## Decisão proposta
1. **Distribuição por etapas:**
   - **Alfa para reunião:** APK de demonstração, enviado por canal interno. Sem loja. Assinado com chave de debug, explicitamente marcado como não produtivo.
   - **Piloto:** APK de release assinado com chave própria (fora do repositório), e IPA via TestFlight quando houver conta Apple. Público limitado.
   - **Publicação pública:** só depois da decisão da chefia sobre lojas (D-06).
2. **Chave de assinatura Android:** gerar uma chave de release, guardar fora do repositório, configurar `key.properties` (já ignorado). Antes do piloto, obrigatório.
3. **iOS:** flavors iOS e pipeline no Codemagic só quando houver conta Apple e decisão do time. Não bloqueia Android.
4. **Titularidade das contas:** conta de desenvolvedor da UEMA (instituição), não pessoal. Decisão da chefia.

## Alternativas consideradas
- **Publicar já na Play Store:** exige conta, política de privacidade pública, classificação e decisão institucional. Prematuro.
- **Distribuir via link do Drive:** rápido para reunião; não serve para piloto por questão de segurança e atualização. Aceito só para o alfa.

## Consequências
- O alfa para reunião pode ser distribuído hoje. O piloto depende de chave de release e conta.
- Cada APK de teste fica identificado pela versão e pela marca "alfa" no nome.

## Perguntas para decidir
1. O alfa de reunião pode ser enviado por canal interno (Drive, e-mail institucional)? Confirme quem recebe.
2. As contas de loja serão da UEMA? Quem é o titular?
3. Piloto por APK direto (sem loja) é aceitável para a chefia?

## Histórico
| Data | Alteração |
|---|---|
| 2026-11-30 | Proposta inicial |
