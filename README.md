# Détection et réaction à une activité massive sur Oracle

Projet de module M2I-MQL. Laboratoire isolé avec Oracle 26ai envisagé en remplacement de 19c. Vérifier l’édition et la version installées. Le sujet initial demande 19c. Conserver une trace de l’accord de l’enseignant si nécessaire.

## Objectif et répartition

La restauration isolée de la partie A a réussi. Les résultats et les limites figurent dans [la validation de restauration](rapport/validation-restauration.md). La comparaison des deux tables donne zéro différence.

Pour partager le projet et préparer le poste du membre B, suivre [le guide GitHub](docs/github-handoff.md).

Le membre A prépare la base, les données de référence et la récupération. Le membre B prépare les tests d’activité, la détection et le confinement. Ensemble, vous vérifiez le parcours complet et mesurez les résultats.

## Démarrage

1. Lire [la procédure du laboratoire](docs/01-environnement.md).
2. Exécuter `./setup/diagnostic.ps1` depuis la racine du projet.
3. Vérifier l’installation Oracle existante et la connexion au laboratoire.
4. Vérifier l’instance et le PDB avec `setup/diagnostic.sql` avant de créer les objets.
5. Préparer ensuite le schéma, les données et la référence. La récupération sera choisie après vérification de la configuration.

## Organisation

| Dossier | Contenu |
| --- | --- |
| setup | Préparation et diagnostic du laboratoire |
| monitoring | Collecte des indicateurs et alertes |
| response | Confinement du compte de test |
| recovery | Sauvegarde et récupération |
| tests | Scénarios et mesures |
| docs | Procédures et décisions |
| rapport | Notes de rédaction et résultats |
| evidence | Captures et résultats vérifiés |

Les scripts de détection, de confinement et de récupération seront ajoutés au fur et à mesure des essais. Ne jamais utiliser ce laboratoire sur une base de production. Ne pas publier de mots de passe ni de captures contenant des secrets.
