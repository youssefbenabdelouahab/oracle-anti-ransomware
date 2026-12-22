# Run once on a fresh oracle-lab container. Existing LAB_APP is never dropped.
$ErrorActionPreference = 'Stop'
$seed = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'seed-lab.sql') -Raw
$running = docker inspect --format '{{.State.Running}}' oracle-lab
if ($LASTEXITCODE -ne 0 -or $running -ne 'true') { throw 'Start the oracle-lab container first.' }
$secret = Read-Host 'Choose a LAB_APP password (12-30 letters, digits or underscore, starting with a letter)' -AsSecureString
try {
    $password = [System.Net.NetworkCredential]::new('', $secret).Password
    if ($password -notmatch '^[A-Za-z][A-Za-z0-9_]{11,29}$') { throw 'Password format is invalid.' }
    $header = @'
WHENEVER OSERROR EXIT FAILURE
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET DEFINE OFF
SET ECHO OFF
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER SESSION SET NLS_CALENDAR = 'GREGORIAN';
CREATE USER LAB_APP IDENTIFIED BY "{0}" DEFAULT TABLESPACE USERS QUOTA 50M ON USERS;
GRANT CREATE SESSION, CREATE TABLE TO LAB_APP;
'@ -f $password
    ($header + "`n" + $seed + "`nEXIT`n") | docker exec -i -e ORACLE_SID=FREE oracle-lab sqlplus -s -L / as sysdba
    if ($LASTEXITCODE -ne 0) { throw 'Initialization failed. Inspect the error before retrying; some DDL may have committed.' }
} finally {
    $password = $null
    $header = $null
    $secret.Dispose()
}
