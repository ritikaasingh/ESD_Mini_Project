# Shared settings and helpers for setup.ps1 / start.ps1 / stop.ps1.
# Everything lives in <project>\.tools - nothing is installed on Windows.

$ProjectRoot   = Split-Path $PSScriptRoot -Parent
$Tools         = Join-Path $ProjectRoot '.tools'
$MySqlData     = Join-Path $Tools 'mysql-data'
$MySqlIni      = Join-Path $Tools 'my.ini'
$MavenSettings = Join-Path $Tools 'maven-settings.xml'
$PidFile       = Join-Path $Tools 'running-pids.txt'

# MySQL runs on 3307 (not the usual 3306) so it never clashes with a MySQL already on the computer
$DbPort     = 3307
$DbPassword = 'root'

# Puts the portable tools first on PATH - for this window only.
function Use-Tools {
    $env:JAVA_HOME = Join-Path $Tools 'jdk'
    $env:PATH = "$Tools\jdk\bin;$Tools\maven\bin;$Tools\node;$Tools\mysql\bin;$env:PATH"
    $env:npm_config_cache = Join-Path $Tools 'npm-cache'      # keep npm's cache inside .tools too

    # Keep Maven's downloaded libraries inside .tools instead of %USERPROFILE%\.m2
    if (-not (Test-Path $MavenSettings)) {
        $repo = Join-Path $Tools 'm2'
        Set-Content $MavenSettings -Encoding ascii -Value @"
<settings><localRepository>$repo</localRepository></settings>
"@
    }
}

# mvn, always with our settings file
function mvn { & "$Tools\maven\bin\mvn.cmd" -s $MavenSettings @args }

function Write-MySqlConfig {
    $base = (Join-Path $Tools 'mysql') -replace '\\', '/'
    $data = $MySqlData -replace '\\', '/'
    Set-Content $MySqlIni -Encoding ascii -Value @"
[mysqld]
basedir="$base"
datadir="$data"
port=$DbPort
bind-address=127.0.0.1
mysqlx=OFF

[client]
host=127.0.0.1
port=$DbPort
user=root
password=$DbPassword
"@
}

function Test-Port($port) {
    [bool](Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue)
}

function Test-MySqlRunning {
    $ErrorActionPreference = 'Continue'
    & "$Tools\mysql\bin\mysqladmin.exe" --no-defaults -h 127.0.0.1 -P $DbPort ping *> $null
    return $LASTEXITCODE -eq 0
}

function Initialize-MySql {
    $ErrorActionPreference = 'Continue'
    Write-MySqlConfig
    & "$Tools\mysql\bin\mysqld.exe" "--defaults-file=$MySqlIni" --initialize-insecure --console *> $null
    if ($LASTEXITCODE -ne 0) {
        throw 'MySQL could not initialise. Install the Microsoft Visual C++ Redistributable (x64) and run setup again.'
    }
}

function Start-MySql {
    if (Test-MySqlRunning) { return }
    if (Test-Port $DbPort) { throw "Port $DbPort is used by another program, so MySQL cannot start." }
    Write-MySqlConfig
    Start-Process "$Tools\mysql\bin\mysqld.exe" -ArgumentList "--defaults-file=`"$MySqlIni`"" -WindowStyle Hidden
    foreach ($i in 1..60) {
        if (Test-MySqlRunning) { return }
        Start-Sleep -Seconds 1
    }
    throw "MySQL did not start. Check the log files in $MySqlData"
}

function Stop-MySql {
    if (-not (Test-MySqlRunning)) { return }
    $ErrorActionPreference = 'Continue'
    & "$Tools\mysql\bin\mysqladmin.exe" "--defaults-file=$MySqlIni" shutdown *> $null
    if ($LASTEXITCODE -ne 0) {
        # right after initialisation root has no password yet
        & "$Tools\mysql\bin\mysqladmin.exe" --no-defaults -h 127.0.0.1 -P $DbPort -u root shutdown *> $null
    }
    foreach ($i in 1..30) { if (-not (Test-MySqlRunning)) { return }; Start-Sleep -Seconds 1 }
}

# Runs SQL against the portable MySQL. -NoPassword is only for the very first call after initialisation.
function Invoke-MySql([string]$sql, [switch]$NoPassword) {
    $ErrorActionPreference = 'Continue'
    if ($NoPassword) {
        & "$Tools\mysql\bin\mysql.exe" --no-defaults -h 127.0.0.1 -P $DbPort -u root -e $sql
    } else {
        & "$Tools\mysql\bin\mysql.exe" "--defaults-file=$MySqlIni" -e $sql
    }
    if ($LASTEXITCODE -ne 0) { throw "MySQL command failed: $sql" }
}

function Test-GoogleConfigured {
    $secrets = Join-Path $ProjectRoot 'backend\src\main\resources\secrets.properties'
    (Test-Path $secrets) -and -not (Select-String -Path $secrets -Pattern 'your-client-id|your-client-secret' -Quiet)
}
