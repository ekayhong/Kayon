# Kayon Backend

APIs .NET 9 en architecture microservices pour la plateforme immobilière Kayon.

## Services

| Service | Port | Base MongoDB |
|---|---|---|
| kayon-api | 8080 | kayon_db |
| kayon-billing | 8081 | kayon_billing_db |
| kayon-documents | 8083 | kayon_documents_db |
| kayon-social | 8084 | kayon_social_db |
| mongo-express | 8082 | — |
| rabbitmq | 5672 / 15672 | — |

## Structure

```
Kayon.Backend/
├── Kayon.Api/                  # API principale
├── Kayon.Billing.Api/          # Billing + Stripe
├── Kayon.Documents.Api/        # Templates + génération PDF
├── Kayon.SocialService.Api/    # Réseaux sociaux
├── Kayon.Api.Tests/            # Tests
├── docker-compose.yml          # Orchestration
└── Dockerfile                  # Image de base
```

## Démarrage

### 1. Créer docker-compose.override.yml

Ce fichier n'est pas commité. Il surcharge les variables sensibles :

```yaml
services:
  kayon-api:
    environment:
      - JwtSettings__SecretKey=VOTRE_CLE_JWT_BASE64
      - BackOfficeApiKey=VOTRE_CLE_BACKOFFICE
      - MongoDbSettings__ConnectionString=mongodb://admin:VOTRE_MDP@mongo:27017/?authSource=admin
      - Altcha__HmacKey=VOTRE_CLE_ALTCHA_MIN_32_CHARS
      - FirebaseSettings__ServiceAccountPath=/app/secrets/firebase-service-account.json
    volumes:
      - ./firebase-service-account.json:/app/secrets/firebase-service-account.json:ro

  kayon-billing:
    environment:
      - JwtSettings__SecretKey=VOTRE_CLE_JWT_BASE64
      - StripeSettings__ApiKey=sk_test_...
      - StripeSettings__WebhookSecret=whsec_...
      - StripeSettings__SuccessUrl=http://localhost:8081/stripe/success
      - StripeSettings__CancelUrl=http://localhost:8081/stripe/cancel
      - NotificationSettings__ApiKey=VOTRE_CLE_BACKOFFICE
      - MongoDbSettings__ConnectionString=mongodb://admin:VOTRE_MDP@mongo:27017/?authSource=admin

  kayon-documents:
    environment:
      - JwtSettings__SecretKey=VOTRE_CLE_JWT_BASE64
      - MongoDbSettings__ConnectionString=mongodb://admin:VOTRE_MDP@mongo:27017/?authSource=admin

  kayon-social:
    environment:
      - JwtSettings__SecretKey=VOTRE_CLE_JWT_BASE64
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

### 2. Lancer

```bash
docker compose up -d --build
```

### 3. Créer le SuperAdmin

```powershell
# Éditer create-superadmin.js avec vos credentials puis :
Get-Content create-superadmin.js | docker exec -i kayonbackend-mongo-1 mongosh "mongodb://admin:VOTRE_MDP@localhost:27017/?authSource=admin"
```

## Authentification

JWT partagé entre toutes les APIs. La même `JwtSettings__SecretKey` doit être configurée dans chaque service.

```
POST /api/auth/login             → JWT + Refresh Token
POST /api/auth/refresh           → Renouveler le JWT
POST /api/auth/backoffice-login  → Login SuperAdmin (nécessite X-BackOffice-Key header)
```

## Endpoints principaux

### Kayon.Api (8080)
```
POST   /api/auth/login
GET    /api/users
GET    /api/agencies
GET    /api/properties
GET    /api/contacts
GET    /api/notifications
POST   /api/media
GET    /health
```

### Kayon.Billing.Api (8081)
```
GET    /api/donation/plans
POST   /api/donation/donations/intent
POST   /api/donation/donations/checkout
POST   /api/donation/webhooks/stripe
GET    /health
```

### Kayon.Documents.Api (8083)
```
GET    /api/documents/templates
POST   /api/documents/templates
POST   /api/documents/generate
GET    /health
```

### Kayon.SocialService.Api (8084)
```
GET    /api/social
GET    /oauth/facebook/callback
GET    /health
```

## Variables d'environnement

### Communes à toutes les APIs
| Variable | Description |
|---|---|
| `JwtSettings__SecretKey` | Clé JWT partagée (base64, min 64 chars) |
| `JwtSettings__Issuer` | `Kayon.Api` |
| `JwtSettings__Audience` | `Kayon.Mobile` |
| `MongoDbSettings__ConnectionString` | URI MongoDB |
| `MongoDbSettings__DatabaseName` | Nom de la base |
| `ApplicationInsights__ConnectionString` | Optionnel, laisser vide en dev |

### Kayon.Api spécifiques
| Variable | Description |
|---|---|
| `BackOfficeApiKey` | Clé pour le back-office et les appels internes |
| `FirebaseSettings__ServiceAccountJson` | JSON du compte de service Firebase |
| `RabbitMqSettings__HostName` | Hôte RabbitMQ |
| `RabbitMqSettings__Password` | Mot de passe RabbitMQ |
| `Altcha__HmacKey` | Clé HMAC pour les challenges ALTCHA (min 32 chars) |
| `StorageSettings__Provider` | `Local` ou `AzureBlob` |

### Kayon.Billing.Api spécifiques
| Variable | Description |
|---|---|
| `StripeSettings__ApiKey` | Clé API Stripe (`sk_test_...`) |
| `StripeSettings__WebhookSecret` | Secret webhook Stripe (`whsec_...`) |
| `NotificationSettings__ApiBaseUrl` | URL de kayon-api |
| `NotificationSettings__ApiKey` | Même valeur que `BackOfficeApiKey` |

### Kayon.SocialService.Api spécifiques
| Variable | Description |
|---|---|
| `FacebookApp__AppId` | App ID Facebook |
| `FacebookApp__AppSecret` | App Secret Facebook |
| `FacebookApp__RedirectUri` | URI de callback OAuth |

## Flux événements RabbitMQ

- Exchange : `billing` (topic)
- Routing keys : `billing.donation.succeeded`, `billing.donation.failed`
- Consumer : `kayon-api` → queue `billing.notifications`

## Notification ActionUrl Contract

- Backend contract and examples: `Kayon.Api/NOTIFICATION_ACTION_URL_CONTRACT.md`
- Mobile contract and examples: `Kayon.FrontEnds/kayon_mobile/lib/features/notification/NOTIFICATION_ACTION_URL_CONTRACT.md`

## Déploiement Kubernetes

```bash
cd k8s
cp secrets.yaml.example secrets.yaml
# Remplir secrets.yaml avec les vraies valeurs encodées en base64
kubectl apply -f namespace.yaml
kubectl apply -f secrets.yaml
kubectl apply -f .
```
