# Kayon

Plateforme immobiliere full-stack, composee de microservices .NET, d'un back-office Vue.js 3, d'une application mobile Flutter, et d'une infrastructure Azure (Bicep) avec option Kubernetes pour le dev/test.

## Sommaire

1. Vision du projet
2. Architecture globale
3. Structure du monorepo
4. Stack technique
5. Demarrage rapide local
6. Configuration et secrets
7. Tests et qualite
8. Deploiement Azure (Bicep)
9. Deploiement Kubernetes (optionnel)
10. CI/CD GitHub Actions
11. Observabilite et exploitation
12. Documentation interne utile
13. Commandes pratiques
14. Roadmap technique suggeree
15. Guide contributeurs
16. Architecture visuelle

## 1) Vision du projet

Kayon est une plateforme de gestion immobiliere orientee usage terrain:

- Gestion des utilisateurs/agences/biens/contacts/notifications
- Paiement et donations (Stripe)
- Generation de documents
- Integrations reseaux sociaux
- Experience admin (back-office web) + experience mobile (Flutter)

Le projet vise un cout d'infrastructure bas (free tiers Azure) avec une architecture evolutive.

## 2) Architecture globale

### Frontends

- `Kayon.FrontEnds/kayon_backoffice`: SPA Vue.js 3 (admin)
- `Kayon.FrontEnds/kayon_mobile`: app Flutter (web + mobile)
- `Kayon.FrontEnds/kayon_website`: site vitrine statique

### Backend

- `Kayon.Backend/Kayon.Api`: API principale
- `Kayon.Backend/Kayon.Billing.Api`: billing/donations Stripe
- `Kayon.Backend/Kayon.Documents.Api`: templates + generation PDF
- `Kayon.Backend/Kayon.SocialService.Api`: integrations sociales
- `Kayon.Functions.Isolated`: Azure Functions (purge utilisateurs en attente)

### Donnees et messaging

- MongoDB par service (bases separees)
- RabbitMQ present en local via Docker Compose
- Pattern Outbox MongoDB mentionne dans l'infra Azure pour limiter les couts

### Cloud

- Azure Container Apps pour les APIs
- Azure Static Web Apps pour les fronts web
- Azure Cosmos DB vCore (API MongoDB)
- Azure Key Vault + Managed Identities
- Log Analytics + Application Insights

## 3) Structure du monorepo

```text
Kayon/
|- Kayon.Backend/
|  |- Kayon.Api/
|  |- Kayon.Billing.Api/
|  |- Kayon.Documents.Api/
|  |- Kayon.SocialService.Api/
|  |- Kayon.Api.Tests/
|  |- docker-compose.yml
|- Kayon.FrontEnds/
|  |- kayon_backoffice/
|  |- kayon_mobile/
|  |- kayon_website/
|- Kayon.Functions.Isolated/
|- infra/
|  |- main.bicep
|  |- main.bicepparam.example
|  |- modules/
|- k8s/
|  |- namespace.yaml
|  |- mongodb.yaml
|  |- kayon-api.yaml
|  |- secrets.yaml.example
|- .github/workflows/
|- Kayon.sln
```

Notes:

- `Kayon.sln` inclut actuellement `Kayon.Api`, `Kayon.Billing.Api`, `Kayon.SocialService.Api`.
- `Kayon.Documents.Api` existe bien dans le repo mais n'apparait pas dans la solution actuelle.

## 4) Stack technique

### Backend

- .NET `net9.0` (APIs)
- Azure Function en `net8.0` (isolated worker)
- MongoDB.Driver, JWT, Serilog, Swagger
- Stripe.net (billing)
- Playwright + Scriban (documents)

### Frontend

- Vue 3 + TypeScript + Vite (back-office)
- Flutter/Dart 3 (mobile + web)
- Riverpod, go_router, dio, firebase messaging

### Infra/DevOps

- Bicep modulaire (`infra/modules/*.bicep`)
- Docker Compose local
- Kubernetes manifests de dev (`k8s/`)
- GitHub Actions (build/test/deploy)

## 5) Demarrage rapide local

### Prerequis

- Docker Desktop
- .NET SDK (pour run local hors Docker/tests)
- Node.js 20+ (back-office)
- Flutter SDK (mobile/web)
- (Optionnel) kubectl pour le mode Kubernetes

### 5.1 Lancer le backend local (Docker Compose)

Depuis `Kayon.Backend/`:

```bash
docker compose up -d --build
```

Services exposes localement:

- API: `http://localhost:8080`
- Billing: `http://localhost:8081`
- Documents: `http://localhost:8083`
- Social: `http://localhost:8084`
- Mongo Express: `http://localhost:8082`
- RabbitMQ UI: `http://localhost:15672`

