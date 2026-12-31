param([string]$InterfaceAlias = 'Wi-Fi')
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Common-SwanSportQA.ps1')
Get-SwanQABaseline | ConvertTo-Json -Depth 4
$ip = Get-NetIPAddress -InterfaceAlias $InterfaceAlias -AddressFamily IPv4 |
    Where-Object { $_.AddressState -eq 'Preferred' -and $_.IPAddress -notlike '169.254.*' } |
    Select-Object -First 1
if (-not $ip) { throw 'Aktif Wi-Fi IPv4 bulunamadı.' }
$response = Invoke-WebRequest -Uri "http://$($ip.IPAddress):59421/auth/v1/health" -TimeoutSec 8 -UseBasicParsing
Write-Host "Yerel gateway HTTP $($response.StatusCode). Telefon erişimi cihazdan doğrulanmalı."
Get-NetConnectionProfile -InterfaceAlias $InterfaceAlias | Select-Object InterfaceAlias,NetworkCategory
Get-NetFirewallRule -Group 'SwanSport iOS QA' -ErrorAction SilentlyContinue |
    Select-Object DisplayName,Enabled,Profile
