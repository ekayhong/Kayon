# Kayon

Kayon is a full-stack real estate management platform with a Flutter mobile app and a .NET + MongoDB backend. It supports agency and property management, user and contact workflows, notifications, and billing integrations.

## Key Features
- Authentication with JWT and refresh tokens
- Agency management (multi-step creation, edit, list, detail)
- Property management (list, filters, detail, media, full forms)
- User management with roles (admin, agent, assistant)
- Contact management (backend complete, frontend in progress)
- Notifications
  - Real-time via SignalR
  - Push via Firebase (FCM v1)
  - In-app list + Android system banner
- Billing and donations
  - Stripe plans and subscriptions (donations)
  - PaymentSheet (mobile) + Checkout (web)
  - Webhook-driven payment status updates
  - Notifications on payment events via RabbitMQ

## Architecture Overview
- Mobile app: Flutter using clean architecture + feature-first structure
- Backend APIs:
  - Kayon.Api: core domain (users, agencies, properties, notifications)
  - Kayon.Billing.Api: donations, plans, subscriptions, webhooks
  - Kayon.Documents.Api: document templates and generation
- Database: MongoDB (shared data model)
- Realtime: SignalR hub for notifications
- Push notifications: Firebase Cloud Messaging
- Event bus: RabbitMQ (billing events)

## Diagrams
```mermaid
flowchart LR
  subgraph Mobile
    App[Flutter App]
  end
  subgraph Backend
    Api[Kayon.Api]
    Billing[Kayon.Billing.Api]
    Documents[Kayon.Documents.Api]
  end
  subgraph Data
    Mongo[MongoDB]
    KayonDb[(kayon_db)]
    BillingDb[(kayon_billing_db)]
    DocumentsDb[(kayon_documents_db)]
    Mongo --> KayonDb
    Mongo --> BillingDb
    Mongo --> DocumentsDb
  end
  subgraph Messaging
    Rabbit[RabbitMQ]
  end
  subgraph External
    Stripe[Stripe]
    FCM[Firebase Cloud Messaging]
  end

  App --> Api
  App --> Billing
  App --> Documents
  Api --> KayonDb
  Billing --> BillingDb
  Documents --> DocumentsDb
  Billing --> Stripe
  Billing --> Rabbit
  Rabbit --> Api
  Api --> FCM
  Api --> App
```

```mermaid
sequenceDiagram
  participant App as Flutter App
  participant Billing as Kayon.Billing.Api
  participant Stripe as Stripe
  participant Rabbit as RabbitMQ
  participant Api as Kayon.Api
  participant FCM as FCM

  App->>Billing: Create payment/plan
  Billing->>Stripe: Create session/payment intent
  Stripe-->>Billing: Webhook event
  Billing->>Rabbit: Publish billing.donation.*
  Rabbit->>Api: Consume billing events
  Api->>FCM: Send push notification
  Api-->>App: SignalR real-time notification
  FCM-->>App: Push notification
```

## Tech Stack
**Frontend**
- Flutter / Dart
- Riverpod (state management)
- go_router (navigation)
- Dio (HTTP)
- Firebase Messaging + flutter_local_notifications
- flutter_stripe

**Backend**
- .NET (target net9.0)
- MongoDB
- JWT Bearer authentication
- AutoMapper
- FluentValidation
- BCrypt
- SignalR

**Infrastructure**
- Docker + docker-compose
- RabbitMQ (events) + Management UI
- Stripe webhooks

## Repository Structure
```
Kayon/
  Kayon.Backend/          # .NET APIs + Docker
  kayon_mobile/           # Flutter app
  k8s/                    # Kubernetes manifests
  PROJECT_ANALYSIS.md     # Full analysis and architecture notes
  FRONTEND_ARCHITECTURE.md
  BILLING_INTEGRATION.md
```

## Mobile App Structure (kayon_mobile)
```
lib/
  core/                   # Shared services, DI, navigation, theme
  features/               # Domain features (agency, auth, property, ...)
  shared/                 # Reusable UI components
  main.dart
```

## Backend Structure (Kayon.Backend/Kayon.Api)
```
Kayon.Api/
  Controllers/            # REST endpoints
  Services/               # Business logic
  Models/                 # MongoDB models
  DTOs/                   # API contracts
  Configurations/         # App configuration
  Validators/             # FluentValidation rules
```

## Core Flows
**Notifications**
1. Backend emits notification on event
2. Notification saved in MongoDB
3. Real-time push via SignalR
4. Push notification sent via FCM v1
5. App renders banner + in-app list

**Billing / Donations**
1. App calls Billing API to create a donation intent or plan
2. Stripe processes payment and triggers webhook
3. Billing API updates donation/subscription status
4. Billing API publishes `billing.*` event to RabbitMQ
5. Kayon.Api consumes event and publishes notification

## Events (RabbitMQ)
- Exchange: `billing` (topic)
- Routing keys:
  - `billing.donation.succeeded`
  - `billing.donation.failed`
