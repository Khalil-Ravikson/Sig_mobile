# Mostra, no terminal, o log do app SIGUEMA rodando no celular/emulador Android.
#
# Uso:  .\scripts\log-app-android.ps1              (so mensagens do Flutter)
#       .\scripts\log-app-android.ps1 -Tudo        (log completo do aparelho; muito barulho)
#       .\scripts\log-app-android.ps1 -Limpar      (limpa o buffer antes de comecar)
#
# LGPD: o app nao deve registrar CPF, senha, token nem dado de aluno. Se algo
# assim aparecer aqui, e BUG: nao cole o log em issue/PR, abra o conserto.
# Para parar: Ctrl+C.

param([switch]$Tudo, [switch]$Limpar)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\_comum.ps1"

# Limpar-Log: esvazia o buffer do logcat (adb logcat -c).
function Limpar-Log([string]$adb) { & $adb logcat -c }

# Mostrar-Log
#   -Tudo: adb logcat. Padrao: adb logcat -s flutter:V (tag "flutter" = print/debugPrint do app).
function Mostrar-Log([string]$adb, [bool]$tudo) {
    if ($tudo) { & $adb logcat }
    else { & $adb logcat -s 'flutter:V' }
}

$adb = Obter-Adb
if ($Limpar) { Limpar-Log $adb }
Mostrar-Log $adb $Tudo.IsPresent
