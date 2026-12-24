$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$container = 'oracle-restore-lab'
$info = docker inspect $container | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or -not $info) { throw 'Cannot inspect restore container.' }
$mounts = @($info[0].Mounts)
$data = @($mounts | Where-Object { $_.Destination -eq '/opt/oracle/oradata' })
$backup = @($mounts | Where-Object { $_.Destination -eq '/restore' })
if ($data.Count -ne 1 -or $data[0].Type -ne 'volume' -or $data[0].Name -ne 'oracle-restore-data-1518998245-v2' -or -not $data[0].RW) { throw 'Unexpected data volume. Stop and inspect the container.' }
if ($backup.Count -ne 1 -or $backup[0].RW) { throw 'Expected a read-only backup mount.' }

$check = @'
WHENEVER SQLERROR EXIT SQL.SQLCODE
SET HEADING OFF
SET FEEDBACK OFF
SET PAGESIZE 0
SET LINESIZE 32767
SET TRIMOUT ON
SET VERIFY OFF
SELECT 'STATE|' || name || '|' || open_mode || '|' || TO_CHAR(dbid) FROM v$database;
SELECT 'D|' || name FROM v$datafile;
SELECT 'R|' || member FROM v$logfile;
SELECT 'T|' || name FROM v$tempfile;
EXIT
'@
$lines = @($check | docker exec -i -e ORACLE_SID=FREE $container sqlplus -s -L / as sysdba)
if ($LASTEXITCODE -ne 0) { throw 'Preflight SQL failed. Review the output.' }
$lines = @($lines | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($lines -notcontains 'STATE|FREE|MOUNTED|1518998245') { throw "Expected mounted restore database. Output: $($lines -join ' ')" }
foreach ($tag in @('D|', 'R|', 'T|')) {
    if (-not @($lines | Where-Object { $_.StartsWith($tag) }).Count) { throw "Missing file list for $tag" }
}
foreach ($line in @($lines | Where-Object { $_ -match '^[DRT]\|' })) {
    $path = $line.Substring(2)
    if (-not $path.StartsWith('/opt/oracle/oradata/') -or $path -match '(^|/)\.\.(/|$)') { throw "Unexpected file path: $path" }
    if ($line.StartsWith('R|') -or $line.StartsWith('T|')) {
        $parent = $path.Substring(0, $path.LastIndexOf('/'))
        docker exec $container mkdir -p $parent
        if ($LASTEXITCODE -ne 0) { throw "Cannot create directory $parent" }
    }
}
$open = @'
WHENEVER SQLERROR EXIT SQL.SQLCODE
ALTER DATABASE OPEN RESETLOGS;
ALTER PLUGGABLE DATABASE ALL OPEN;
SELECT name, open_mode FROM v$database;
SHOW PDBS
EXIT
'@
$open | docker exec -i -e ORACLE_SID=FREE $container sqlplus -s -L / as sysdba | Tee-Object -FilePath (Join-Path $root 'evidence/integration-restore-open.log')
if ($LASTEXITCODE -ne 0) { throw 'Opening failed. Stop and review evidence/integration-restore-open.log.' }

