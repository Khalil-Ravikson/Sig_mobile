# Testa a rota de login do SIGWS e imprime SO A ESTRUTURA da resposta
# (nomes dos campos e tipos), sem nenhum valor. A saida pode ser colada no chat/PR.
#
# Uso (na rede da UEMA):  .\scripts\testar-login-sigws.ps1
#                         .\scripts\testar-login-sigws.ps1 -Completo   (JSON inteiro, so no seu terminal)
# Le SIGWS_URL, SIGWS_APPNAME e SIGWS_APPTOKEN do .env na raiz do projeto.
# CPF e senha sao digitados na hora (ocultos) e nunca sao gravados nem impressos.

param([switch]$Completo)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\_comum.ps1"

$cfg = Carregar-Env
$cpf = Ler-Segredo 'CPF (so digitos; use um de teste)' $true
$senha = Ler-Segredo 'Senha' $true

try {
    $corpo = @{ login = $cpf; senha = $senha } | ConvertTo-Json -Compress
    $cab = @{ appname = $cfg['SIGWS_APPNAME']; apptoken = $cfg['SIGWS_APPTOKEN'] }
    Write-Host "`n--- Estrutura da resposta (sem valores) ---`n"
    Mostrar-Resposta (Invocar-Sigws $cfg['SIGWS_URL'] 'POST' $cab $corpo) $Completo.IsPresent
}
finally { $senha = $null; $cpf = $null; $corpo = $null }
