& {
    $ErrorActionPreference = 'Stop'
    $desktop = [Environment]::GetFolderPath('DesktopDirectory')
    $dest = Join-Path $desktop 'SUPORTE TEKSOFTWARE.exe'
    $url = 'https://github.com/Nata-Felix/tek-toolkit/releases/download/v1.0/TekSuporte-Cliente-x64.exe'
    $hash = '559979520DC3CBB46C2C6E4E96008D065A222EBE0B58406DB18CF758F83D6091'
    $tmp = Join-Path $desktop ([IO.Path]::GetRandomFileName())
    $ProgressPreference = 'SilentlyContinue'
    try {
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $tmp
        if ((Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash -ne $hash) {
            throw 'Falha na verificacao do instalador.'
        }
        Move-Item -LiteralPath $tmp -Destination $dest -Force
        Write-Host "Instalador salvo em $dest"
    } finally {
        Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
    }
}
