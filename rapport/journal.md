# Projet Oracle — Détection et réaction à une activité massive

> Les notes ci-dessous retracent les premiers diagnostics Windows. Pour l’état final du laboratoire Docker et les résultats de la partie A, consulter [la validation de restauration](validation-restauration.md).

## 1. Objectif

Détecter des modifications massives de données sur une base Oracle de laboratoire, alerter, confiner le compte de test et vérifier la récupération. La simulation utilise uniquement des données fictives.

Le sujet demande Oracle 19c. Oracle 26ai est retenu pour le laboratoire sous réserve de l’accord de l’enseignant. Le membre A prépare la base et la récupération. Le membre B prépare la détection et le confinement.

## 2. Installation et état initial

Oracle AI Database 26ai Free a été installé ou relancé après un nettoyage. Au dernier contrôle Windows, les services `OracleServiceFREE` et `OracleOraDB23Home1TNSListener` étaient en cours d’exécution. La connexion SQL*Plus reste à vérifier. L’installateur a signalé un échec de l’outil VC Redistributable dans son journal, malgré un code de sortie OUI égal à 0.

## 3. Vérification dans SQL*Plus

Après la fin de l’installation, ouvrir PowerShell et lancer

```powershell
$env:ORACLE_SID = "FREE"
sqlplus / as sysdba
```

Cette connexion utilise l’authentification Windows locale si elle est configurée. Si la commande est introuvable, vérifier la fin de l’installation avant de poursuivre.

Dans SQL*Plus, exécuter les commandes commentées

```sql
-- Identifier la version du serveur.
SELECT banner_full FROM v$version;

-- Identifier le conteneur courant et les PDB.
SHOW CON_NAME;
SHOW PDBS;

-- Vérifier le mode de journalisation et Flashback.
SELECT name, open_mode, log_mode, flashback_on
FROM v$database;
```

Résultats à compléter après exécution. Ajouter une capture SQL*Plus sans mot de passe.

## 4. Étapes du laboratoire

| Étape | Travail | État |
| --- | --- | --- |
| Schéma | Créer un compte applicatif et les tables DOCUMENTS et FACTURES, avec des BLOB fictifs. | À faire |
| Référence | Relever les clés, le nombre de lignes et les valeurs de contrôle. | À faire |
| Récupération | Vérifier les prérequis, préparer une sauvegarde et tester une restauration isolée. | À faire |
| Détection | Observer les sessions et mesurer les modifications sur une fenêtre de temps. | Membre B |
| Réaction | Journaliser l’alerte, arrêter la session de test et verrouiller son compte. | Membre B |
| Validation | Comparer les données avant et après récupération et mesurer les délais. | En commun |

## 5. Résultats et limites

À compléter avec les résultats réels des essais. Conserver les scripts commentés et les captures SQL*Plus. Expliquer personnellement les seuils retenus, les délais mesurés et les données éventuellement perdues.

### Dernier diagnostic Windows

La recherche de sqlplus.exe dans le répertoire 26ai est vide. Les événements Windows Installer pour Oracle 26ai Free indiquent deux échecs avec le code 1602, correspondant à une annulation de l’installation. La cause de l’annulation reste à déterminer. La présence du service ne confirme pas une installation utilisable.

### Services résiduels

Les services OracleServiceFREE et OracleOraDB23Home1TNSListener étaient arrêtés et pointaient vers des exécutables absents. Leurs seules inscriptions Windows ont été supprimées avec succès. Aucun fichier de données n’a été supprimé à cette étape. Fermer l’installateur déjà ouvert et relancer une seule fois pour actualiser les prérequis.
