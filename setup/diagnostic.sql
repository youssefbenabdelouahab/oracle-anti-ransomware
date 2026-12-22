-- Exécuter dans SQL*Plus avec un compte administrateur du laboratoire.
-- Ces requêtes lisent la configuration sans la modifier.
SET LINESIZE 180
SET PAGESIZE 100
SET FEEDBACK ON
PROMPT === Version et instance ===
SELECT banner_full FROM v$version;
SELECT instance_name, status FROM v$instance;
PROMPT === Base et mode journalisation ===
SELECT name, open_mode, log_mode, flashback_on, cdb FROM v$database;
PROMPT === Conteneur courant ===
SHOW CON_NAME
PROMPT === PDB visibles ===
SELECT con_id, name, open_mode FROM v$pdbs ORDER BY con_id;
PROMPT === Zone de récupération ===
SELECT name, value FROM v$parameter
WHERE name IN ('db_recovery_file_dest', 'db_recovery_file_dest_size',
               'db_flashback_retention_target') ORDER BY name;