### 5.2 Lancer le back-office Vue

Depuis `Kayon.FrontEnds/kayon_backoffice/`:

```bash
npm install
npm run dev
```

Par defaut: `http://localhost:5173`.

### 5.3 Lancer le mobile Flutter

Depuis `Kayon.FrontEnds/kayon_mobile/`:

```bash
flutter pub get
flutter run -d chrome
```

Exemple avec URLs backend locales:

```bash
flutter run -d chrome \
  --dart-define=API_BASE_URL_WEB=http://localhost:8080 \
  --dart-define=BILLING_BASE_URL_WEB=http://localhost:8081 \
  --dart-define=DOCUMENTS_BASE_URL_WEB=http://localhost:8083/api \
  --dart-define=SOCIAL_BASE_URL_WEB=http://localhost:8084/api
```

## 6) Configuration et secrets

### Local Docker

Le projet utilise des variables d'environnement sensibles (JWT, Mongo, Stripe, Firebase, etc.) via:

- `Kayon.Backend/docker-compose.yml` (references)
- un fichier override local non versionne (ou `.env` local selon votre usage)

### Infra Azure

- Copier `infra/main.bicepparam.example` vers `infra/main.bicepparam`
- Remplir les secrets requis (`jwtSecretKey`, `mongoDbAdminPassword`, `stripeApiKey`, etc.)

### Kubernetes

- Copier `k8s/secrets.yaml.example` vers `k8s/secrets.yaml`
- Encoder les valeurs en base64

Important: ne jamais commiter de secrets reels.

## 7) Tests et qualite

### Backend (.NET)

Projet de tests disponible:

- `Kayon.Backend/Kayon.Api.Tests`

Exemple de lancement:

```bash
dotnet test Kayon.Backend/Kayon.Api.Tests/Kayon.Api.Tests.csproj
```

### Back-office

Depuis `Kayon.FrontEnds/kayon_backoffice/`:

```bash
npm run lint
npm run build
```

### Mobile

Tests executes en CI via workflow dedie (`ci-mobile-tests.yml`) avec couverture.

## 8) Deploiement Azure (Bicep)

### 8.1 Principe

Le dossier `infra/` decrit une infra complete et modulable:

- Monitoring
- CosmosDB (Mongo vCore)
- Storage
- Managed Identity
- Key Vault
- Container Apps
- Static Web Apps
- Budget
- Function App

### 8.2 Commandes

PowerShell:

```powershell
.\infra\deploy.ps1
```

Dry-run:

```powershell
.\infra\deploy.ps1 -WhatIf
```

Le script controle notamment un cas dangereux: `env=prod` avec Stripe test key.

## 9) Deploiement Kubernetes (optionnel)

Le dossier `k8s/` fournit un scenario de deploiement local/dev Kubernetes (namespace, MongoDB, API).

Rapide:

- Windows: `./k8s/deploy.ps1`
- Linux/macOS: `./k8s/deploy.sh`

Manuel:

```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/mongodb-config.yaml
kubectl apply -f k8s/mongodb.yaml
kubectl apply -f k8s/secrets.yaml
kubectl apply -f k8s/kayon-api.yaml
```

## 10) CI/CD GitHub Actions

Workflows identifies:

- `deploy-api.yml`
- `deploy-billing.yml`
- `deploy-documents.yml`
- `deploy-social.yml`
- `deploy-functions.yml`
- `deploy-backoffice.yml`
- `deploy-website.yml`
- `deploy-mobile-web.yml`
- `deploy-mobile-android.yml`
- `ci-mobile-tests.yml`

Chaque domaine (API, fronts, mobile, functions) est isole, ce qui simplifie les deploiements cibles.

## 11) Observabilite et exploitation

Le projet est prepare pour:

- Application Insights
- Log Analytics
- Health checks sur APIs
- Alertes budget Azure

Conseille:

- Corriger et centraliser les seuils d'alertes par environnement
- Formaliser des dashboards (latence, erreurs, redemarrages, cout)

## 12) Documentation interne utile

- `infra/INFRASTRUCTURE.md`
- `Kayon.Backend/README.md`
- `k8s/README.md`
- `Kayon.FrontEnds/kayon_mobile/README.md`
- `Kayon.FrontEnds/kayon_website/README.md`
- `LIENS_UNIVERSAUX_DEEP_LINKS.md`

## 13) Commandes pratiques

### Backend Docker

```bash
cd Kayon.Backend
docker compose up -d --build
docker compose logs -f kayon-api
docker compose down
```

### Tests backend

```bash
dotnet test Kayon.Backend/Kayon.Api.Tests/Kayon.Api.Tests.csproj
```

