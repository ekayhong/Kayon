# Guide de déploiement Kayon

Ce guide reprend aussi la logique de conception du projet: l'objectif est de déployer sur Azure avec un coût maîtrisé, en privilégiant les services managés et une évolution progressive de l'infrastructure.

## Table des matières

1. [Développement local](#développement-local)
2. [Staging Azure](#staging-azure)
3. [Production](#production)
4. [Troubleshooting](#troubleshooting)

---

## Développement local

### Prérequis

```bash
# Backend
- .NET 9 SDK
- Docker & Docker Compose
- Azure Storage Emulator (optionnel)

# Frontend Mobile
- Flutter SDK (latest)
- Android Studio / Xcode

# Frontend Web
- Node.js 20+
- npm ou pnpm
```

### Setup rapide

```bash
# 1. Clone le repo
git clone https://github.com/ekayhong/Kayon.git
cd Kayon

# 2. Variables d'environnement backend
cd Kayon.Backend
cp .env.example .env.local
# Editer .env.local avec tes valeurs locales

# 3. Base de données locale
docker-compose up -d mongodb
# Attend 30s pour que MongoDB soit prêt

# 4. Restaurer les packages NuGet
dotnet restore

# 5. Migrations (si applicable)
cd Kayon.Api
dotnet ef database update --context KayonDbContext

# 6. Démarrer API
dotnet run

# API disponible sur http://localhost:5000
# Swagger UI: http://localhost:5000/swagger
```

### Setup Frontend Mobile

```bash
cd Kayon.FrontEnds/kayon_mobile

# Récupérer google-services.json (Firebase)
# Placer dans: android/app/

# Configuration local
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

# Run sur device/émulateur
flutter run -d chrome # Web
flutter run -d emulator-5554 # Android
flutter run -d iPhone # iOS
```

### Setup Frontend Web

```bash
cd Kayon.FrontEnds/kayon_backoffice

# Installer dépendances
npm install

# Config environnement
cp .env.example .env.local
# Editer API_URL, etc.

# Dev server
npm run dev

# Accès: http://localhost:3000
```

### Variables d'environnement locales

**`.env.local` (Backend)**
```ini
# Database
MONGODB_URI=mongodb://localhost:27017
DATABASE_NAME=kayon_local

# Authentication
JWT_SECRET_KEY=your-local-dev-key-min-32-chars
JWT_ISSUER=Kayon.Api
JWT_AUDIENCE=Kayon.Mobile

# Firebase
FIREBASE_PROJECT_ID=kayon-536a2
FIREBASE_PRIVATE_KEY=[from Firebase console]
FIREBASE_CLIENT_EMAIL=firebase-adminsdk-xxx@kayon-536a2.iam.gserviceaccount.com

# SMTP (notifications)
SMTP_HOST=smtp.ovh.net
SMTP_PORT=587
SMTP_USER=your-email@kayon.fr
SMTP_PASSWORD=your-password
SMTP_FROM=noreply@kayon.fr

# Redis (optionnel)
REDIS_CONNECTION_STRING=localhost:6379

# App environment
ASPNETCORE_ENVIRONMENT=Development
```

**`.env.local` (Frontend)**
```ini
VUE_APP_API_URL=http://localhost:5000/api
VUE_APP_FIREBASE_CONFIG={"apiKey":"...","authDomain":"..."}
VITE_API_BASE=http://localhost:5000
```

### Run tous les services localement

```bash
# Terminal 1: Backend
cd Kayon.Backend/Kayon.Api
dotnet run

# Terminal 2: Mobile (Web)
cd Kayon.FrontEnds/kayon_mobile
flutter run -d chrome

# Terminal 3: Backoffice
cd Kayon.FrontEnds/kayon_backoffice
npm run dev

# Tous les services tournent localement
```

---

## Staging Azure

### Prérequis

```bash
# CLI tools
az cli version 2.50+
dotnet 9 sdk

# Accès Azure
az login
# Puis sélectionner subscription Kayon
az account set --subscription <SUBSCRIPTION_ID>
```

### Infrastructure Staging

```bash
# 1. Déployer infrastructure Bicep
cd infra/
az deployment group create \
  --resource-group kayon-staging \
  --template-file main.bicep \
  --parameters main.bicepparam \
  --what-if  # Voir les changements avant d'appliquer

# 2. Appliquer les changements
az deployment group create \
  --resource-group kayon-staging \
  --template-file main.bicep \
  --parameters main.bicepparam
```

### Déployer Backend vers staging

```bash
# 1. Build image Docker
az acr build \
  --registry <ACR_NAME> \
  --image kayon-api:staging-$(date +%s) \
  --file Kayon.Backend/Kayon.Api/Dockerfile \
  Kayon.Backend/

# 2. Déployer vers Container Apps
az containerapp update \
  --name kayon-api \
  --resource-group kayon-staging \
  --image <ACR_LOGIN_SERVER>/kayon-api:staging-<TAG>

# 3. Vérifier santé
az containerapp show \
  --name kayon-api \
  --resource-group kayon-staging \
  --query properties.provisioningState
```

### Déployer Frontend vers staging

```bash
# 1. Build application
npm run build

# 2. Upload vers Static Web Apps
az staticwebapp create \
  --name kayon-backoffice-staging \
  --resource-group kayon-staging \
  --source ./dist \
  --location westeurope

# 3. Configuration custom domain (optionnel)
az staticwebapp custom-domain add \
  --name kayon-backoffice-staging \
  --resource-group kayon-staging \
  --domain-name staging.kayon.fr
```

### Vérifier le déploiement

```bash
# Health checks
curl https://kayon-api-staging.azurecontainerapps.io/health
curl https://kayon-backoffice-staging.azurewebsites.net/health

# Logs
az containerapp logs show \
  --name kayon-api \
  --resource-group kayon-staging \
  --follow

# Metrics
az monitor metrics list \
  --resource /subscriptions/.../resourceGroups/kayon-staging/providers/Microsoft.App/containerApps/kayon-api
```

---

## Production

### Checklist avant déploiement

- [ ] Tous les tests passent (`npm test`, `flutter test`, `dotnet test`)
- [ ] Code review approuvé
- [ ] Database migrations testées
- [ ] Secrets mis à jour dans Key Vault
- [ ] Rollback plan documenté
- [ ] Monitoring configuré (App Insights)
- [ ] Logs centralisés (Azure Monitor)

### Déploiement production

```bash
# 1. Tag version
git tag -a v1.2.3 -m "Release version 1.2.3"
git push origin v1.2.3

# 2. Build + push image
az acr build \
  --registry kayon-prod \
  --image kayon-api:v1.2.3 \
  Kayon.Backend/Kayon.Api/Dockerfile

# 3. Blue-green deployment
# Déployer sur "green" en parallel
az containerapp update \
  --name kayon-api-green \
  --resource-group kayon-production \
  --image kayon-prod.azurecr.io/kayon-api:v1.2.3

# 4. Tests smoke sur green
./scripts/smoke-tests.sh https://kayon-api-green.azurecontainerapps.io

# 5. Switch traffic (si tests passent)
az containerapp ingress traffic set \
  --name kayon-api \
  --resource-group kayon-production \
  --traffic kayon-api-blue=0 kayon-api-green=100

# 6. Monitoring (30 min)
# Surveiller logs, metrics, erreurs
az monitor metrics list \
  --resource kayon-api-production \
  --interval PT1M
```

### Rollback procedure

```bash
# En cas de problème, revenir à version précédente
az containerapp update \
  --name kayon-api \
  --resource-group kayon-production \
  --image kayon-prod.azurecr.io/kayon-api:v1.2.2  # version antérieure

# Puis switcher traffic back
az containerapp ingress traffic set \
  --name kayon-api \
  --resource-group kayon-production \
  --traffic kayon-api-blue=100 kayon-api-green=0
```

### Multi-région (optionnel)

```bash
# Déployer dans westeurope ET eastus
az containerapp create \
  --name kayon-api-east \
  --resource-group kayon-production-east \
  --region eastus \
  --image kayon-prod.azurecr.io/kayon-api:v1.2.3

# Traffic manager (géo-distribution)
az network traffic-manager profile create \
  --name kayon-api-tm \
  --resource-group kayon-production \
  --routing-method Geographic
```

---

## Troubleshooting

### 1. API ne démarre pas localement

```bash
# Vérifier MongoDB
docker-compose ps
# Si pas running:
docker-compose up -d mongodb

# Vérifier base de données
mongosh mongodb://localhost:27017

# Vérifier JWT secret
echo $JWT_SECRET_KEY
# Doit être >= 32 caractères
```

### 2. Flutter app ne se connecte pas à l'API

```bash
# Vérifier IP API depuis device
# Sur émulateur Android: http://10.0.2.2:5000
# Sur device iOS: nécessite IP locale ou ngrok

# Tester connexion
curl -i http://localhost:5000/health

# Vérifier CORS
# Dans Kayon.Api/Program.cs
app.UseCors(policy => policy
  .AllowAnyOrigin()
  .AllowAnyMethod()
  .AllowAnyHeader());
```

### 3. Cosmos DB quota dépassé

```bash
# Vérifier RU actuels
az cosmosdb sql database throughput show \
  --account-name kayon-cosmos \
  --resource-group kayon-production \
  --database-name kayon_db

# Augmenter RU
az cosmosdb sql database throughput update \
  --account-name kayon-cosmos \
  --resource-group kayon-production \
  --database-name kayon_db \
  --throughput 10000
```

### 4. Container App ne démarre pas

```bash
# Vérifier logs
az containerapp logs show \
  --name kayon-api \
  --resource-group kayon-production \
  --follow

# Vérifier CPU/mémoire
az containerapp show \
  --name kayon-api \
  --resource-group kayon-production \
  --query properties.template

# Augmenter si nécessaire
az containerapp update \
  --name kayon-api \
  --resource-group kayon-production \
  --memory 2 --cpu 1
```

### 5. Secrets non trouvés

```bash
# Vérifier secrets dans Key Vault
az keyvault secret list \
  --vault-name kayon-vault

# Ajouter secret manquant
az keyvault secret set \
  --vault-name kayon-vault \
  --name "JwtSecretKey" \
  --value "your-secret-here"

# Vérifier Container App peut accéder
az identity federated-credential create \
  --name kayon-api-managed-id \
  --identity-name kayon-api-mi \
  --resource-group kayon-production \
  --issuer https://kayon-production.azurecontainerapps.io
```

---

## Monitoring & Logging

### Logs centralisés

```bash
# Stream logs en temps réel
az containerapp logs show \
  --name kayon-api \
  --resource-group kayon-production \
  --follow

# Query historique
az monitor log-analytics query \
  --workspace <WORKSPACE_ID> \
  --analytics-query 'ContainerAppConsoleLogs_CL | where TimeGenerated > ago(1h)'
```

### Alertes

```bash
# Créer alerte sur CPU élevé
az monitor metrics alert create \
  --name kayon-api-high-cpu \
  --resource-group kayon-production \
  --scopes /subscriptions/.../resourceGroups/.../providers/Microsoft.App/containerApps/kayon-api \
  --condition "avg Cpu > 80" \
  --window-size 5m \
  --evaluation-frequency 1m
```

---

## FAQ

**Q: Comment mettre à jour les secrets en production?**
A: Via Key Vault → Container App redémarre automatiquement

**Q: Combien de temps un déploiement prend?**
A: ~5 min (build) + ~2 min (deploy) + tests

**Q: Puis-je déployer sans downtime?**
A: Oui, via blue-green deployment (voir section Production)

**Q: Comment rollback rapidement?**
A: `az containerapp update` avec ancienne image (< 1 min)
