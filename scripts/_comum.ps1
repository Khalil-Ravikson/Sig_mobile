# Funcoes compartilhadas pelos scripts de scripts/ (carregue com: . "$PSScriptRoot\_comum.ps1").
# Cada funcao faz UMA coisa; nenhuma imprime CPF, senha ou token.

# Obter-RaizProjeto
#   Devolve a pasta raiz do projeto (a pasta acima de scripts/).
function Obter-RaizProjeto {
    return Split-Path -Parent $PSScriptRoot
}

# Obter-Adb
#   Procura o adb.exe: 1) ANDROID_HOME / ANDROID_SDK_ROOT, 2) pasta padrao do
#   Android Studio (%LOCALAPPDATA%\Android\Sdk), 3) PATH. Falha com mensagem clara.
#   Bibliotecas: nenhuma (so cmdlets nativos: Test-Path, Get-Command).
function Obter-Adb {
    # Join-Path falha com variavel de ambiente vazia (PowerShell 5.1): filtra antes.
    $raizes = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, (Join-Path $env:LOCALAPPDATA 'Android\Sdk')) |
        Where-Object { $_ }
    $candidatos = $raizes |
        ForEach-Object { Join-Path $_ 'platform-tools\adb.exe' } |
        Where-Object { Test-Path $_ }
    if ($candidatos) { return @($candidatos)[0] }
    $noPath = Get-Command adb -ErrorAction SilentlyContinue
    if ($noPath) { return $noPath.Source }
    throw 'adb nao encontrado. Instale o Android SDK Platform-Tools pelo Android Studio.'
}

# Obter-IpsLocais
#   Lista os IPv4 da rede local (Wi-Fi/Ethernet) deste PC, sem loopback nem
#   enderecos automaticos (169.254.x.x). Biblioteca: NetTCPIP (Get-NetIPAddress).
function Obter-IpsLocais {
    Get-NetIPAddress -AddressFamily IPv4 |
        Where-Object { $_.IPAddress -notmatch '^(127\.|169\.254\.)' } |
        Select-Object -ExpandProperty IPAddress
}

# Carregar-Env
#   Le o .env da raiz (CHAVE=valor, # comenta) e devolve um hashtable. Falha citando so
#   os NOMES que faltam. Sem bibliotecas externas (Get-Content / -split).
function Carregar-Env {
    $arquivo = Join-Path (Obter-RaizProjeto) '.env'
    if (-not (Test-Path $arquivo)) { throw '.env nao encontrado (copie de .env.example).' }
    $cfg = @{}
    foreach ($linha in Get-Content $arquivo) {
        if ($linha -match '^\s*#' -or $linha -notmatch '=') { continue }
        $k, $v = $linha -split '=', 2
        $cfg[$k.Trim()] = $v.Trim()
    }
    $faltando = 'SIGWS_URL', 'SIGWS_APPNAME', 'SIGWS_APPTOKEN' | Where-Object { -not $cfg[$_] }
    if ($faltando) { throw "Falta no .env: $($faltando -join ', ')" }
    return $cfg
}

# Ler-Segredo
#   Pergunta um valor no terminal; com $oculto nao mostra o que e digitado
#   (Read-Host -AsSecureString) e limpa a memoria temporaria (Marshal).
function Ler-Segredo([string]$rotulo, [bool]$oculto) {
    if (-not $oculto) { return Read-Host $rotulo }
    $s = Read-Host $rotulo -AsSecureString
    $b = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)
    try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($b) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b) }
}