### Back-office

```bash
cd Kayon.FrontEnds/kayon_backoffice
npm install
npm run dev
npm run lint
npm run build
```

### Mobile

```bash
cd Kayon.FrontEnds/kayon_mobile
flutter pub get
flutter test
flutter run -d chrome
```

## 14) Roadmap technique suggeree

1. Ajouter `Kayon.Documents.Api` dans `Kayon.sln` pour homogeneiiser les commandes dev Visual Studio.
2. Ajouter un README technique dedie par microservice (variables, endpoints, scenarios de test).
3. Ajouter une strategie de versionning unifiee (API + mobile + back-office).
4. Completer la politique de secrets (rotation et verification automatisee en CI).
5. Ajouter des tests d'integration cross-services (auth, billing, notifications, documents).

## 15) Guide contributeurs

Cette section sert d'onboarding rapide pour contribuer proprement au projet.

### 15.1 Parcours onboarding (15-30 min)

1. Cloner le repo et verifier les prerequis locaux (Docker, Node, Flutter, .NET).
2. Lancer le socle backend local avec Docker Compose.
3. Lancer le back-office ou le mobile selon votre scope de travail.
4. Verifier les tests/lints de votre domaine avant tout commit.
5. Ouvrir une PR avec une description orientee impact metier + impact technique.

### 15.2 Workflow Git recommande

- Branche de travail: `feature/...`, `fix/...`, `chore/...`
- Commits atomiques (un objectif clair par commit)
- Message de commit explicite:
  - `feat(api): ajout endpoint X`
  - `fix(mobile): corrige la gestion du token refresh`
  - `chore(infra): ajuste variable Bicep`

### 15.3 Checklist avant push

- Aucun secret dans les fichiers versionnes
- Build/lint local OK sur la zone modifiee
- Pas de modification hors scope fonctionnel
- README/doc mis a jour si impact run/deploy/config

### 15.4 Checklist PR (review-ready)

- Contexte du probleme clairement decrit
- Solution expliquee en 5-10 lignes max
- Risques et impacts identifies
- Strategie de test explicite (manuel + auto)
- Rollback possible decrit si changement sensible

### 15.5 Standards de contribution par zone

Backend .NET:

- Privilegier des changements ciblés et testables
- Ajouter/adapter les tests dans `Kayon.Backend/Kayon.Api.Tests` si logique metier impactee
- Maintenir la coherence des contrats API (DTOs, endpoints, erreurs)

Back-office Vue:

- Verifier `npm run lint` et `npm run build`
- Eviter les regressions UX sur les ecrans admin critiques

Mobile Flutter:

- Verifier au minimum `flutter test`
- Tester les variables `--dart-define` quand endpoints ou config changent

Infra Bicep/K8s:

- Eviter les modifications destructives non necessaires
- Documenter explicitement l'impact cout/securite/exploitation

### 15.6 Politique de secrets

- Ne jamais commiter: mots de passe, tokens, JSON de service account, clefs Stripe, etc.
- Utiliser les templates fournis:
  - `infra/main.bicepparam.example`
  - `k8s/secrets.yaml.example`
- Local: surcharges non versionnees (`docker-compose.override.yml`, fichiers .env locaux)

### 15.7 Ou contribuer selon votre objectif

- Features metier API: `Kayon.Backend/Kayon.Api`
- Paiements: `Kayon.Backend/Kayon.Billing.Api`
- Documents/PDF: `Kayon.Backend/Kayon.Documents.Api`
- Integrations sociales: `Kayon.Backend/Kayon.SocialService.Api`
- Admin web: `Kayon.FrontEnds/kayon_backoffice`
- Mobile: `Kayon.FrontEnds/kayon_mobile`
- Infra cloud: `infra/`
- Infra K8s locale: `k8s/`

## 16) Architecture visuelle

### 16.1 C4 - Contexte systeme

