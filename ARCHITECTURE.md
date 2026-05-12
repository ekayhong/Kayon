# Architecture Kayon

## Vue d'ensemble

Kayon est une plateforme de gestion immobilière distribuée composée de **microservices backend**, d'**applications frontales mobiles et web**, et d'une **infrastructure cloud scalable**.

```
┌─────────────────────────────────────────────────────────────────┐
│                        Client Layer                             │
├──────────────────┬──────────────────┬──────────────────────────┤
│  Mobile (Flutter)│ Backoffice (Vue) │ Website (Vue)            │
│  • Dashboard     │ • Admin Panel     │ • Public listings        │
│  • Properties    │ • Reporting       │ • SEO optimized          │
│  • Contacts      │ • User Mgmt       │ • Social sharing         │
└──────────────────┴──────────────────┴──────────────────────────┘
                            │
           ┌────────────────┼────────────────┐
           │                │                │
           ▼                ▼                ▼
    ┌─────────────┐ ┌──────────────┐ ┌─────────────┐
    │ API Gateway │ │ Auth Service │ │ Real-time   │
    │ (SignalR)   │ │ (Firebase)   │ │ Hub         │
    └─────────────┘ └──────────────┘ └─────────────┘
           │
    ┌──────┴──────┬──────────┬──────────┬──────────┐
    │             │          │          │          │
    ▼             ▼          ▼          ▼          ▼
┌────────┐  ┌────────┐  ┌────────┐  ┌────────┐  ┌────────┐
│ Kayon  │  │Billing │  │Document│  │ Social │  │Function│
│  API   │  │  API   │  │  API   │  │  API   │  │  App   │
│        │  │        │  │        │  │        │  │        │
└────────┘  └────────┘  └────────┘  └────────┘  └────────┘
    │          │          │          │          │
    └──────────┴──────────┴──────────┴──────────┘
             │
    ┌────────┴────────┬──────────┬──────────┐
    │                 │          │          │
    ▼                 ▼          ▼          ▼
┌─────────┐   ┌────────────┐ ┌──────────┐ ┌────────┐
│ Cosmos  │   │ Azure Blob │ │Service   │ │Queue   │
│   DB    │   │  Storage   │ │  Bus     │ │Storage │
└─────────┘   └────────────┘ └──────────┘ └────────┘
    │
    └─ Multi-partition (tenantId, userId hierarchy)
```

## Composants principaux

### 1. Backend Services (.NET 9)

#### **Kayon.Api** (Service principal)
- Gestion des propriétés (CRUD, recherche)
- Gestion des contacts (buyers, sellers, agents)
- Transactions et pipeline
- Authentification JWT
- Rate limiting par tenant

**Stack** : ASP.NET Core 9, Cosmos DB, Firebase

#### **Kayon.Billing.Api**
- Facturation et devis
- Gestion des commissions
- Rapports financiers

**Stack** : ASP.NET Core, Cosmos DB

#### **Kayon.Documents.Api**
- Templates de documents
- Génération et stockage
- Gestion des fichiers

**Stack** : ASP.NET Core, Azure Blob Storage

#### **Kayon.SocialService.Api**
- Partage multi-réseaux
- Analytics de partage
- Webhooks intégrations

**Stack** : ASP.NET Core, Service Bus

#### **Kayon.Functions**
- Nettoyage données obsolètes
- Notifications asynchrones
- Imports batch

**Stack** : Azure Functions (.NET Isolated)

### 2. Frontend Applications

#### **Mobile (Flutter)**
- **Responsabilité** : Application mobile iOS/Android
- **Architecture** : Riverpod (state management)
- **Plateformes** : iOS, Android, Web
- **État** : Production-ready avec notifications temps réel

#### **Backoffice (Vue.js 3)**
- **Responsabilité** : Interface admin et agent
- **Routing** : Vue Router
- **State** : Pinia
- **Cible** : Desktop/Tablet

#### **Website (Vue.js 3)**
- **Responsabilité** : Site public SEO-friendly
- **Features** : Recherche, filtres, partage social
- **SSG capable** : Pour perf et SEO

### 3. Infrastructure Azure (Bicep IaC)

| Ressource | Fonction | Config |
|-----------|----------|--------|
| **Cosmos DB** | BD documentaire multi-tenant | Partitioning: `tenantId` → `userId` |
| **Container Apps** | Déploiement microservices | Auto-scaling, multi-région prêt |
| **Key Vault** | Gestion des secrets | Rotation automatique |
| **Azure Blob** | Stockage fichiers | CDN intégré |
| **Service Bus** | Messaging asynchrone | Queues et Topics |
| **App Insights** | Monitoring | Traces distribuées |
| **Azure Functions** | Tâches batch | Consumption plan |

