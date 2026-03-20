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

## Flux complet

```mermaid
flowchart TB
    subgraph Clients
        Mobile[📱 Flutter App]
        BackOffice[🖥️ Back-office Blazor]
    end

    subgraph Backend
        API[kayon-api\n:8080]
        Billing[kayon-billing\n:8081]
        Documents[kayon-documents\n:8083]
        Social[kayon-social\n:8084]
    end

    subgraph Data
        MongoDB[(MongoDB)]
        KayonDB[(kayon_db)]
        BillingDB[(kayon_billing_db)]
        DocsDB[(kayon_documents_db)]
        SocialDB[(kayon_social_db)]
        MongoDB --> KayonDB
        MongoDB --> BillingDB
        MongoDB --> DocsDB
        MongoDB --> SocialDB
    end

    subgraph Messaging
        RabbitMQ[[RabbitMQ\nexchange: billing]]
    end

    subgraph External
        Stripe[💳 Stripe]
        FCM[🔔 Firebase FCM]
        Facebook[📘 Facebook OAuth]
    end

    Mobile -->|JWT| API
    Mobile -->|JWT| Billing
    Mobile -->|JWT| Documents
    Mobile -->|JWT| Social
    BackOffice -->|JWT + X-BackOffice-Key| API

    API --> KayonDB
    Billing --> BillingDB
    Documents --> DocsDB
    Social --> SocialDB

    Billing -->|PaymentIntent / Checkout| Stripe
    Stripe -->|Webhook billing.donation.*| Billing
    Billing -->|Publish event| RabbitMQ
    RabbitMQ -->|Consume event| API

    API -->|Push notification| FCM
    FCM -->|Push| Mobile
    API -->|SignalR temps réel| Mobile

    Social -->|OAuth redirect| Facebook
    Facebook -->|Access token| Social
```

```mermaid
sequenceDiagram
    participant App as 📱 Flutter App
    participant API as kayon-api
    participant Billing as kayon-billing
    participant Stripe as 💳 Stripe
    participant MQ as RabbitMQ
    participant FCM as 🔔 Firebase FCM

    Note over App,FCM: Flux Donation
    App->>Billing: POST /donations/checkout
    Billing->>Stripe: Create Checkout Session
    Stripe-->>App: Redirect vers page paiement
    App->>Stripe: Paiement confirmé
    Stripe-->>Billing: Webhook billing.donation.succeeded
    Billing->>MQ: Publish billing.donation.succeeded
    MQ->>API: Consume event
    API->>API: Créer notification MongoDB
    API->>FCM: Send push notification
    FCM-->>App: Push notification
    API-->>App: SignalR temps réel

    Note over App,API: Flux Authentification
    App->>API: POST /auth/login
    API-->>App: JWT + Refresh Token
    App->>API: GET /properties (Bearer JWT)
    API-->>App: Liste propriétés

    Note over App,API: Flux Document
    App->>API: GET /documents/templates
    API-->>App: Liste templates
    App->>API: POST /documents/generate
    API->>API: Remplacement variables HTML
    API->>API: Conversion PDF
    API-->>App: URL du document généré
```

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
