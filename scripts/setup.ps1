# =====================================================================
# setup.ps1 - one-time setup. Run it by double-clicking setup.cmd.
#
# Downloads PORTABLE copies of Java 21, Maven, Node.js and MySQL 8.4 into
# the ".tools" folder inside this project, creates the database and installs
# the frontend packages.
#
# Nothing is installed on Windows and PATH is not changed.
# To remove everything: delete the ".tools" folder (or the whole project).
#
#   setup.cmd                    first-time setup (safe to run again)
#   setup.cmd -ResetDatabase     wipe the database and reload the SQL scripts
#                                (e.g. after editing the emails in insert_academic_erp.sql)
# =====================================================================
param([switch]$ResetDatabase)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # makes downloads much faster in Windows PowerShell
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

. "$PSScriptRoot\common.ps1"

function Step($text) { Write-Host "`n==> $text" -ForegroundColor Cyan }

# Downloads a zip and unpacks it into .tools\<name>
function Install-Tool($name, $url) {
    $target = Join-Path $Tools $name
    if (Test-Path $target) { Write-Host "    $name already downloaded"; return }
    $zip = Join-Path $Tools "$name.zip"
    $tmp = Join-Path $Tools "$name-tmp"
    Write-Host "    downloading $url"
    Invoke-WebRequest $url -OutFile $zip -UseBasicParsing
    Write-Host "    unpacking..."
    New-Item -ItemType Directory -Force $tmp | Out-Null
    tar -xf $zip -C $tmp                     # tar ships with Windows 10/11 and is much faster than Expand-Archive
    if ($LASTEXITCODE -ne 0) { throw "Could not unpack $zip" }
    $inner = Get-ChildItem $tmp -Directory | Select-Object -First 1   # every zip has one top folder
    Move-Item $inner.FullName $target
    Remove-Item $zip, $tmp -Recurse -Force
}

New-Item -ItemType Directory -Force $Tools | Out-Null

# ---------------------------------------------------------------- tools
Step 'Java 21 (portable)'
Install-Tool 'jdk' 'https://api.adoptium.net/v3/binary/latest/21/ga/windows/x64/jdk/hotspot/normal/eclipse'

Step 'Maven 3.9 (portable)'
Install-Tool 'maven' 'https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/3.9.16/apache-maven-3.9.16-bin.zip'

Step 'Node.js LTS (portable)'
if (-not (Test-Path (Join-Path $Tools 'node'))) {
    $lts = (Invoke-RestMethod 'https://nodejs.org/dist/index.json') |
        Where-Object { $_.lts -and $_.files -contains 'win-x64-zip' } | Select-Object -First 1
    Install-Tool 'node' "https://nodejs.org/dist/$($lts.version)/node-$($lts.version)-win-x64.zip"
} else { Write-Host '    node already downloaded' }

Step 'MySQL 8.4 (portable)'
if (-not (Test-Path (Join-Path $Tools 'mysql'))) {
    # MySQL only keeps the newest 8.4.x on its main download server, so look for it
    $mysqlUrl = $null
    foreach ($patch in 30..11) {
        $url = "https://cdn.mysql.com/Downloads/MySQL-8.4/mysql-8.4.$patch-winx64.zip"
        try { Invoke-WebRequest $url -Method Head -UseBasicParsing | Out-Null; $mysqlUrl = $url; break } catch { }
    }
    if (-not $mysqlUrl) { $mysqlUrl = 'https://downloads.mysql.com/archives/get/p/23/file/mysql-8.4.11-winx64.zip' }
    Install-Tool 'mysql' $mysqlUrl
    # Debug symbols and developer libraries are ~770 MB and never used - delete them
    Get-ChildItem (Join-Path $Tools 'mysql') -Recurse -Include *.pdb, *.lib -File | Remove-Item -Force
} else { Write-Host '    mysql already downloaded' }

Use-Tools   # puts .tools on PATH for this window only

# ---------------------------------------------------------------- database
Step 'Database'
if ($ResetDatabase) {
    Stop-MySql
    if (Test-Path $MySqlData) { Remove-Item $MySqlData -Recurse -Force; Write-Host '    old database deleted' }
}

if (-not (Test-Path $MySqlData)) {
    Write-Host '    creating an empty MySQL data folder...'
    Initialize-MySql
    Start-MySql
    Write-Host '    setting the root password and running the SQL scripts...'
    Invoke-MySql "ALTER USER 'root'@'localhost' IDENTIFIED BY '$DbPassword';" -NoPassword
    foreach ($file in 'create', 'alter', 'insert') {
        $path = (Join-Path $ProjectRoot "database\${file}_academic_erp.sql") -replace '\\', '/'
        Invoke-MySql "source $path"
        Write-Host "    ran ${file}_academic_erp.sql"
    }
    Stop-MySql
} else {
    Write-Host '    database already exists (use "setup.cmd -ResetDatabase" to reload it)'
}

# ---------------------------------------------------------------- backend
Step 'Backend: downloading Java libraries and compiling (first time takes a few minutes)'
Push-Location (Join-Path $ProjectRoot 'backend')
mvn -q -B compile
$ok = $LASTEXITCODE -eq 0
Pop-Location
if (-not $ok) { throw 'Backend compile failed (see messages above)' }

# ---------------------------------------------------------------- frontend
Step 'Frontend: installing npm packages'
Push-Location (Join-Path $ProjectRoot 'frontend')
npm install --no-fund --no-audit
$ok = $LASTEXITCODE -eq 0
Pop-Location
if (-not $ok) { throw 'npm install failed (see messages above)' }

# ---------------------------------------------------------------- secrets
$secrets = Join-Path $ProjectRoot 'backend\src\main\resources\secrets.properties'
if (-not (Test-Path $secrets)) {
    Copy-Item "$secrets.example" $secrets
}

Write-Host ''
Write-Host 'Setup finished.' -ForegroundColor Green
if (-not (Test-GoogleConfigured)) {
    Write-Host 'Before you start: put the Google Client ID and Client secret in' -ForegroundColor Yellow
    Write-Host "  $secrets" -ForegroundColor Yellow
}
Write-Host 'Then double-click start.cmd'
