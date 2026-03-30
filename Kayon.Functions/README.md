# Kayon.Functions

Azure Functions pour la maintenance automatique de la base MongoDB Kayon.

## Fonctionnalité principale
- Purge automatique des inscriptions en attente (PendingUsers) expirées dans MongoDB.

## Déploiement Azure
- Déploiement via Bicep fourni (voir infra/main.bicep ou infra/modules).
- La chaîne de connexion MongoDB doit être renseignée dans les Application Settings Azure (`MongoDb__ConnectionString`, `MongoDb__DatabaseName`).

## Configuration locale
- Utiliser le fichier `local.settings.json` pour les secrets de dev.
- Lancer en local avec `func start` (nécessite Azure Functions Core Tools).

## Timer
- La fonction purge s'exécute automatiquement (par défaut chaque nuit, modifiable via CRON Azure).

## Prérequis
- .NET 8 ou supérieur
- Azure Functions Core Tools
- Accès à la base MongoDB Kayon

## Structure
- `PurgePendingUsersFunction.cs` : fonction principale
- `Startup.cs` : injection de la config MongoDB
- `Models/` : modèle PendingUser minimal

---
Pour toute question, voir le README du backend ou demander à l'équipe technique Kayon.