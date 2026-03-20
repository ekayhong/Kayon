# Kayon Backend - Architecture Microservices .NET 9

Backend .NET 9 pour l'application mobile Kayon de gestion immobilière avec architecture microservices.

## 🏗️ Architecture Microservices

### Stack Technique
- **.NET 9** - Framework web moderne et performant
- **MongoDB** - Base de données NoSQL (3 bases séparées)
- **JWT** - Authentification sécurisée (partagée entre APIs)
- **RabbitMQ** - Message broker pour événements
- **Firebase** - Cloud Messaging v1 pour push notifications
- **Stripe** - Paiements et abonnements
- **SignalR** - Notifications temps réel
- **AutoMapper** - Mapping DTO ↔ Models
- **FluentValidation** - Validation des données
- **BCrypt** - Hachage sécurisé des mots de passe

### Structure du Projet
```
Kayon.Backend/
├── Kayon.Api/              # API principale (users, agencies, properties, notifications)
│   ├── Controllers/        # Contrôleurs API REST
│   ├── Services/          # Logique métier et accès données
│   ├── Models/            # Modèles MongoDB
│   ├── DTOs/              # Data Transfer Objects
│   ├── Hubs/              # SignalR Hubs
│   ├── Configurations/    # Configuration MongoDB, JWT, Firebase
│   ├── Validators/        # Validateurs FluentValidation
│   └── Program.cs         # Point d'entrée et configuration
├── Kayon.Billing.Api/      # API billing (donations, plans, Stripe)
│   ├── Controllers/        # Endpoints billing
│   ├── Services/          # Stripe, RabbitMQ, Notifications
│   ├── Models/            # Modèles billing
│   └── Program.cs
├── Kayon.Documents.Api/    # API documents (templates, génération PDF)
│   ├── Controllers/        # Endpoints documents
│   ├── Services/          # DocxTemplater, LibreOffice
│   ├── Models/            # Modèles documents
│   └── Program.cs
└── docker-compose.yml      # Orchestration services
```

## 🗄️ Bases de Données MongoDB

Kayon utilise **3 bases MongoDB séparées** pour une meilleure séparation des responsabilités :

### 1. kayon_db (Kayon.Api)
**Collections** :
- **users** - Utilisateurs (Admin, Agent, Assistant)
- **agencies** - Agences immobilières
- **properties** - Propriétés immobilières
- **contacts** - Contacts clients
- **useragencies** - Associations user-agency
- **notifications** - Notifications utilisateurs
- **notification_devices** - Tokens FCM pour push
- **migrationhistory** - Historique migrations

### 2. kayon_billing_db (Kayon.Billing.Api)
**Collections** :
- **donation_plans** - Plans d'abonnement (Free, Basic, Premium)
- **donation_subscriptions** - Abonnements actifs
- **donations** - Historique donations
- **customers** - Clients Stripe
- **entitlements** - Droits par plan

### 3. kayon_documents_db (Kayon.Documents.Api)
**Collections** :
- **document_templates** - Templates de documents
- **generated_documents** - Documents générés (historique)

### Configuration MongoDB

#### appsettings.json (chaque API)
```json
{
  "MongoDbSettings": {
    "ConnectionString": "mongodb://localhost:27017",
    "DatabaseName": "kayon_db"  // ou kayon_billing_db, kayon_documents_db
  }
}
```

## 🐳 Docker - Démarrage Rapide

### Prérequis
- Docker Desktop installé
- Docker Compose

### Démarrage en 1 commande
```bash
# Windows PowerShell
.\start.ps1

# Linux/macOS
./start.sh

# Ou manuellement
docker-compose up --build -d
```

### Services Disponibles
- **Kayon.Api**: http://localhost:8080
- **Kayon.Billing.Api**: http://localhost:8081
- **Kayon.Documents.Api**: http://localhost:8082
- **Swagger Kayon.Api**: http://localhost:8080/swagger
- **Swagger Billing**: http://localhost:8081/swagger
- **Swagger Documents**: http://localhost:8082/swagger
- **MongoDB**: mongodb://localhost:27017
- **Mongo Express**: http://localhost:8082 (kayon / kayon)
- **RabbitMQ UI**: http://localhost:15672 (admin: kayon / kayon)

