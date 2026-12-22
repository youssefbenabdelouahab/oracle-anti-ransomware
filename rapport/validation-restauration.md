# Part A — Test de restauration isolée

## Résultats obtenus

- Oracle 26ai Free fonctionne dans Docker. Le sujet indique 19c, le choix de 26ai reste à faire valider par l’enseignant.
- Le schéma LAB_APP contient DOCUMENTS et FACTURES, avec 100 lignes de référence par table.
- La sauvegarde RMAN et le fichier de contrôle ont été copiés sur Windows. Les empreintes SHA-256 des copies initiales correspondent aux originaux.
- Dans le volume isolé, le fichier de contrôle a été restauré, la base montée et les sauvegardes cataloguées. Les fichiers de données ont été restaurés et leurs nouveaux chemins enregistrés.
- La récupération a d’abord demandé le journal de séquence 3. Ce journal a été archivé sur la base de laboratoire, sauvegardé et catalogué dans l’environnement de restauration. RMAN a confirmé « media recovery complete » avec une limite avant la séquence 4.

## Environnement et méthode

La source `oracle-lab` héberge la base FREE et le PDB FREEPDB1. Le compte LAB_APP possède les tables DOCUMENTS et FACTURES. DOCUMENTS contient le nom, la date et un BLOB fictif. FACTURES référence les documents et contient le montant et le statut.

Les CSV de référence sont `evidence/documents_clean.csv` et `evidence/factures_clean.csv`. La sauvegarde RMAN a été copiée dans le dossier Windows `Documents/oracle-lab-backups-1518998245`. Le conteneur `oracle-restore-lab` utilise le volume séparé `oracle-restore-data-1518998245` et monte les copies en lecture seule sous `/restore`.

Après restauration du fichier de contrôle, les sauvegardes ont été cataloguées. RMAN a restauré les fichiers avec `SET NEWNAME FOR DATABASE TO NEW`, puis `SWITCH DATAFILE ALL`. Après ajout du journal 3, la récupération a utilisé `SET UNTIL SEQUENCE 4 THREAD 1`. La base restaurée a été ouverte avec `RESETLOGS`, puis le PDB a été ouvert.

## Validation finale réussie

- La base restaurée FREE est ouverte en READ WRITE. FREEPDB1 est également en READ WRITE et PDB$SEED en READ ONLY.
- DOCUMENTS contient 100 lignes restaurées pour 100 lignes de référence. Les noms, dates, tailles et empreintes SHA-256 correspondent.
- FACTURES contient 100 lignes restaurées pour 100 lignes de référence. Les identifiants, montants et statuts correspondent.
- Résultat de la comparaison « MATCH », avec zéro différence pour chaque table.

## Reproduire la comparaison

Depuis la racine du projet, exécuter `setup/compare-restored.ps1`. Le script compare les données restaurées aux CSV de référence. Le script `setup/open-restored.ps1` est réservé à une base restaurée encore montée. L’ouverture a déjà été effectuée lors de cet essai.

Le script d’ouverture vérifie les montages et les chemins avant d’ouvrir la base restaurée avec RESETLOGS. Les résultats de l’essai sont enregistrés dans `evidence/restore-open.log` et `evidence/restore-comparison.txt`. Les valeurs comparées sont dans `evidence/restored-rows.txt`. En cas d’écart, consulter `evidence/restore-differences.txt`.

## Conclusion

La partie A a été validée sur ce laboratoire pour les deux tables et la limite de récupération choisie. La comparaison couvre les champs de référence et les empreintes du contenu des BLOB. Les délais de reprise n’ont pas été mesurés de bout en bout.

La restauration de test conserve le DBID de la source. Les deux bases restent dans des conteneurs et volumes distincts. Ne pas les enregistrer ensemble dans un même catalogue RMAN.
