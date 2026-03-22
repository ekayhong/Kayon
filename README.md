# Kayon

Plateforme de gestion immobilière full-stack avec une app mobile Flutter, un back-office Vue.js 3 et des APIs .NET + MongoDB.

## Architecture

```
Kayon/
  Kayon.Backend/          # APIs .NET + Docker
  Kayon.FrontEnds/
    kayon_mobile/         # App Flutter (iOS, Android, Web)
    kayon_backoffice/     # Back-office Vue.js 3 (SPA)
    kayon_website/        # Site vitrine statique
  infra/                  # Infrastructure Azure (Bicep)
  k8s/                    # Manifests Kubernetes (optionnel)
```

> **Note :** L'ancien back-office Blazor Server (`Kayon.FrontEnds/Kayon.BackOffice/`) a été remplacé par une SPA Vue.js 3.
> Voir [infra/INFRASTRUCTURE.md](infra/INFRASTRUCTURE.md#migration-backoffice--blazor-server--vuejs-3) pour les raisons de ce choix.

## Services

| Service | Port local | Description |
|---|---|---|
| kayon-api | 8080 | API principale (users, agencies, properties, notifications) |
| kayon-billing | 8081 | Billing (donations, plans, Stripe, webhooks) |
| mongo-express | 8082 | Interface MongoDB |
| kayon-documents | 8083 | Templates et génération PDF |
| kayon-social | 8084 | Réseaux sociaux (Facebook OAuth) |

## Stack Technique

**Frontend**
- Vue.js 3 + TypeScript + Vite — back-office admin (SPA)
- Flutter / Dart — app mobile (iOS, Android, Web)
- Riverpod, go_router, Dio

**Backend**
- .NET 9 — MongoDB, JWT, SignalR, Stripe
- Serilog + Application Insights
- FluentValidation, AutoMapper, BCrypt
- Firebase Messaging (FCM v1)

**Infrastructure**
- Azure Container Apps (4 services backend, scale-to-zero)
- Azure Static Web Apps Free (backoffice, website, mobile-web)
- Cosmos DB vCore M0 (MongoDB)
- Outbox Pattern sur MongoDB (remplace Service Bus — économie ~$10/mois)
- Docker + docker-compose (développement local)

## Démarrage rapide (Docker)

### Prérequis
- Docker Desktop
- Créer `Kayon.Backend/docker-compose.override.yml` à partir de l'exemple ci-dessous

### docker-compose.override.yml (local)
```yaml
services:
  kayon-api:
    environment:
      - JwtSettings__SecretKey=VOTRE_CLE_JWT
      - BackOfficeApiKey=VOTRE_CLE_BACKOFFICE
      - MongoDbSettings__ConnectionString=mongodb://admin:VOTRE_MDP@mongo:27017/?authSource=admin
      - Altcha__HmacKey=VOTRE_CLE_ALTCHA_MIN_32_CHARS

  kayon-billing:
    environment:
      - JwtSettings__SecretKey=VOTRE_CLE_JWT
      - StripeSettings__ApiKey=sk_test_...
      - StripeSettings__WebhookSecret=whsec_...
      - NotificationSettings__ApiKey=VOTRE_CLE_BACKOFFICE
      - MongoDbSettings__ConnectionString=mongodb://admin:VOTRE_MDP@mongo:27017/?authSource=admin

  kayon-documents:
    environment:
      - JwtSettings__SecretKey=VOTRE_CLE_JWT
      - MongoDbSettings__ConnectionString=mongodb://admin:VOTRE_MDP@mongo:27017/?authSource=admin

  kayon-social:
    environment:
      - JwtSettings__SecretKey=VOTRE_CLE_JWT
      - MongoDbSettings__ConnectionString=mongodb://admin:VOTRE_MDP@mongo:27017/?authSource=admin
      - FacebookApp__AppId=VOTRE_APP_ID
      - FacebookApp__AppSecret=VOTRE_APP_SECRET

  mongo:
    environment:
      - MONGO_INITDB_ROOT_PASSWORD=VOTRE_MDP

  mongo-express:
    environment:
      - ME_CONFIG_MONGODB_URL=mongodb://admin:VOTRE_MDP@mongo:27017/?authSource=admin
```

### Lancer les services backend
```bash
cd Kayon.Backend
docker compose up -d --build
```

### Lancer le back-office (développement)
```bash
cd Kayon.FrontEnds/kayon_backoffice
npm install
npm run dev
# Accessible sur http://localhost:5173
```

### Créer le compte SuperAdmin
```powershell
# Éditer Kayon.Backend/create-superadmin.js avec vos credentials
Get-Content create-superadmin.js | docker exec -i kayonbackend-mongo-1 mongosh "mongodb://admin:VOTRE_MDP@localhost:27017/?authSource=admin"
```

## Bases de données MongoDB

| Base | Service | Collections principales |
|---|---|---|
| kayon_db | kayon-api | users, agencies, properties, contacts, notifications |
| kayon_billing_db | kayon-billing | donations, plans, subscriptions, customers |
| kayon_documents_db | kayon-documents | document_templates, generated_documents |
| kayon_social_db | kayon-social | social_connections, social_campaigns |

## Interfaces locales

- Back-office : http://localhost:5173
- Swagger API : http://localhost:8080/swagger
- Swagger Billing : http://localhost:8081/swagger
- Swagger Documents : http://localhost:8083/swagger
- Mongo Express : http://localhost:8082

## Variables d'environnement

Toutes les valeurs sensibles passent par `docker-compose.override.yml` (non commité) ou `.env.local`.

Voir `Kayon.Backend/.env.example` pour la liste complète des variables.

## Déploiement Azure

L'infrastructure est entièrement décrite en Bicep dans `infra/`. Voir [infra/INFRASTRUCTURE.md](infra/INFRASTRUCTURE.md) pour le détail complet.

```powershell
# Copier et remplir les paramètres
Copy-Item infra/main.bicepparam.example infra/main.bicepparam

# Dry-run
.\infra\deploy.ps1 -WhatIf

# Déploiement
.\infra\deploy.ps1
```

Le CI/CD est géré par GitHub Actions (`.github/workflows/`) — chaque push sur `main` déclenche le déploiement du service concerné.

## Déploiement Kubernetes (optionnel)

```bash
cd k8s
kubectl apply -f namespace.yaml
kubectl apply -f secrets.yaml   # à créer depuis secrets.yaml.example
kubectl apply -f .
```

## Mobile

```bash
cd Kayon.FrontEnds/kayon_mobile
flutter pub get
flutter run
```

Configurer les URLs API dans `lib/core/constants/api_constants.dart`.