### Comptes de Test
- **admin@kayon.com** / Admin123!
- **commercial@kayon.com** / Admin123!
- **secretaire@kayon.com** / Admin123!

### Test Rapide
```bash
# Test de connexion
curl -X POST http://localhost:8080/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"admin@kayon.com","password":"Admin123!"}'
```

### Arrêter les Services
```bash
docker-compose down
```

## 📡 API Endpoints

### Kayon.Api (Port 8080)

#### Authentification
```http
POST /api/auth/register          # Inscription
POST /api/auth/login             # Connexion (JWT)
POST /api/auth/refresh           # Refresh token
POST /api/auth/logout            # Déconnexion
GET  /api/auth/me               # Profil utilisateur
```

#### Utilisateurs
```http
GET    /api/users            # Liste utilisateurs
POST   /api/users            # Créer utilisateur
GET    /api/users/{id}       # Détails utilisateur
PUT    /api/users/{id}       # Modifier utilisateur
DELETE /api/users/{id}       # Supprimer utilisateur
```

#### Agences
```http
GET    /api/agencies                 # Liste paginée + recherche
GET    /api/agencies/{id}            # Détails
GET    /api/agencies/{id}/users      # Utilisateurs d'une agence
POST   /api/agencies                 # Création
POST   /api/agencies/{agencyId}/users # Créer un user dans une agence
PUT    /api/agencies/{id}            # Modification
DELETE /api/agencies/{id}            # Suppression
```

#### Propriétés
```http
GET    /api/properties       # Liste propriétés
POST   /api/properties       # Créer propriété
GET    /api/properties/{id}  # Détails propriété
PUT    /api/properties/{id}  # Modifier propriété
DELETE /api/properties/{id}  # Supprimer propriété
```

#### Contacts
```http
GET    /api/contacts         # Liste contacts
POST   /api/contacts         # Créer contact
GET    /api/contacts/{id}    # Détails contact
PUT    /api/contacts/{id}    # Modifier contact
DELETE /api/contacts/{id}    # Supprimer contact
```

#### Notifications
```http
GET    /api/notifications                   # Liste (paginée)
GET    /api/notifications/unread-count      # Compteur non lus
POST   /api/notifications                   # Créer notification
POST   /api/notifications/{id}/read         # Marquer lu
POST   /api/notifications/read-all          # Tout marquer lu
POST   /api/notifications/devices           # Enregistrer device FCM
DELETE /api/notifications/devices?token=... # Supprimer device
POST   /api/notifications/internal/by-email # Interne par email
POST   /api/notifications/internal/by-user-id # Interne par userId
POST   /api/notifications/push/test         # Push test
```

#### Médias
```http
GET    /api/media?propertyId={propertyId}   # Liste médias d'un bien
POST   /api/media                          # Upload (multipart/form-data)
DELETE /api/media/{mediaId}?propertyId={propertyId}
PUT    /api/media/reorder                  # Réordonner les médias
```

### Kayon.Billing.Api (Port 8081)

#### Plans
```http
GET    /api/donation/plans            # Liste plans actifs
GET    /api/donation/plans/{id}       # Détails plan
POST   /api/donation/plans            # Créer plan (admin)
PUT    /api/donation/plans/{id}       # Modifier plan
DELETE /api/donation/plans/{id}       # Supprimer plan
```

#### Abonnements
```http
GET    /api/donation/subscriptions                      # Liste abonnements
GET    /api/donation/subscriptions/{id}                 # Détails
GET    /api/donation/subscriptions/by-customer/{id}     # Par client
POST   /api/donation/subscriptions                      # Créer abonnement
PUT    /api/donation/subscriptions/{id}                 # Modifier
DELETE /api/donation/subscriptions/{id}                 # Annuler
```

#### Donations
```http
POST   /api/donation/donations/intent              # Créer PaymentIntent
POST   /api/donation/donations/subscription-intent # Créer abonnement
POST   /api/donation/donations/checkout            # Créer Checkout Session
GET    /api/donation/donations/{id}                # Détails donation
```

#### Webhooks
```http
POST   /api/donation/webhooks/stripe    # Webhook Stripe
```