## Patterns architecturaux

### Multi-tenancy
```
Données isolées par tenantId (agencyId)
Partition key: /tenantId/userId
→ Chaque requête filtrée automatiquement
→ Isolation sécurité garantie
```

### Event-Driven
- **Service Bus** pour découpler services
- Notifications push via **Firebase Cloud Messaging**
- Real-time updates via **SignalR Hubs**

### CQRS-like Separation
- **Lecture** : Optimisée pour queries fréquentes
- **Écriture** : Transactions ACID via Cosmos DB
- **Reporting** : Snapshots async via Functions

### JWT Authentication
```
Token émis par Firebase
Validé par chaque API
Refresh automatique client-side
```

## Flux données critiques

### 1. Création de propriété (Kayon.Api → Cosmos DB)
```
POST /properties
├─ Validation JWT
├─ Check agencyId permissions
├─ Validate données immobilières
├─ Write to Cosmos DB (tenantId partition)
├─ Publier événement PropertyCreated
└─ Notification real-time aux agents
```

### 2. Partage social (Web → SocialService → Service Bus)
```
POST /social/share
├─ Generate OG meta
├─ Store metadata Blob
├─ Publier sur réseaux (async)
├─ Queue pour analytics
└─ Real-time analytics updates
```

### 3. Facturation batch (Functions → Billing.Api)
```
Timer trigger (quotidien)
├─ Lire transactions Cosmos DB
├─ Calculer commissions
├─ Générer factures
├─ Envoyer notifications
└─ Archive reporting
```

## Scaling & Performance

### Horizontal Scaling
- **Container Apps** : Auto-scaling basé CPU/mémoire
- **Cosmos DB** : RU élastiques, partitioning multi-niveaux
- **Service Bus** : Queues distribuées

### Optimisations actuelles
- Requêtes indexées par tenantId (accès O(1))
- Compression documents Cosmos DB
- CDN sur Blob Storage
- Rate limiting par tenant (éviter abuse)

### À améliorer
- Caching Redis pour listings fréquentes
- Materialized views pour reports complexes
- Batch APIs pour opérations bulk

## Déploiement

| Env | Infrastructure | Base de données | Secrets |
|-----|----------------|-----------------|---------|
| **Local** | Docker Compose | MongoDB / Cosmos Emulator | .env.local |
| **Staging** | Container Apps | Cosmos DB (dev) | Key Vault |
| **Production** | Container Apps (multi-région) | Cosmos DB (prod) | Key Vault (centralisé) |

## Stack décisions clés

### Contrainte de coût Azure
L'architecture du projet a été volontairement dimensionnée pour rester exploitable sur Azure avec un cout minimal. Le choix de services managés, de composants modulaires et d'un déploiement progressif permet de valider une plateforme réaliste sans surdimensionner l'infrastructure.

### ✅ Pourquoi .NET?
- Type-safe (C#)
- Performance haute (benchmarks Techempower top 10)
- Écosystème enterprise complet
- Azure intégration native

### ✅ Pourquoi Cosmos DB?
- Multi-tenant patterns built-in
- Scalabilité garantie
- Replication multi-région
- TTL/archiving automatique

### ✅ Pourquoi Flutter?
- Code-sharing iOS/Android/Web
- Hot reload (dev velocity)
- Performance native
- Riverpod state management (reactive)

### ✅ Pourquoi Vue.js?
- Bundle size réduit
- Apprentissage doux
- Perf décente pour UX admin
- SSG possible (Nuxt)

## Sécurité

### Authentification
- Firebase Auth (SAML/OAuth)
- JWT issuing par Kayon.Api
- Refresh tokens (7 jours)

### Autorisation
- Role-based (Admin, Agent, User)
- Tenant isolation (tenantId check)
- Rate limiting (429 on abuse)

### Chiffrement
- TLS in-transit (Azure enforced)
- Key Vault for secrets
- Data at-rest (Cosmos DB encryption)

### Audit
- App Insights logging
- User action tracking
- Compliance RGPD ready

## Limites et compromis

| Limitation | Raison | Mitigation |
|-----------|--------|-----------|
| Cosmos DB coûteux | Garantir perf multi-tenant | Provisioning optimisé par tier |
| 2 MB doc limit | Design constraint | Blob storage pour médias |
| SignalR scaling | Requires sticky sessions | Service Bus fallback |
| Firebase vendor lock | Proprietary Google | Bearer token abstraction |

## Roadmap future

- [ ] Redis caching layer
- [ ] Elastic Search pour full-text search
- [ ] Event sourcing pour audit trail
- [ ] GraphQL gateway (au lieu REST)
- [ ] Kotlin backend service (expérimental)
- [ ] Web components micro-frontends
