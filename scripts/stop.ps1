# stop.ps1 - closes the backend and frontend windows and shuts down MySQL.
$ErrorActionPreference = 'Continue'
. "$PSScriptRoot\common.ps1"

if (Test-Path $PidFile) {
    foreach ($id in Get-Content $PidFile) {
        # /T also stops the java / node process running inside that window
        taskkill /PID $id /T /F *> $null
    }
    Remove-Item $PidFile
}
Stop-MySql
Write-Host 'Stopped.' -ForegroundColor Green