# Mostrar-Estrutura
#   Imprime so NOMES e TIPOS de um JSON ja convertido. Nunca valores, exceto o
#   texto de campos de mensagem de erro (message, mensagem, erro, error, msg, detail),
#   que ajudam a entender a falha e nao carregam dado pessoal.
function Mostrar-Estrutura($no, [string]$caminho) {
    $chavesDeMensagem = 'message', 'mensagem', 'erro', 'error', 'msg', 'detail'
    if ($null -eq $no) { "{0}: null" -f $caminho; return }
    if ($no -is [System.Management.Automation.PSCustomObject]) {
        "{0}: objeto" -f $caminho
        foreach ($p in $no.PSObject.Properties) { Mostrar-Estrutura $p.Value "$caminho.$($p.Name)" }
    }
    elseif ($no -is [System.Collections.IEnumerable] -and $no -isnot [string]) {
        $itens = @($no)
        "{0}: lista ({1} itens)" -f $caminho, $itens.Count
        if ($itens.Count -gt 0) { Mostrar-Estrutura $itens[0] "$caminho[0]" }
    }
    elseif ($no -is [string]) {
        $dica = if ($no -match '^[\w-]+\.[\w-]+\.[\w-]+$') { ' (parece JWT)' } else { '' }
        $nomeCampo = ($caminho -split '\.')[-1]
        if ($chavesDeMensagem -contains $nomeCampo -and $no.Length -le 120) {
            "{0}: texto -> {1}" -f $caminho, $no
        }
        else { "{0}: texto ({1} caracteres){2}" -f $caminho, $no.Length, $dica }
    }
    else { "{0}: {1}" -f $caminho, $no.GetType().Name }
}

# Invocar-Sigws
#   Faz UMA chamada HTTP e devolve um objeto {Status, Cabecalhos (so nomes), Corpo, Erro}.
#   Erros HTTP (400, 401...) NAO lancam: viram Status + Corpo. Sem resposta -> Erro.
#   Biblioteca: Invoke-WebRequest (PowerShell 5.1) e System.Net.WebException.
function Invocar-Sigws([string]$url, [string]$metodo, [hashtable]$cabecalhos, [string]$corpoJson) {
    $saida = [pscustomobject]@{ Status = 0; Cabecalhos = @(); Corpo = ''; Erro = $null }
    try {
        $args2 = @{ Uri = $url; Method = $metodo; Headers = $cabecalhos; UseBasicParsing = $true; TimeoutSec = 20 }
        if ($corpoJson) { $args2.ContentType = 'application/json'; $args2.Body = $corpoJson }
        $r = Invoke-WebRequest @args2
        $saida.Status = [int]$r.StatusCode
        $saida.Cabecalhos = @($r.Headers.Keys)
        $saida.Corpo = $r.Content
    }
    catch [System.Net.WebException] {
        $resp = $_.Exception.Response
        if ($null -eq $resp) { $saida.Erro = "Sem resposta do servidor: $($_.Exception.Status). Voce esta na rede da UEMA?"; return $saida }
        $saida.Status = [int]$resp.StatusCode
        $saida.Cabecalhos = @($resp.Headers.AllKeys)
        $saida.Corpo = (New-Object IO.StreamReader($resp.GetResponseStream())).ReadToEnd()
    }
    return $saida
}

# Mostrar-Resposta
#   Imprime status, NOMES dos cabecalhos e a estrutura do corpo. Com $completo mostra o
#   JSON inteiro (dado real: so no terminal de quem rodou).
function Mostrar-Resposta($resp, [bool]$completo) {
    if ($resp.Erro) { $resp.Erro; return }
    "HTTP $($resp.Status)"
    "Cabecalhos recebidos (so nomes): " + (($resp.Cabecalhos | Sort-Object) -join ', ')
    if ($resp.Cabecalhos -contains 'Set-Cookie') { 'ATENCAO: a resposta define cookie (nome/valor omitidos).' }
    ''
    if ([string]::IsNullOrWhiteSpace($resp.Corpo)) { 'Corpo vazio.'; return }
    if ($completo) {
        Write-Host 'MODO COMPLETO: dados reais abaixo. Nao copie para lugar nenhum.' -ForegroundColor Yellow
        try { $resp.Corpo | ConvertFrom-Json | ConvertTo-Json -Depth 10 } catch { $resp.Corpo }
        return
    }
    try { Mostrar-Estrutura ($resp.Corpo | ConvertFrom-Json) '$' }
    catch { "Corpo nao e JSON ({0} caracteres)." -f $resp.Corpo.Length }
}
