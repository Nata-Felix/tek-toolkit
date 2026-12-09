& {
    $ErrorActionPreference = 'Stop'
    $desktop = [Environment]::GetFolderPath('DesktopDirectory')
    $dest = Join-Path $desktop 'SUPORTE TEKSOFTWARE.exe'
    $url = 'https://github.com/Nata-Felix/tek-toolkit/releases/download/v1.0/TekSuporte-Cliente-x64.exe'
    $hash = '559979520DC3CBB46C2C6E4E96008D065A222EBE0B58406DB18CF758F83D6091'
    $tmp = Join-Path $desktop ([IO.Path]::GetRandomFileName())
    $ProgressPreference = 'SilentlyContinue'
    if (-not [Environment]::Is64BitOperatingSystem) { throw 'O TekSuporte requer Windows de 64 bits.' }
    if (Test-Path -LiteralPath $dest -PathType Container) { throw "Existe uma pasta com o nome do instalador em $dest" }
    function Abrir-TekSuporte {
        $info = New-Object System.Diagnostics.ProcessStartInfo
        $info.FileName = $dest
        $info.WorkingDirectory = $desktop
        $info.UseShellExecute = $true
        [Diagnostics.Process]::Start($info)
    }
    $etapa = 'baixar'
    try {
        for ($i = 0; $i -lt 2; $i++) {
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $tmp
            if ((Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash -eq $hash) { break }
            if ($i) { throw 'SHA-256 incorreto nas duas tentativas. Abertura cancelada.' }
            Write-Warning 'Download invalido. Baixando novamente.'
        }
        $etapa = 'salvar'
        for ($i = 0; $i -lt 3; $i++) {
            try {
                Move-Item -LiteralPath $tmp -Destination $dest -Force
                break
            } catch {
                $codigo = $_.Exception.GetBaseException().HResult -band 65535
                if ($codigo -notin 32,33 -or $i -eq 2) { throw }
                Start-Sleep -Seconds 2
            }
        }
        Write-Host "Salvo em $dest"
        $etapa = 'abrir'
        for ($i = 0; $i -lt 3; $i++) {
            if ((Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash -ne $hash) {
                throw 'Arquivo final alterado. Abertura cancelada.'
            }
            try {
                Write-Host 'Abrindo SUPORTE TEKSOFTWARE...'
                $processo = Abrir-TekSuporte
                break
            } catch {
                $erro = $_.Exception.GetBaseException()
                if ($erro.NativeErrorCode -notin 32,33 -or $i -eq 2) { throw }
                Write-Warning 'Arquivo em uso. Tentando novamente em 2 segundos.'
                Start-Sleep -Seconds 2
            }
        }
        if ($processo -and $processo.WaitForExit(2500) -and $processo.ExitCode -ne 0) {
            Write-Warning "O programa iniciou e saiu com codigo $($processo.ExitCode)."
        }
    } catch {
        $erro = $_.Exception.GetBaseException()
        $codigo = $erro.HResult -band 65535
        if ($erro -is [ComponentModel.Win32Exception]) { $codigo = $erro.NativeErrorCode }
        $dica = switch ($codigo) {
            5 { 'Acesso negado. Consulte o historico de protecao e as permissoes com o administrador.' }
            1260 { 'Execucao bloqueada por politica. Consulte o administrador.' }
            225 { 'Deteccao de seguranca. Consulte o historico de protecao.' }
            226 { 'Arquivo removido pela protecao. Consulte o historico de protecao.' }
            1223 { 'Abertura cancelada pelo usuario.' }
            32 { 'Feche a versao anterior do suporte e tente novamente.' }
            33 { 'Arquivo em uso. Tente novamente quando estiver livre.' }
            2 { 'Arquivo ausente. Verifique o historico de protecao.' }
        }
        Write-Warning "Falha ao $etapa SUPORTE TEKSOFTWARE (codigo $codigo). $($erro.Message) $dica"
        throw
    } finally {
        Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
    }
}
