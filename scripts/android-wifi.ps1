# Ajuda a conectar um celular Android ao PC por Wi-Fi (depuracao sem fio).
# Requer Android 11 ou mais novo, com celular e PC na MESMA rede Wi-Fi.
#
# Passo a passo no celular: Configuracoes > Opcoes do desenvolvedor >
#   "Depuracao sem fio" (ligar) > "Parear dispositivo com codigo de pareamento".
#   Anote o IP:porta DE PAREAMENTO e o codigo de 6 digitos (valem poucos minutos).
#
# Uso:  .\scripts\android-wifi.ps1 listar
#       .\scripts\android-wifi.ps1 parear      (pede IP:porta de pareamento e o codigo)
#       .\scripts\android-wifi.ps1 conectar    (pede o IP:porta da tela principal da Depuracao sem fio)
#       .\scripts\android-wifi.ps1 desconectar

param([Parameter(Position = 0)][ValidateSet('listar', 'parear', 'conectar', 'desconectar')][string]$Acao = 'listar')

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\_comum.ps1"

# Adb
#   Executa o adb encontrado por Obter-Adb com os argumentos dados.
function Adb {
    & (Obter-Adb) @args
}

# Listar-Aparelhos: mostra os aparelhos que o adb enxerga (USB e Wi-Fi).
function Listar-Aparelhos { Adb devices -l }

# Parear-Aparelho
#   adb pair <ip:porta> e depois digita o codigo (o adb pergunta). O codigo e
#   temporario e nao fica gravado em lugar nenhum por este script.
function Parear-Aparelho {
    $alvo = Read-Host 'IP:porta de PAREAMENTO (tela "Parear com codigo")'
    Adb pair $alvo
}

# Conectar-Aparelho
#   adb connect <ip:porta>. A porta aqui e outra: a da tela principal.
function Conectar-Aparelho {
    $alvo = Read-Host 'IP:porta da tela principal de Depuracao sem fio'
    Adb connect $alvo
    Listar-Aparelhos
}

# Desconectar-Aparelhos: encerra todas as conexoes por Wi-Fi.
function Desconectar-Aparelhos { Adb disconnect }

switch ($Acao) {
    'listar'       { Listar-Aparelhos }
    'parear'       { Parear-Aparelho }
    'conectar'     { Conectar-Aparelho }
    'desconectar'  { Desconectar-Aparelhos }
}
