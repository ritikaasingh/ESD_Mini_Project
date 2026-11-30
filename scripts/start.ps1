# =====================================================================
# start.ps1 - starts MySQL, the backend and the frontend, then opens the browser.
# Run it by double-clicking start.cmd.  Stop everything with stop.cmd.
#
# The backend and frontend each get their own window so you can see their logs.
# =====================================================================
param([ValidateSet('backend', 'frontend')] [string]$Run)

$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\common.ps1"
Use-Tools

# ---- Called by the two windows opened below ----
if ($Run -eq 'backend') {
    $Host.UI.RawUI.WindowTitle = 'Academic ERP - BACKEND (port 8080)'
    # Point Spring Boot at the portable MySQL (overrides application.properties / secrets.properties)
    $env:SPRING_DATASOURCE_URL      = "jdbc:mysql://localhost:$DbPort/academic_erp"
    $env:SPRING_DATASOURCE_USERNAME = 'root'
    $env:SPRING_DATASOURCE_PASSWORD = $DbPassword
    Set-Location (Join-Path $ProjectRoot 'backend')
    mvn -B spring-boot:run
    return
}
if ($Run -eq 'frontend') {
    $Host.UI.RawUI.WindowTitle = 'Academic ERP - FRONTEND (port 5173)'
    Set-Location (Join-Path $ProjectRoot 'frontend')
    npm run dev
    return
}

# ---- Normal start ----
if (-not (Test-Path (Join-Path $Tools 'mysql'))) {
    Write-Host 'Run setup.cmd first.' -ForegroundColor Red
    exit 1
}
if (-not (Test-GoogleConfigured)) {
    Write-Host 'Warning: the Google Client ID / secret are not filled in yet, so "Sign in with Google" will fail.' -ForegroundColor Yellow
    Write-Host '         Edit backend\src\main\resources\secrets.properties' -ForegroundColor Yellow
}
foreach ($port in 8080, 5173) {
    if (Test-Port $port) {
        Write-Host "Port $port is already in use. Is the app already running? Run stop.cmd first." -ForegroundColor Red
        exit 1
    }
}

Write-Host 'Starting MySQL...'
Start-MySql

Write-Host 'Starting backend and frontend (two new windows)...'
$self = $MyInvocation.MyCommand.Path
$pids = foreach ($part in 'backend', 'frontend') {
    (Start-Process powershell -PassThru -ArgumentList "-NoProfile -NoExit -ExecutionPolicy Bypass -File `"$self`" -Run $part").Id
}
Set-Content $PidFile $pids

Write-Host 'Waiting for the backend to be ready (the first start can take a minute)...'
foreach ($i in 1..180) {
    if (Test-Port 8080) { break }
    Start-Sleep -Seconds 1
}
if (Test-Port 8080) {
    Start-Process 'http://localhost:5173'
    Write-Host ''
    Write-Host 'Running at http://localhost:5173' -ForegroundColor Green
    Write-Host 'To stop everything: double-click stop.cmd'
} else {
    Write-Host 'The backend did not start. Look at the BACKEND window for the error.' -ForegroundColor Red
}
