# Sobe o BFF (Dart) neste PC e mostra o endereco que o celular deve usar.
#
# Uso:  .\scripts\bff-iniciar.ps1            (porta 4020)
#       .\scripts\bff-iniciar.ps1 -Porta 4030
#       .\scripts\bff-iniciar.ps1 -DadosDebug   (login devolve o objeto do SIGWS, CPF mascarado)
#
# Le o .env da raiz (SIGWS_URL, SIGWS_APPNAME, SIGWS_APPTOKEN). O log aparece
# neste terminal: so metodo, rota, status e tempo (sem CPF, senha ou token).
# Para parar: Ctrl+C.

param([int]$Porta = 4020, [switch]$DadosDebug)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\_comum.ps1"

# Mostrar-Enderecos
#   Imprime a URL do BFF para cada IP local e o argumento do flutter run.
function Mostrar-Enderecos([int]$porta) {
    Write-Host "`nEnderecos para o celular (mesma rede Wi-Fi do PC):"
    foreach ($ip in Obter-IpsLocais) {
        Write-Host ("  http://{0}:{1}   ->  --dart-define=API_BASE_URL=http://{0}:{1}" -f $ip, $porta)
    }
    Write-Host "Emulador Android: http://10.0.2.2:$porta`n"
}

# Iniciar-Bff
#   Entra em bff/, baixa dependencias (rapido se ja estiverem) e roda o servidor.
#   Comando usado: dart pub get / dart run (SDK do Flutter ja traz o Dart).
function Iniciar-Bff([int]$porta) {
    Push-Location (Join-Path (Obter-RaizProjeto) 'bff')
    try {
        dart pub get | Out-Null
        $env:BFF_PORTA = "$porta"
        if ($DadosDebug) { $env:BFF_DEBUG = 'true' }
        dart run bin/bff.dart
    }
    finally { Pop-Location }
}

Mostrar-Enderecos $Porta
Iniciar-Bff $Porta
