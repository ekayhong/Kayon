

## 💸 Coût des services Azure & perspectives d'amélioration

### Coût actuel (mars 2026)

| Service Azure                | Offre utilisée         | Coût mensuel | Détail |
|-----------------------------|-----------------------|--------------|--------|
| Container Apps (API, Billing, Documents, Social) | Free Tier (scale-to-zero) | 0 € | 180 000 vCPU-s/mois gratuits, cold start possible |
| Static Web Apps (Web, Backoffice, Mobile)         | Free Tier                | 0 € | Limité à 3 apps gratuites |
| Cosmos DB vCore (MongoDB)                        | M0 (Free)                | 0 € | 1 base gratuite, 1 vCore, 32 Go |
| Key Vault Standard                               | Payant                  | ~0,10 € | 10-20 secrets, <1000 lectures/mois |
| Blob Storage Standard_LRS                        | Free/Payant              | ~0,01 € | <1 Go/mois |
| Log Analytics + App Insights                     | Free Tier                | 0 € | 5 Go logs/mois gratuits |
| Azure Functions (Purge)                          | Free Tier                | 0 € | 1 million exécutions/mois |
| Budget Alert                                     | Gratuit                  | 0 € | Alertes coût |

**Total mensuel typique : ~0,10 à 0,20 €**

> **Remarque :** Le projet reste dans le free tier Azure pour 99% des usages. Seul Key Vault (sécurité) génère un coût symbolique.

### Avec vos dons, Kayon peut…

- **Améliorer la performance** :
  - Passer les Container Apps en S1 (scale-out, cold start quasi-nul) → +7 €/mois/service
  - Ajouter un CDN Azure Front Door pour accélérer le web → +35 €/mois
- **Sécurité avancée** :
  - Key Vault Premium (HSM, audit) → +0,30 €/mois
  - Sauvegardes automatiques Cosmos DB → +4 €/mois/base
- **Scalabilité & fiabilité** :
  - Cosmos DB S1 (production, 1000 RU/s) → +25 €/mois/base
  - Blob Storage Hot (10 Go) → +0,20 €/mois
- **Monitoring avancé** :
  - Application Insights Standard (30 Go logs) → +20 €/mois

**Exemple d’infra “pro” (~4 microservices, 4 bases, monitoring, CDN) : ~120 €/mois**

> **Chaque don permet d’améliorer la rapidité, la sécurité et la fiabilité de Kayon pour tous. Merci !**

---
# Kayon

Plateforme de gestion immobilière full-stack avec une app mobile Flutter, un back-office Vue.js 3 et des APIs .NET + MongoDB.


## Architecture globale (schéma)

```mermaid
flowchart TD
  subgraph FrontEnds
    FE1["kayon_mobile (Flutter)"]
    FE2["kayon_backoffice (Vue.js)"]
    FE3["kayon_website (Static Web)"]
  end

  subgraph Azure_Container_Apps
    API["kayon-api\n(.NET, REST)"]
    BILLING["kayon-billing\n(.NET, REST)"]
    DOCS["kayon-documents\n(.NET, PDF)"]
    SOCIAL["kayon-social\n(.NET, Facebook)"]
  end

  subgraph Azure_Functions
    PURGE["PurgePendingUsersFunction\n(.NET Azure Function)"]
  end

  subgraph Databases
    DB1["Cosmos DB vCore\nkayon_db (API)"]
    DB2["Cosmos DB vCore\nkayon_billing_db (Billing)"]
    DB3["Cosmos DB vCore\nkayon_documents_db (Documents)"]
    DB4["Cosmos DB vCore\nkayon_social_db (Social)"]
  end

  subgraph Azure_Infra
    KV["Key Vault"]
    MI["Managed Identities"]
    BLOB["Blob Storage"]
    LOGS["Log Analytics\n+ App Insights"]
    SWA["Static Web Apps"]
  end

  FE1 -- REST/SignalR --> API
  FE2 -- REST --> API
  FE2 -- REST --> BILLING
  FE2 -- REST --> DOCS
  FE2 -- REST --> SOCIAL
  FE3 -- REST --> API
  FE3 -- REST --> BILLING
  FE3 -- REST --> DOCS
  FE3 -- REST --> SOCIAL

  API -- MongoDB --> DB1
  BILLING -- MongoDB --> DB2
  DOCS -- MongoDB --> DB3
  SOCIAL -- MongoDB --> DB4

  API -- Calls --> PURGE
  PURGE -- MongoDB --> DB1

  API -- Secrets --> KV
  BILLING -- Secrets --> KV
  DOCS -- Secrets --> KV
  SOCIAL -- Secrets --> KV
  PURGE -- Secrets --> KV

  API -- Files --> BLOB
  DOCS -- Files --> BLOB

  API -- Logs --> LOGS
  BILLING -- Logs --> LOGS
  DOCS -- Logs --> LOGS
  SOCIAL -- Logs --> LOGS
  PURGE -- Logs --> LOGS

  FE1 -- SWA --> SWA
  FE2 -- SWA --> SWA
  FE3 -- SWA --> SWA

  classDef azure fill:#e3f2fd,stroke:#1976d2,stroke-width:2px;
  class Azure_Container_Apps,Azure_Functions,Azure_Infra azure;
```

