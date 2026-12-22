# Étape 1 — Vérifier Oracle existant

Réutiliser en priorité l’installation Oracle déjà présente sur le PC. Aucun téléchargement n’est nécessaire si une base adaptée est accessible.

## Depuis PowerShell

À la racine du projet, lancer

```powershell
./setup/diagnostic.ps1
Get-Command sqlplus, rman, lsnrctl -ErrorAction SilentlyContinue
Get-Service -Name '*Oracle*' -ErrorAction SilentlyContinue
```

L’absence de SQL*Plus dans le PATH ne prouve pas que le serveur est absent. SQL Developer peut aussi être installé seul et se connecter à un serveur distant.

## Depuis SQL Developer

Ouvrir la connexion existante et tester la connexion. Relever l’hôte, le port, le nom du service et le type de connexion. Ne pas partager le mot de passe. Vérifier que la base est réservée au laboratoire avant toute modification.

Pour vérifier la version avec une connexion autorisée, exécuter

```sql
SELECT banner_full FROM v$version;
SHOW CON_NAME
```

Pour le diagnostic complet, utiliser une connexion administrateur autorisée au laboratoire et exécuter le fichier `setup/diagnostic.sql` dans SQL*Plus. Dans SQL Developer, utiliser Exécuter le script (F5) pour les commandes SQL*Plus prises en charge. Si des vues sont inaccessibles, conserver le message d’erreur sans divulguer de secrets.

## Depuis SQL*Plus

Si l’authentification Windows administrateur Oracle est configurée pour cette installation locale et que vous êtes autorisé à l’utiliser

```powershell
sqlplus / as sysdba
```

Puis dans SQL*Plus, depuis la racine du projet

```sql
@setup/diagnostic.sql
```

Sinon, utiliser la connexion administrateur fournie pour le laboratoire. Ne pas écrire les mots de passe dans les scripts ou les captures.

## Résultats à relever

- Version et édition de la base.
- Nom du conteneur et PDB de test, avec son état.
- Mode ARCHIVELOG ou NOARCHIVELOG.
- État Flashback et zone de récupération.
- Disponibilité de RMAN.

Noter les résultats réels dans `rapport/journal.md` et conserver une capture SQL*Plus dans `evidence/` après vérification des informations visibles.

Si aucun serveur adapté n’est disponible, [la procédure Docker](option-docker.md) reste une option pour un laboratoire isolé. La création du schéma et la récupération seront préparées après le diagnostic.
