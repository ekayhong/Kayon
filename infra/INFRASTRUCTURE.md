# Infrastructure Kayon — Azure Free Tier

## Architecture

```
GitHub Actions
    │
    ├── GHCR (images Docker)
    │
    └── az deployment group create
            │
            ├── Managed Identities (4x — API, Billing, Documents, Social)
            ├── Key Vault Standard
            │       └── 9 secrets (JWT, Mongo, Stripe, Firebase...)
            ├── Cosmos DB vCore M0 (MongoDB)
            │       └── billing_events (Outbox Pattern — remplace Service Bus)
            ├── Blob Storage Standard_LRS
            │       ├── Container : kayon-uploads
            │       └── Container : kayon-documents
            ├── Container Apps Environment
            │       ├── kayon-api        (0.25 vCPU / 0.5 Gi) [minReplicas: 0]
            │       ├── kayon-billing    (0.25 vCPU / 0.5 Gi) [minReplicas: 0]
            │       ├── kayon-documents  (0.5  vCPU / 1.0 Gi) [minReplicas: 0]
            │       └── kayon-social     (0.25 vCPU / 0.5 Gi) [minReplicas: 0]
            ├── Static Web Apps Free (3x)
            │       ├── kayon-prod-website
            │       ├── kayon-prod-backoffice   ← Vue.js 3 (migré depuis Blazor Server)
            │       └── kayon-prod-mobile-web
            ├── Log Analytics + Application Insights
            └── Budget Alert ($10/mois)
```

---

## Migration Backoffice : Blazor Server → Vue.js 3

### Contexte

Le backoffice d'administration était initialement développé en **Blazor Server** (`Kayon.FrontEnds/Kayon.BackOffice/`).

### Pourquoi la migration ?

**Problème principal : coût et contrainte d'infrastructure**

Blazor Server est une application **stateful** — elle maintient un circuit SignalR permanent entre le navigateur et le serveur. Cela impose :

- `minReplicas: 1` obligatoire sur la Container App (scale-to-zero impossible — coupe les circuits actifs et provoque "Réponse nulle du serveur")
- Une Container App à `minReplicas: 1` avec 0.25 vCPU / 0.5 Gi tourne **en continu** : ~648 000 vCPU-s/mois, soit **~$7-8/mois** de frais fixes
- Nécessite une Managed Identity dédiée + accès Key Vault

**Solution : Vue.js 3 sur Static Web App**

Vue.js 3 produit des **fichiers statiques** (HTML/CSS/JS) qui s'hébergent sur Azure Static Web Apps Free tier :

| Critère | Blazor Server (Container App) | Vue.js 3 (Static Web App) |
|---|---|---|
| Coût mensuel | ~$7-8/mois (minReplicas: 1) | **$0/mois** |
| Infrastructure | Container App + Managed Identity + KV | SWA Free tier |
| Scale-to-zero | ❌ Impossible (stateful) | ✅ N/A (statique) |
| Cold start | ~5-10s | ✅ Aucun |
| Déploiement | Docker build + GHCR push | `npm run build` + SWA deploy |
| Maintenance | .NET runtime, Docker, Bicep identity | npm uniquement |

**Économie : ~$7-8/mois** (soit ~$90/an) en restant 100% dans le free tier.

### Ce qui a changé

- `Kayon.FrontEnds/Kayon.BackOffice/` (Blazor) → **supprimé**
- `Kayon.FrontEnds/kayon_backoffice/` (Vue.js 3) → **projet actif**
- `infra/modules/container-apps.bicep` → `kayonBackoffice` Container App supprimée
- `infra/modules/managed-identity.bicep` → `identityBackoffice` supprimée
- `infra/modules/keyvault.bicep` → `rbacBackoffice` supprimé
- `infra/modules/static-web-apps.bicep` → SWA `kayon-prod-backoffice` ajoutée
- `.github/workflows/deploy-backoffice.yml` → build Vue.js + deploy SWA

---

## Bonnes pratiques Bicep appliquées

### Tags sur toutes les ressources

Chaque ressource reçoit 3 tags définis dans `main.bicep` et propagés via paramètre `tags` :

```bicep
{
  project: 'kayon'
  environment: 'prod'   // ou 'staging'
  managedBy: 'bicep'
}
```

Utilité : filtrer dans Azure Cost Management par projet/environnement, identifier les ressources orphelines.

### Locks CanNotDelete

3 locks protègent les ressources critiques contre suppression accidentelle :

| Ressource | Lock |
|---|---|
| Resource Group | `kayon-prod-rg-lock` |
| Key Vault | `kayon-kv-prod-lock` |
| Cosmos DB | `kayon-prod-mongo-lock` |

Pour supprimer un lock avant de détruire l'infra :
```powershell
az lock delete --name kayon-prod-rg-lock --resource-group rg-kayon-prod
az lock delete --name kayon-kv-prod-lock --resource-group rg-kayon-prod --resource-type Microsoft.KeyVault/vaults --resource-name kayon-kv-prod
az lock delete --name kayon-prod-mongo-lock --resource-group rg-kayon-prod --resource-type Microsoft.DocumentDB/mongoClusters --resource-name kayon-prod-mongo
```

