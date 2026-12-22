# Option facultative — Laboratoire Docker

Utiliser uniquement si aucune installation Oracle serveur adaptée n’est disponible. Vérifier d’abord l’installation existante.

## Prérequis

Windows avec Docker Desktop et son moteur Linux actif. Cette procédure utilise l’image complète Oracle Database Free. L’image Lite ne fournit pas RMAN. Prévoir de l’espace disque pour l’image, les données et les futures sauvegardes.

Sources officielles

- [Oracle Database Free — démarrage](https://www.oracle.com/database/free/get-started/)
- [Oracle Container Registry — image complète](https://container-registry.oracle.com/ords/ocr/ba/database/free)
- [Oracle — sauvegarde et récupération 26ai](https://docs.oracle.com/en/database/oracle/oracle-database/26/rcmrf/)

## Vérifier le poste

Depuis PowerShell, à la racine du dépôt, lancer

```powershell
./setup/diagnostic.ps1
```

Si Docker est installé mais que le serveur ne répond pas, ouvrir Docker Desktop et attendre que le moteur soit prêt. SQL*Plus et RMAN peuvent être utilisés dans le conteneur sans installation Windows.

## Créer le laboratoire

Vérifier d’abord les conteneurs existants et les ports

```powershell
docker ps -a
```

Consulter et accepter les conditions Oracle sur le registre si nécessaire. En cas de demande d’authentification, utiliser `docker login container-registry.oracle.com` avec les identifiants du registre.

```powershell
docker pull container-registry.oracle.com/database/free:latest
```

Choisir un mot de passe fort dédié au laboratoire. La saisie ci-dessous évite de l’inscrire dans l’historique PowerShell. La variable d’environnement est transmise à Docker et reste visible dans les métadonnées du conteneur aux administrateurs Docker.

```powershell
$secret = Read-Host 'Mot de passe Oracle du laboratoire' -AsSecureString
$env:ORACLE_PWD = [System.Net.NetworkCredential]::new('', $secret).Password
try {
    docker run -d --name oracle-lab -p 127.0.0.1:1521:1521 -e ORACLE_PWD -v oracle-lab-data:/opt/oracle/oradata container-registry.oracle.com/database/free:latest
} finally {
    Remove-Item Env:ORACLE_PWD -ErrorAction SilentlyContinue
    $secret.Dispose()
}
```

Le port est limité à la boucle locale. Si le nom ou le port est déjà utilisé, choisir un autre nom ou port et adapter les commandes. Le volume nommé conserve les données lorsque le conteneur est arrêté. Ne pas supprimer le volume pour résoudre une erreur.

```powershell
docker logs -f oracle-lab
```

Attendre le message indiquant que la base est prête. Ctrl+C quitte le suivi des logs sans arrêter le conteneur. Ne pas partager les logs bruts, qui peuvent contenir des secrets.

## Vérifier Oracle

```powershell
docker exec -it oracle-lab sqlplus / as sysdba
```

Dans SQL*Plus, depuis la racine du conteneur, exécuter les requêtes de diagnostic en les copiant depuis `setup/diagnostic.sql`. Le dépôt Windows n’est pas monté dans le conteneur. Pour exécuter directement le fichier, utiliser dans une autre fenêtre PowerShell

```powershell
docker cp setup/diagnostic.sql oracle-lab:/tmp/diagnostic.sql
docker exec -it oracle-lab sqlplus / as sysdba
```

Puis dans SQL*Plus

```sql
@/tmp/diagnostic.sql
```

Relever la version, le mode ARCHIVELOG ou NOARCHIVELOG, l’état Flashback et le nom du PDB. Le service habituel du conteneur Free est FREEPDB1. Confirmer sa présence et son état OPEN avant la suite. Faire une capture SQL*Plus après vérification des informations affichées.

## Suite

Créer un compte applicatif et les tables dans le PDB de test après validation du diagnostic. Préparer les sauvegardes et choisir une méthode de récupération adaptée aux capacités constatées. Aucun retour arrière de la base n’est exécuté pendant cette étape.