**Résumé :**
- Chaque microservice a sa propre base Cosmos DB (MongoDB vCore)
- Azure Function (purge utilisateurs) accède à la même base que l’API
- Sécurité centralisée (Key Vault, Managed Identities)
- Stockage fichiers (Blob Storage)
- Monitoring (Log Analytics, App Insights)
- Déploiement web/mobile (Static Web Apps)

---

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
Pour le mobile, un workflow de non-régression exécute la suite de tests avant les déploiements Android et Web, et sur les `pull_request` ciblant `Kayon.FrontEnds/kayon_mobile/**`.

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
La non-régression mobile est couverte par `.github/workflows/ci-mobile-tests.yml` et par les workflows de déploiement mobile.

---

## 🔗 Confirmation d'email multiplateforme (web, mobile, deep link)

### Vue d'ensemble

Kayon gère la confirmation d'email de façon moderne et multiplateforme :

- **Mobile web** : route de confirmation Flutter (`kayon_mobile` sur `/confirm-email`)
- **Mobile** : deep link Android/iOS ouvrant l'app directement sur la confirmation
- **Backend** : endpoint sécurisé, durée configurable (1h), feedback UX clair

### 1. Backend — Endpoint & sécurité

- **Endpoint** : `/api/users/confirm-email?token=...` (GET)
- **Durée de validité** : 1h (configurable via `appsettings.json` → `EmailConfirmation.TokenExpirationMinutes: 60`)
- **Sécurité** : token unique, usage unique, supprimé après validation ou expiration
- **Message** : retour JSON `{ message: "Votre compte a été activé avec succès !" }` ou erreur explicite

**Extrait config :**

```json
"EmailConfirmation": {
  "TokenExpirationMinutes": 60
}
```

### 2. Web — Page de confirmation moderne

- Fichier : `Kayon.FrontEnds/kayon_mobile/lib/features/user/presentation/screens/email_confirmation_handler.dart`
- UX : loader, feedback succès/erreur, bouton retour connexion
- Appel API : POST `/api/auth/confirm-email?token=...` (fallback GET possible)
- Deep link : tente d’ouvrir l’app mobile si installée (`kayon://confirm-email?...`)

### 3. Mobile — Deep link Android/iOS

- **Flutter** : handler dédié (`features/user/presentation/screens/email_confirmation_handler.dart`)
- **Dépendance** : `uni_links` (gère les liens universels)
- **Route** : `/confirm-email` intégrée dans le routeur principal (`app/app.dart`)
- **UX** : feedback visuel, redirection automatique vers login après succès

#### Android App Links
Voir `LIENS_UNIVERSAUX_DEEP_LINKS.md` :

```xml
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data
        android:scheme="https"
        android:host="kayon.fr"
        android:pathPrefix="/confirm-email" />
</intent-filter>
```

#### iOS Universal Links
Voir `LIENS_UNIVERSAUX_DEEP_LINKS.md` :

```
applinks:kayon.fr
```

### 4. Flutter — Intégration complète

- **Handler** : `EmailConfirmationHandler` écoute les liens, extrait le token, appelle l’API, affiche le résultat
- **Route** : `/confirm-email` (voir `app/app.dart`)
- **Message UX** : configurable via `app_localizations_fr/en.dart` (`registrationTokenInfo`)
- **Dépendances** : `uni_links`, `dio`

### 5. Bonnes pratiques & sécurité

- Token usage unique, supprimé après validation/expiration
- Durée configurable (1h par défaut)
- Feedback explicite (succès, erreur, expiré, déjà utilisé)
- Deep link mobile : fallback web si l’app n’est pas installée

---

**Pour toute question ou contribution : voir les fichiers :**
- `Kayon.Backend/Kayon.Api/Controllers/UsersController.cs` (logique token)
- `Kayon.FrontEnds/kayon_mobile/lib/features/user/presentation/screens/email_confirmation_handler.dart` (mobile web)
- `Kayon.FrontEnds/kayon_mobile/lib/features/user/presentation/screens/email_confirmation_handler.dart` (Flutter)
- `LIENS_UNIVERSAUX_DEEP_LINKS.md` (deep links Android/iOS)

---
