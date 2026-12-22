$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$evidence = Join-Path $root 'evidence'
$culture = [Globalization.CultureInfo]::InvariantCulture
$docs = @(Import-Csv -LiteralPath (Join-Path $evidence 'documents_clean.csv'))
$invoices = @(Import-Csv -LiteralPath (Join-Path $evidence 'factures_clean.csv'))
if ($docs.Count -ne 100 -or $invoices.Count -ne 100) { throw 'Expected 100 rows in each reference file.' }

$expectedDocs = @($docs | ForEach-Object {
    'D|{0}|{1}|{2}|{3}|{4}' -f $_.ID_DOCUMENT, $_.NOM_FICHIER, $_.TAILLE, $_.HASH_CONTENU, $_.DATE_CREATION
})
$expectedInvoices = @($invoices | ForEach-Object {
    $amount = [decimal]::Parse($_.MONTANT, $culture).ToString('0.00', $culture)
    'F|{0}|{1}|{2}|{3}' -f $_.ID_FACTURE, $_.ID_DOCUMENT, $amount, $_.STATUT
})
$query = @'
WHENEVER SQLERROR EXIT SQL.SQLCODE
SET HEADING OFF
SET FEEDBACK OFF
SET PAGESIZE 0
SET LINESIZE 32767
SET TRIMOUT ON
SET VERIFY OFF
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER SESSION SET NLS_CALENDAR = 'GREGORIAN';
SELECT 'D|' || TO_CHAR(id_document,'TM9') || '|' || nom_fichier || '|' ||
       TO_CHAR(DBMS_LOB.GETLENGTH(contenu),'TM9') || '|' ||
       RAWTOHEX(DBMS_CRYPTO.HASH(contenu, 4)) || '|' ||
       TO_CHAR(date_creation,'YYYY-MM-DD HH24:MI:SS')
FROM lab_app.documents ORDER BY id_document;
SELECT 'F|' || TO_CHAR(id_facture,'TM9') || '|' || TO_CHAR(id_document,'TM9') || '|' ||
       TO_CHAR(montant,'FM999999990D00','NLS_NUMERIC_CHARACTERS=''.,''') || '|' || statut
FROM lab_app.factures ORDER BY id_facture;
EXIT
'@
$output = @($query | docker exec -i -e ORACLE_SID=FREE oracle-restore-lab sqlplus -s -L / as sysdba)
if ($LASTEXITCODE -ne 0) { throw "Comparison SQL failed: $($output -join ' ')" }
$rows = @($output | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^[DF]\|' })
$rows | Set-Content -LiteralPath (Join-Path $evidence 'restored-rows.txt') -Encoding UTF8
$actualDocs = @($rows | Where-Object { $_.StartsWith('D|') })
$actualInvoices = @($rows | Where-Object { $_.StartsWith('F|') })
$docDiff = @(Compare-Object -ReferenceObject (@('sentinel') + $expectedDocs) -DifferenceObject (@('sentinel') + $actualDocs) -CaseSensitive)
$invoiceDiff = @(Compare-Object -ReferenceObject (@('sentinel') + $expectedInvoices) -DifferenceObject (@('sentinel') + $actualInvoices) -CaseSensitive)
$summary = @(
    "DOCUMENTS: reference=$($docs.Count), restored=$($actualDocs.Count), differences=$($docDiff.Count)"
    "FACTURES: reference=$($invoices.Count), restored=$($actualInvoices.Count), differences=$($invoiceDiff.Count)"
)
if ($docDiff.Count -eq 0 -and $invoiceDiff.Count -eq 0) { $summary += 'RESULT: MATCH' } else { $summary += 'RESULT: DIFFERENCES FOUND' }
$summary | Set-Content -LiteralPath (Join-Path $evidence 'restore-comparison.txt') -Encoding UTF8
if ($docDiff.Count -or $invoiceDiff.Count) {
    @('DOCUMENTS', ($docDiff | Out-String), 'FACTURES', ($invoiceDiff | Out-String)) | Set-Content -LiteralPath (Join-Path $evidence 'restore-differences.txt') -Encoding UTF8
    $summary | Write-Output
    throw 'Review evidence/restore-differences.txt.'
}
$summary | Write-Output