### Kayon.Documents.Api (Port 8082)

#### Templates
```http
GET    /api/documents/templates         # Liste templates
GET    /api/documents/templates/{id}    # Détails template
POST   /api/documents/templates         # Créer template
PUT    /api/documents/templates/{id}    # Modifier template
DELETE /api/documents/templates/{id}    # Supprimer template
```

#### Génération
```http
POST   /api/documents/generate          # Générer document PDF
GET    /api/documents/download/{id}     # Télécharger document
GET    /api/documents/history           # Historique générations
```

## 🔄 Flux d'Intégration

### Flux Notifications

```
1. Événement métier (ex: nouveau bien créé)
   ↓
2. NotificationService.CreateNotificationAsync()
   ↓
3. Sauvegarde MongoDB (notifications collection)
   ↓
4. SignalR Hub → Broadcast temps réel
   ↓
5. FirebaseMessagingService → Push FCM v1
   ↓
6. Mobile App reçoit notification
```

### Flux Billing avec Notifications

```
1. User crée donation via mobile
   ↓
2. Kayon.Billing.Api → Stripe PaymentIntent
   ↓
3. Stripe webhook → billing.donation.succeeded
   ↓
4. RabbitMQ Publisher → Exchange "billing"
   ↓
5. Kayon.Api Consumer → Reçoit événement
   ↓
6. NotificationService → Crée notification
   ↓
7. SignalR + FCM → Notifie utilisateur
```

### Flux Génération Document

```
1. User sélectionne template + données
   ↓
2. Mobile → POST /api/documents/generate
   ↓
3. Kayon.Documents.Api valide JWT
   ↓
4. DocxTemplater remplace variables
   ↓
5. LibreOffice convertit DOCX → PDF
   ↓
6. Stockage PDF + retour URL
   ↓
7. Mobile télécharge/affiche PDF
```

## 🔐 Authentification JWT

### Fonctionnement
1. **Login** → Kayon.Api vérifie email/password → Retourne JWT + Refresh Token
2. **Requêtes** → Client envoie JWT dans header `Authorization: Bearer <token>`
3. **Toutes les APIs** → Valident le même JWT (secret partagé)
4. **Expiration** → Client utilise Refresh Token pour renouveler JWT
5. **Logout** → Kayon.Api révoque le Refresh Token

### Configuration JWT (identique dans toutes les APIs)
```json
{
  "JwtSettings": {
    "SecretKey": "MÊME_CLÉ_PARTOUT",
    "Issuer": "Kayon.Api",
    "Audience": "Kayon.Mobile",
    "ExpirationInMinutes": 60,
    "RefreshTokenExpirationInDays": 7
  }
}
```

### Exemple d'utilisation (Flutter)
```dart
// Connexion
final response = await http.post(
  Uri.parse('$baseUrl/api/auth/login'),
  headers: {'Content-Type': 'application/json'},
  body: jsonEncode({
    'email': 'admin@kayon.com',
    'password': 'password'
  }),
);

// Utilisation du token
final token = jsonDecode(response.body)['data']['accessToken'];
final protectedResponse = await http.get(
  Uri.parse('$baseUrl/api/auth/me'),
  headers: {'Authorization': 'Bearer $token'},
);
```

## 🏗️ Services et Architecture

### Kayon.Api - Services Clés

#### NotificationService
- Création notifications
- Envoi push FCM v1
- Gestion devices
- Marquer lu/non lu

#### SignalRNotificationHub
- Connexions temps réel
- Broadcast notifications
- Gestion groupes (par userId)

#### RabbitMqConsumerService
- Consommation événements billing
- Création notifications automatiques
- Gestion retry et dead-letter

#### FirebaseMessagingService
- Envoi push notifications FCM v1
- Support Android/iOS/Web
- Gestion tokens devices

### Kayon.Billing.Api - Services Clés

#### StripeService
- Intégration Stripe API
- PaymentIntents, Checkout Sessions
- Gestion webhooks

#### DonationService
- Gestion donations
- Historique paiements
- Statuts (pending, succeeded, failed)

#### SubscriptionService
- Gestion abonnements
- Plans (Free, Basic, Premium)
- Renouvellements automatiques

