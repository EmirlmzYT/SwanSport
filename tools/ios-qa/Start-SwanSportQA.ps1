param([switch]$EnableLan, [string]$InterfaceAlias = 'Wi-Fi')
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Common-SwanSportQA.ps1')
$items = @(Get-SwanQAContainers)
$stopped = @($items | Where-Object { $_.State.Status -ne 'running' } | ForEach-Object { $_.Name.TrimStart('/') })
if ($stopped.Count) {
    & docker start @stopped | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Mevcut QA servisleri başlatılamadı.' }
}
$ready = $false
for ($attempt = 0; $attempt -lt 30; $attempt++) {
    try {
        $null = Invoke-WebRequest 'http://127.0.0.1:59421/auth/v1/health' -UseBasicParsing -TimeoutSec 3
        $ready = $true
        break
    } catch { Start-Sleep -Seconds 2 }
}
if (-not $ready) { throw 'Yerel Auth gateway hazır değil.' }
$null = Get-SwanQABaseline
$profile = Get-NetConnectionProfile -InterfaceAlias $InterfaceAlias
$ip = Get-NetIPAddress -InterfaceAlias $InterfaceAlias -AddressFamily IPv4 |
    Where-Object { $_.AddressState -eq 'Preferred' -and $_.IPAddress -notlike '169.254.*' } |
    Select-Object -First 1
if (-not $ip) { throw 'Aktif Wi-Fi IPv4 bulunamadı.' }
if ($EnableLan) {
    $helper = Join-Path $PSScriptRoot 'Set-SwanSportQAFirewall.ps1'
    $arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$helper`" -Action Enable -InterfaceAlias `"$InterfaceAlias`""
    $process = Start-Process powershell.exe -Verb RunAs -ArgumentList $arguments -Wait -PassThru
    if ($process.ExitCode -ne 0) { throw 'LAN firewall kuralı uygulanamadı.' }
}
$key = Get-SwanQAPublicKey
$dir = Join-Path $SwanRoot 'build/ios-qa'
New-Item -ItemType Directory -Force $dir | Out-Null
$file = Join-Path $dir 'connection.json'
@{ url = "http://$($ip.IPAddress):59421"; key = $key } |
    ConvertTo-Json | Set-Content -LiteralPath $file -Encoding utf8
& icacls $file /inheritance:r /grant:r "$($env:USERNAME):(R,W)" | Out-Null
Write-Host "QA adresi ve public anahtar yalnız yerel dosyada bulunuyor: $file"
if ($profile.NetworkCategory -ne 'Private') {
    Write-Warning 'Wi-Fi Public. Güvenilir ağ için Windows profilini Private yapıp -EnableLan ile çalıştırın.'
}