### Firewall Cosmos DB conditionnel

La règle `allow-all-dev` (0.0.0.0 → 255.255.255.255) n'est créée qu'en `staging`.
En `prod`, seuls les services Azure internes ont accès (règle `allow-azure-services`).

### minReplicas kayon-api

Tous les services sont à `minReplicas: 0` (scale-to-zero) pour rester dans le free tier.
`minReplicas: 1` en continu sur kayon-api coûterait ~$7-8/mois (648 000 vCPU-s > 180 000 gratuits).
À activer uniquement si le cold start devient inacceptable pour le métier.

### Diagnostic Settings

Les 4 Container Apps envoient leurs logs et métriques vers Log Analytics :
- `ContainerAppConsoleLogs` — stdout/stderr de l'application
- `ContainerAppSystemLogs` — événements système (scaling, crashes)
- `AllMetrics` — CPU, mémoire, requêtes

Accessible dans Azure Portal > Log Analytics > Logs :
```kusto
ContainerAppConsoleLogs_CL
| where ContainerAppName_s == "kayon-api"
| order by TimeGenerated desc
```

---

## Sécurité : Key Vault + Managed Identity

Les secrets ne transitent jamais en clair dans les variables d'environnement des containers.

**Flux :**
1. Bicep crée 4 User-Assigned Managed Identities (une par service)
2. Key Vault est créé avec RBAC activé
3. Chaque identité reçoit le rôle `Key Vault Secrets User` (lecture seule)
4. Les Container Apps référencent les secrets via `keyVaultUrl` + `identity`
5. Au démarrage, Azure injecte les secrets directement depuis Key Vault — aucun secret dans le code ou les pipelines

**Avantage :** Si un secret est compromis, on le change dans Key Vault uniquement. Les apps récupèrent la nouvelle valeur au prochain redémarrage.

---

## Analyse des limites gratuites

### Container Apps — Consumption Plan

| Limite gratuite | Ta config (4 services, scale-to-zero) | Verdict |
|---|---|---|
| 180 000 vCPU-secondes/mois | ~3 services × 0.25 + 1 × 0.5 = 1.25 vCPU max, mais scale-to-zero | ✅ Très large |
| 360 000 GiB-secondes/mois | ~3 × 0.5 + 1 × 1.0 = 2.5 Gi max actif | ✅ Très large |
| 2 millions de requêtes/mois | Dépend du trafic réel | ✅ OK pour démarrage |

**Calcul concret :** Si tes 4 services tournent 2h/jour en moyenne (le reste du temps à zéro) :
- vCPU-s : 1.25 vCPU × 7 200s × 30 jours = 270 000 vCPU-s → sous les 180 000 si usage < ~1h20/jour
- En pratique avec scale-to-zero et un projet en démarrage, tu restes largement dans le gratuit.

> ⚠️ **Point de vigilance :** `kayon-documents` (Playwright) consomme 0.5 vCPU / 1 Gi. Si ce service est sollicité intensément, il peut faire basculer la facture. Surveille-le en priorité dans Application Insights.

### Key Vault Standard

> ⚠️ **Key Vault n'est PAS gratuit à l'usage — voir section dédiée ci-dessous.**

| Opération | Prix | Ta config |
|---|---|---|
| Secrets (lecture/écriture) | $0.03 / 10 000 ops | 10 secrets × 4 apps × N démarrages |
| Clés RSA 2048 | $0.03 / 10 000 ops | Non utilisé |
| Certificats | $3 / renouvellement | Non utilisé |
| Frais fixes | $0 | Aucun frais de base |

**Calcul pour ta config :**
- Chaque démarrage d'un container = 7 à 10 lectures de secrets (selon le service)
- Si tes 4 services redémarrent 50 fois/mois chacun (scale-to-zero) = 200 démarrages × ~8 secrets = 1 600 ops
- 1 600 ops = 0.16 × $0.03 = **$0.0048/mois** → quasi gratuit

**Scénario pire cas :** 1 000 démarrages/mois × 10 secrets = 10 000 ops = **$0.03/mois**

→ Le Key Vault coûte quelques centimes par mois maximum avec ta config. Pas de risque de dépassement significatif.

### Cosmos DB vCore M0

| Limite | Valeur |
|---|---|
| Stockage | 32 GB |
| vCore | 1 partagé |
| Clusters gratuits | 1 par subscription |
| Coût | $0 |

> ⚠️ **1 seul cluster M0 gratuit par subscription Azure.** Si tu as déjà un cluster M0 ailleurs dans la même subscription, tu seras facturé.

### Messaging — Outbox Pattern sur MongoDB

Service Bus Standard a été remplacé par l'**Outbox Pattern sur MongoDB** pour éliminer le frais fixe de ~$10/mois.

