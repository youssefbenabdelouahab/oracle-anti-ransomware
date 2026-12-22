# Inventaire local en lecture seule. Aucun logiciel ni conteneur n’est modifié.
$ErrorActionPreference = 'Continue'
Write-Output '=== Outils disponibles ==='
foreach ($tool in @('sqlplus', 'rman', 'lsnrctl')) {
    $command = Get-Command $tool -ErrorAction SilentlyContinue
    if ($command) {
        Write-Output ("{0} : {1}" -f $tool, $command.Source)
    } else {
        Write-Output ("{0} : absent du PATH" -f $tool)
    }
}
