param(
    [Parameter(Mandatory)]
    [ValidateSet('Enable', 'Disable')]
    [string]$Action,
    [string]$InterfaceAlias = 'Wi-Fi'
)
$ErrorActionPreference = 'Stop'
$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Bu ağ kuralı işlemi yönetici PowerShell gerektirir.'
}
$group = 'SwanSport iOS QA'
$existing = Get-NetFirewallRule -Group $group -ErrorAction SilentlyContinue
if ($Action -eq 'Disable') {
    if ($existing) { $existing | Remove-NetFirewallRule }
    return
}
$profile = Get-NetConnectionProfile -InterfaceAlias $InterfaceAlias
if ($profile.NetworkCategory -ne 'Private') {
    throw 'Wi-Fi profili Private olmalı. Güvendiğiniz ağı Windows ayarlarından özel olarak işaretleyin.'
}
$address = Get-NetIPAddress -InterfaceAlias $InterfaceAlias -AddressFamily IPv4 |
    Where-Object { $_.AddressState -eq 'Preferred' -and $_.IPAddress -notlike '169.254.*' } |
    Select-Object -First 1
if (-not $address) { throw 'Aktif Wi-Fi IPv4 bulunamadı.' }
if ($existing) { $existing | Remove-NetFirewallRule }
New-NetFirewallRule -DisplayName 'SwanSport QA API' -Group $group -Direction Inbound `
    -Action Allow -Protocol TCP -LocalPort 59421 -LocalAddress $address.IPAddress `
    -RemoteAddress LocalSubnet -InterfaceAlias $InterfaceAlias -Profile Private | Out-Null
New-NetFirewallRule -DisplayName 'SwanSport QA block admin ports on Wi-Fi' -Group $group `
    -Direction Inbound -Action Block -Protocol TCP -LocalPort 59422,59423,59424 `
    -InterfaceAlias $InterfaceAlias -Profile Any | Out-Null