**Fonctionnement :**
- `kayon-billing` écrit chaque événement billing dans la collection `billing_events` (status = `published`)
- `kayon-api` poll cette collection toutes les **30 secondes** et traite les events en attente
- Après traitement : status → `consumed`. En cas d'erreur : status → `failed` (dead letter)

| Élément | Valeur |
|---|---|
| Coût | $0 (MongoDB déjà inclus) |
| Latence max notification | ~30 secondes |
| Requêtes MongoDB/jour | ~2 880 (toutes les 30s) |
| Garantie livraison | At-least-once (idempotent) |
| Dead letter | `status = "failed"` + `ErrorMessage` |

> ℹ️ **Quand revenir à un vrai broker (Service Bus) :** si le trafic nécessite du fan-out vers plusieurs consommateurs simultanés, ou si la latence de 30s devient inacceptable pour le métier.

### Service Bus Standard — SUPPRIMÉ

~~Service Bus Standard~~ retiré de l'infrastructure. Voir section Outbox Pattern ci-dessus.

### Blob Storage Standard_LRS

Pas de tier gratuit permanent. Coût très faible :
- Stockage : ~$0.018/GB/mois
- Transactions : $0.0004 / 10 000 ops

Pour un projet en démarrage avec quelques uploads : **< $1/mois**.

### Static Web Apps Free

| Limite | Valeur |
|---|---|
| Bande passante | 100 GB/mois |
| Stockage | 0.5 GB par app |
| Domaines custom | 2 par app |
| Coût | $0 |

✅ Totalement gratuit, aucune limite problématique au démarrage.

### Log Analytics + Application Insights

| Limite gratuite | Valeur |
|---|---|
| Ingestion | 5 GB/mois |
| Rétention | 90 jours (30 configuré dans Bicep) |

✅ 5 GB/mois est très large pour 4 microservices en démarrage.

---

## Résumé coûts estimés

| Service | Coût mensuel estimé |
|---|---|
| Container Apps | $0 (scale-to-zero) |
| Cosmos DB M0 | $0 |
| Key Vault | ~$0.01 – $0.05 |
| Blob Storage | ~$0.10 – $0.50 |
| ~~Service Bus Standard~~ | ~~$10/mois~~ → remplacé par Outbox Pattern |
| Static Web Apps (3x) | $0 |
| Log Analytics / App Insights | $0 |
| **Total estimé** | **~$0.10 – $0.55/mois** |

> Économie de ~$10/mois grâce au remplacement de Service Bus par l'Outbox Pattern sur MongoDB.

---

## Déploiement

### Prérequis

```powershell
az login
az account set --subscription "<subscription-id>"
```

### Remplir les paramètres

```powershell
Copy-Item infra/main.bicepparam.example infra/main.bicepparam
# Éditer infra/main.bicepparam avec les vraies valeurs
```

### Dry-run (simulation sans créer de ressources)

```powershell
.\infra\deploy.ps1 -WhatIf
```

Le `--what-if` appelle l'API Azure Resource Manager qui simule le déploiement et retourne :
- les ressources qui seraient **créées** (vert)
- les ressources qui seraient **modifiées** (orange)
- les ressources qui seraient **supprimées** (rouge)
- les ressources **inchangées** (gris)

Aucune ressource n'est créée ou facturée pendant un what-if.

### Déploiement réel

```powershell
.\infra\deploy.ps1
```

Le script affiche automatiquement les valeurs à copier dans GitHub Secrets après le déploiement.

### Ordre de déploiement (géré automatiquement par Bicep)

```
1. monitoring          (Log Analytics, App Insights)
2. cosmosdb            (Cosmos DB M0)
3. storage             (Blob Storage + containers)
4. managed-identity    (4 Managed Identities)
5. keyvault            (Key Vault + secrets + RBAC)
6. container-apps      (4 Container Apps avec secrets KV)
7. static-web-apps     (3 SWA)
8. budget              (Budget alert)
```

---

## Après le déploiement

Récupérer les tokens SWA pour GitHub Secrets :

```powershell
az staticwebapp secrets list --name "kayon-prod-website" --resource-group rg-kayon-prod --query "properties.apiKey" -o tsv
az staticwebapp secrets list --name "kayon-prod-backoffice" --resource-group rg-kayon-prod --query "properties.apiKey" -o tsv
az staticwebapp secrets list --name "kayon-prod-mobile-web" --resource-group rg-kayon-prod --query "properties.apiKey" -o tsv
```

Vérifier que les Container Apps sont sains :

```powershell
az containerapp list --resource-group rg-kayon-prod --query "[].{name:name, fqdn:properties.configuration.ingress.fqdn}" -o table
```

---

## Fichiers sensibles (jamais commités)

| Fichier | Contenu |
|---|---|
| `infra/main.bicepparam` | Secrets de déploiement Azure |
| `Kayon.Backend/.env.local` | Variables locales dev |
| `Kayon.Backend/docker-compose.override.yml` | Overrides Docker locaux |
| `Kayon.Backend/firebase-service-account.json` | Clé Firebase |
| `k8s/secrets.yaml` | Secrets Kubernetes |
