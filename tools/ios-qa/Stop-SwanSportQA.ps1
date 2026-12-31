param([switch]$RemoveLan)
$ErrorActionPreference = 'Stop'
if ($RemoveLan) {
    $helper = Join-Path $PSScriptRoot 'Set-SwanSportQAFirewall.ps1'
    $arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$helper`" -Action Disable"
    $process = Start-Process powershell.exe -Verb RunAs -ArgumentList $arguments -Wait -PassThru
    if ($process.ExitCode -ne 0) { throw 'LAN kuralları kaldırılamadı.' }
}
. (Join-Path $PSScriptRoot 'Common-SwanSportQA.ps1')
$running = @(Get-SwanQAContainers | Where-Object { $_.State.Status -eq 'running' } |
    ForEach-Object { $_.Name.TrimStart('/') })
if ($running.Count) {
    & docker stop @running | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'QA servisleri durdurulamadı.' }
}