```mermaid
C4Context
  title Kayon - System Context

  Person(user, "Utilisateur", "Agent immobilier ou administrateur")
  Person_Ext(stripe, "Stripe", "Paiement et webhook billing")
  Person_Ext(facebook, "Facebook", "OAuth social login")

  System_Boundary(kayon, "Plateforme Kayon") {
    System(mobile, "kayon_mobile", "App Flutter web/mobile")
    System(backoffice, "kayon_backoffice", "SPA Vue 3")
    System(api, "kayon-api", "API principale")
    System(billing, "kayon-billing", "Paiements et donations")
    System(docs, "kayon-documents", "Templates + generation PDF")
    System(social, "kayon-social", "Integrations sociales")
    SystemDb(db, "CosmosDB Mongo", "Bases metier par service")
  }

  Rel(user, mobile, "Utilise", "HTTPS")
  Rel(user, backoffice, "Administre", "HTTPS")
  Rel(mobile, api, "Consomme l'API", "REST/SignalR")
  Rel(backoffice, api, "Consomme l'API", "REST")
  Rel(backoffice, billing, "Pilote le billing", "REST")
  Rel(backoffice, docs, "Genere des documents", "REST")
  Rel(backoffice, social, "Gere les reseaux sociaux", "REST")
  Rel(api, db, "Lit/Ecrit", "Mongo")
  Rel(billing, db, "Lit/Ecrit", "Mongo")
  Rel(docs, db, "Lit/Ecrit", "Mongo")
  Rel(social, db, "Lit/Ecrit", "Mongo")
  Rel(billing, stripe, "Cree sessions et traite webhooks", "HTTPS")
  Rel(social, facebook, "OAuth callback", "HTTPS")
```

### 16.2 Flux Auth (login -> refresh -> logout)

```mermaid
sequenceDiagram
  autonumber
  actor Client
  participant Front as Mobile/Backoffice
  participant Api as kayon-api
  participant Db as MongoDB

  Client->>Front: Saisie email/mot de passe
  Front->>Api: POST /api/auth/login
  Api->>Db: Verification utilisateur
  Db-->>Api: Profil + hash
  Api-->>Front: JWT + Refresh token
  Front-->>Client: Session ouverte

  Client->>Front: Action protegee
  Front->>Api: GET ressource (Authorization: Bearer JWT)
  Api-->>Front: 200 OK

  Front->>Api: POST /api/auth/refresh
  Api->>Db: Verification refresh token
  Api-->>Front: Nouveau JWT

  Front->>Api: POST /api/auth/logout
  Api->>Db: Revocation refresh token
  Api-->>Front: 200 OK
```

### 16.3 Flux Billing (checkout -> webhook -> notification)

```mermaid
sequenceDiagram
  autonumber
  actor Client
  participant Front as Backoffice/Mobile
  participant Billing as kayon-billing
  participant Stripe
  participant Api as kayon-api
  participant Db as MongoDB

  Client->>Front: Lance un paiement
  Front->>Billing: POST /api/donation/donations/checkout
  Billing->>Stripe: Create checkout session
  Stripe-->>Billing: checkoutUrl + sessionId
  Billing-->>Front: URL paiement
  Front-->>Client: Redirection Stripe

  Stripe-->>Billing: Webhook payment_succeeded
  Billing->>Db: Enregistre evenement billing
  Billing->>Api: Notification interne (API key)
  Api->>Db: Cree notification utilisateur
  Api-->>Front: Notification disponible

  Front->>Billing: GET /api/donation/plans
  Billing-->>Front: Plans + statut abonnement
```

## 17) Couts de l'infrastructure Azure

### 17.1 Estimation actuelle (mars 2026)

| Service Azure | Offre | Cout mensuel estime | Notes |
|---|---|---:|---|
| Container Apps (API, Billing, Documents, Social) | Free tier (scale-to-zero) | 0 EUR | 180 000 vCPU-s/mois gratuits, cold start possible |
| Static Web Apps (website, backoffice, mobile-web) | Free tier | 0 EUR | Limite 3 apps gratuites |
| Cosmos DB vCore (MongoDB) | M0 (free) | 0 EUR | 1 cluster gratuit, 1 vCore, 32 Go |
| Key Vault Standard | Pay-per-use | ~0.10 EUR | Cout faible, depend du nombre de lectures de secrets |
| Blob Storage Standard_LRS | Usage faible | ~0.01 EUR | < 1 Go/mois dans un usage de demarrage |
| Log Analytics + Application Insights | Free tier | 0 EUR | 5 Go logs/mois gratuits |
| Azure Functions (purge) | Free tier | 0 EUR | 1 million executions/mois |
| Budget Alert | Gratuit | 0 EUR | Suivi cout Azure |

**Total mensuel typique estime:** ~0.10 a 0.20 EUR

### 17.2 Evolution possible avec plus de trafic

- Monter les Container Apps en SKU plus performant pour reduire le cold start
- Ajouter Front Door/CDN pour optimiser la latence globale
- Passer Cosmos DB vers une offre dimensionnee production
- Augmenter la retention/ingestion monitoring si besoin d'observabilite avancee

Ordre de grandeur d'une infra plus "pro" (multi-services + monitoring et perf renforces): autour de 100 a 120 EUR/mois, selon trafic et retention logs.

---

Si vous voulez, je peux ensuite generer:

- une version EN de ce README,
- un diagramme C4 plus formel,
- ou un guide "onboarding dev en 15 minutes" base sur votre stack actuelle.