- Consumer queue: `billing.notifications`
- Example payload:
```json
{
  "donationId": "65f2c5a9d2b1f03a9b8f1d21",
  "userId": "65f2c59fd2b1f03a9b8f1d20",
  "customerEmail": "user@example.com",
  "amountMinor": 2500,
  "currency": "eur",
  "status": "succeeded",
  "occurredAtUtc": "2026-02-11T12:34:56Z"
}
```

## Documentation Pointers
- Frontend architecture: FRONTEND_ARCHITECTURE.md
- Billing integration: BILLING_INTEGRATION.md
- Full project analysis: PROJECT_ANALYSIS.md
- Backend setup: Kayon.Backend/README.md
- Mobile setup: kayon_mobile/README.md

## Quick Start
**Backend (Docker)**
```
cd Kayon.Backend
# Windows
.\start.ps1
# Linux/macOS
./start.sh
```

**Mobile**
```
cd kayon_mobile
flutter pub get
flutter run
```

## Notes
- Firebase configuration is required for push notifications.
- Stripe keys and webhook secrets are required for billing flows.

## Deployment
**Local Docker (recommended for dev)**
```
cd Kayon.Backend
docker-compose up -d --build
```

**Local UIs**
- RabbitMQ UI: http://localhost:15672 (admin: kayon / kayon)
- Mongo Express: http://localhost:8082 (kayon / kayon)

**Mobile app**
```
cd kayon_mobile
flutter pub get
flutter run
```

**Kubernetes (optional)**
```
cd k8s
# Use the provided manifests and README
```

## Deployment Checklist
**Backend configuration**
- MongoDB connection string and database name in [Kayon.Backend/Kayon.Api/appsettings.json](Kayon.Backend/Kayon.Api/appsettings.json)
- JWT settings in [Kayon.Backend/Kayon.Api/appsettings.json](Kayon.Backend/Kayon.Api/appsettings.json)
- Stripe keys and webhook secret in Billing API config (see [BILLING_INTEGRATION.md](BILLING_INTEGRATION.md))
- Internal API key shared between Billing and API in [Kayon.Backend/Kayon.Api/appsettings.json](Kayon.Backend/Kayon.Api/appsettings.json)
- Firebase FCM v1 service account JSON stored as a secret or environment variable

**Mobile configuration**
- Firebase files present (Android, iOS, Web) per [kayon_mobile/README.md](kayon_mobile/README.md)
- API base URLs set in [kayon_mobile/lib/core/constants/api_constants.dart](kayon_mobile/lib/core/constants/api_constants.dart)
- Stripe publishable key set in [kayon_mobile/lib/core/constants/api_constants.dart](kayon_mobile/lib/core/constants/api_constants.dart)

**Operational checks**
- Docker services healthy: API, Billing API, MongoDB
- Stripe webhook reachable by Billing API
- Push notifications verified on a real device

## Environment Variables (example)
Use environment variables to avoid committing secrets. The following names map to the settings files.

**Kayon.Api**
```
MongoDbSettings__ConnectionString=mongodb://localhost:27017
MongoDbSettings__DatabaseName=kayon_db
JwtSettings__SecretKey=replace_me
JwtSettings__Issuer=Kayon.Api
JwtSettings__Audience=Kayon.Mobile
InternalApiKey=replace_me
FirebaseSettings__ProjectId=kayon-536a2
FirebaseSettings__ServiceAccountJson={...service account json...}
StorageSettings__Provider=Local
StorageSettings__PublicBaseUrl=http://localhost:8080/uploads
```

**Kayon.Billing.Api**
```
MongoDbSettings__ConnectionString=mongodb://localhost:27017
MongoDbSettings__DatabaseName=kayon_billing_db
StripeSettings__ApiKey=sk_test_replace_me
StripeSettings__WebhookSecret=whsec_replace_me
StripeSettings__SuccessUrl=http://localhost:8081/stripe/success
StripeSettings__CancelUrl=http://localhost:8081/stripe/cancel
NotificationSettings__ApiBaseUrl=http://localhost:8080
NotificationSettings__ApiKey=replace_me
NotificationSettings__EndpointPath=/api/notifications/internal/by-email
NotificationSettings__EndpointPathByUserId=/api/notifications/internal/by-user-id
```

## Loading Env Vars
**Windows PowerShell (current session)**
```powershell
$env:JwtSettings__SecretKey = "replace_me"
$env:StripeSettings__ApiKey = "sk_test_replace_me"
```

**Windows PowerShell (persist user)**
```powershell
[Environment]::SetEnvironmentVariable("JwtSettings__SecretKey", "replace_me", "User")
[Environment]::SetEnvironmentVariable("StripeSettings__ApiKey", "sk_test_replace_me", "User")
```

**macOS/Linux (current session)**
```bash
export JwtSettings__SecretKey="replace_me"
export StripeSettings__ApiKey="sk_test_replace_me"
```
