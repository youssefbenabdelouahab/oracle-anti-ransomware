$ErrorActionPreference = 'Stop'
if ((docker ps -a --format '{{.Names}}') -contains 'oracle-lab') { throw 'Container oracle-lab already exists.' }
if ($LASTEXITCODE -ne 0) { throw 'Docker is unavailable.' }
if ((docker volume ls --format '{{.Name}}') -contains 'oracle-lab-data') { throw 'Volume oracle-lab-data already exists.' }
$passwordFile = Join-Path (Split-Path $PSScriptRoot -Parent) '.env.oracle-password'
if (Test-Path -LiteralPath $passwordFile) { throw 'A saved lab password already exists. Review it before starting.' }
$bytes = New-Object byte[] 16
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
$password = 'Lab' + ([BitConverter]::ToString($bytes).Replace('-',''))
$secure = ConvertTo-SecureString $password -AsPlainText -Force
ConvertFrom-SecureString $secure | Set-Content -LiteralPath $passwordFile -Encoding ASCII
$env:ORACLE_PWD = $password
try {
    docker run -d --name oracle-lab -p 127.0.0.1:1521:1521 -v oracle-lab-data:/opt/oracle/oradata -e ORACLE_PWD container-registry.oracle.com/database/free:latest
    if ($LASTEXITCODE -ne 0) { throw 'Docker could not start the lab.' }
} finally {
    Remove-Item Env:ORACLE_PWD -ErrorAction SilentlyContinue
    $password = $null
    $secure.Dispose()
}