#### RabbitMqPublisherService
- Publication événements billing
- Exchange "billing" (topic)
- Routing keys: billing.donation.*

#### NotificationApiService
- Appels API Kayon.Api
- Création notifications via API interne
- Authentification par clé API

### Kayon.Documents.Api - Services Clés

#### DocumentTemplateService
- CRUD templates
- Validation variables
- Isolation par agencyId

#### DocumentGenerationService
- Génération documents
- Orchestration DocxTemplater + LibreOffice
- Stockage PDF

#### DocxTemplaterService
- Remplacement variables dans DOCX
- Support variables simples et complexes
- Validation données

#### LibreOfficeService
- Conversion DOCX → PDF
- Gestion processus LibreOffice
- Timeout et retry

## 🔧 Configuration

### Variables d'Environnement

#### Kayon.Api
```bash
MongoDbSettings__ConnectionString=mongodb://localhost:27017
MongoDbSettings__DatabaseName=kayon_db
JwtSettings__SecretKey=SHARED_SECRET_KEY
JwtSettings__Issuer=Kayon.Api
JwtSettings__Audience=Kayon.Mobile
FirebaseSettings__ProjectId=kayon-536a2
FirebaseSettings__ServiceAccountJson={...}
RabbitMqSettings__Host=localhost
RabbitMqSettings__Username=kayon
RabbitMqSettings__Password=kayon
InternalApiKey=INTERNAL_API_KEY
```

#### Kayon.Billing.Api
```bash
MongoDbSettings__ConnectionString=mongodb://localhost:27017
MongoDbSettings__DatabaseName=kayon_billing_db
JwtSettings__SecretKey=SHARED_SECRET_KEY
StripeSettings__ApiKey=sk_test_...
StripeSettings__WebhookSecret=whsec_...
RabbitMqSettings__Host=localhost
NotificationSettings__ApiBaseUrl=http://localhost:8080
NotificationSettings__ApiKey=INTERNAL_API_KEY
```

#### Kayon.Documents.Api
```bash
MongoDbSettings__ConnectionString=mongodb://localhost:27017
MongoDbSettings__DatabaseName=kayon_documents_db
JwtSettings__SecretKey=SHARED_SECRET_KEY
LibreOfficeSettings__ExecutablePath=/usr/bin/libreoffice
StorageSettings__OutputPath=./generated_documents
```

## 🚀 Déploiement

### Docker Compose (Recommandé)
```bash
# Démarrer tous les services
docker-compose up -d --build

# Voir les logs
docker-compose logs -f

# Arrêter
docker-compose down
```

### Kubernetes
```bash
# Déployer sur Kind (local)
cd k8s
./deploy-kind.ps1

# Ou sur cluster K8s
kubectl apply -f k8s/
```

## 🧪 Tests et Validation

### Tester avec Swagger
1. Démarrer l'API : `dotnet run`
2. Ouvrir : `https://localhost:7000/swagger`
3. Tester l'endpoint `/api/auth/login`

### Données de Test
```json
{
  "email": "admin@kayon.com",
  "password": "Admin123!"
}
```

## 📚 Ressources

- [Documentation MongoDB](https://docs.mongodb.com/)
- [MongoDB Driver .NET](https://docs.mongodb.com/drivers/csharp/)
- [Stripe .NET SDK](https://stripe.com/docs/api?lang=dotnet)
- [Firebase Admin SDK](https://firebase.google.com/docs/admin/setup)
- [RabbitMQ .NET Client](https://www.rabbitmq.com/dotnet.html)
- [SignalR Documentation](https://docs.microsoft.com/aspnet/core/signalr)

## 🔄 Prochaines Étapes

1. **Monitoring** : Application Insights / Prometheus
2. **Logging** : Serilog avec ELK Stack
3. **Rate Limiting** : AspNetCoreRateLimit
4. **Health Checks** : Endpoints /health
5. **Tests** : Tests d'intégration E2E
6. **CI/CD** : GitHub Actions
7. **Cache** : Redis pour performance
8. **API Gateway** : Ocelot ou YARP

L'architecture microservices est prête pour une montée en charge et l'ajout de nouvelles fonctionnalités ! 🎉
