# Kayon

Plateforme de gestion immobilière full-stack avec une app mobile Flutter, un back-office Blazor et des APIs .NET + MongoDB.

## Architecture

```
Kayon/
  Kayon.Backend/          # APIs .NET + Docker
  Kayon.FrontEnds/
    kayon_mobile/         # App Flutter (iOS, Android, Web)
    Kayon.BackOffice/     # Back-office Blazor Server
    kayon_website/        # Site vitrine statique
  k8s/                    # Manifests Kubernetes
```

## Services

| Service | Port | Description |
|---|---|---|
| kayon-api | 8080 | API principale (users, agencies, properties, notifications) |
| kayon-billing | 8081 | Billing (donations, plans, Stripe, webhooks) |
| mongo-express | 8082 | Interface MongoDB |
| kayon-documents | 8083 | Templates et génération PDF |
| kayon-social | 8084 | Réseaux sociaux (Facebook OAuth) |
| kayon-backoffice | 8086 | Back-office SuperAdmin (Blazor) |
| rabbitmq | 15672 | RabbitMQ Management UI |

## Stack Technique

**Mobile / Frontend**
- Flutter / Dart — Riverpod, go_router, Dio
- Firebase Messaging (FCM v1)
- Blazor Server (.NET 9) pour le back-office

**Backend**
- .NET 9 — MongoDB, JWT, SignalR, RabbitMQ, Stripe
- Serilog + Application Insights
- FluentValidation, AutoMapper, BCrypt

**Infrastructure**
- Docker + docker-compose
- MongoDB 7.0 (4 bases séparées)
- RabbitMQ 3.13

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

### Lancer le back-office
```bash
cd Kayon.FrontEnds/Kayon.BackOffice
# Créer .env.local avec BackOfficeApiKey=VOTRE_CLE
docker compose --env-file .env.local up -d --build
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

- Swagger API : http://localhost:8080/swagger
- Swagger Billing : http://localhost:8081/swagger
- Swagger Documents : http://localhost:8083/swagger
- Mongo Express : http://localhost:8082
- RabbitMQ UI : http://localhost:15672 (kayon / voir .env.local)
- Back-office : http://localhost:8086

## Variables d'environnement

Toutes les valeurs sensibles passent par `docker-compose.override.yml` (non commité) ou `.env.local`.

Voir `Kayon.Backend/.env.example` pour la liste complète des variables.

## Flux principaux

**Notifications**
1. Événement métier → `NotificationService`
2. Sauvegarde MongoDB
3. SignalR → temps réel
4. FCM v1 → push mobile

**Billing**
1. App → Billing API → Stripe
2. Stripe webhook → `billing.donation.*`
3. RabbitMQ → Kayon.Api
4. Notification push + SignalR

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
