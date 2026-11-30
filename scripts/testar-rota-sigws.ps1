# Testa UMA rota do SIGWS por vez e imprime a estrutura da resposta (sem valores).
# Use so rotas que a CTIC informou ou liberou: nao e ferramenta de varredura (1 chamada por execucao).
#
# Uso:  .\scripts\testar-rota-sigws.ps1 -Caminho /api/notas
#       .\scripts\testar-rota-sigws.ps1 -Caminho /api/notas -ComToken -CabecalhoToken token
#       .\scripts\testar-rota-sigws.ps1 -Caminho /api/x -Metodo POST -CorpoJson '{"campo":1}'
#
# O endereco base (esquema + servidor) vem do SIGWS_URL do .env; appname e apptoken tambem.
# -ComToken pede o token de sessao oculto (nao fica gravado). O NOME do cabecalho do token
# ainda e desconhecido: pergunte a CTIC e passe em -CabecalhoToken.
# Mensagens de erro curtas (message, erro...) aparecem; o resto so como tipo/tamanho.
# Parar nao exige nada: o script faz uma chamada e termina.

param(
    [Parameter(Mandatory)][ValidatePattern('^/[A-Za-z0-9_\-/\.\?=&]*$')][string]$Caminho,
    [ValidateSet('GET', 'POST')][string]$Metodo = 'GET',
    [string]$CorpoJson = '',
    [switch]$ComToken,
    [string]$CabecalhoToken = 'token',
    [switch]$Completo
)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\_comum.ps1"

# Montar-Url: esquema + servidor do SIGWS_URL + o caminho pedido (sem "..").
function Montar-Url([string]$sigwsUrl, [string]$caminho) {
    if ($caminho -match '\.\.') { throw 'Caminho invalido.' }
    return ([Uri]$sigwsUrl).GetLeftPart([UriPartial]::Authority) + $caminho
}

$cfg = Carregar-Env
$url = Montar-Url $cfg['SIGWS_URL'] $Caminho
$cab = @{ appname = $cfg['SIGWS_APPNAME']; apptoken = $cfg['SIGWS_APPTOKEN'] }
if ($ComToken) { $cab[$CabecalhoToken] = Ler-Segredo 'Token de sessao' $true }
if ($Metodo -eq 'POST') { Write-Host 'ATENCAO: POST pode alterar dados no servidor.' -ForegroundColor Yellow }

try {
    Write-Host "`n$Metodo $Caminho`n"
    Mostrar-Resposta (Invocar-Sigws $url $Metodo $cab $CorpoJson) $Completo.IsPresent
}
finally { $cab = $null }
