# 🚀 Kayon.Documents.Api - Guide de démarrage rapide

## ✅ Checklist avant démarrage

### Prérequis
- [ ] .NET 9 SDK installé
- [ ] MongoDB disponible (local ou Docker)
- [ ] wkhtmltopdf disponible (inclus dans Docker)

### Configuration initiale

#### 1. Restaurer les dépendances

```bash
# Depuis Kayon.Backend/Kayon.Documents.Api
dotnet restore
```

#### 2. Configuration des appsettings

**Développement local:**
- Ficher `appsettings.Development.json` est prêt avec defaults
- MongoDB: `mongodb://localhost:27017`
- wkhtmltopdf: inclus dans Docker, binaire local requis si hors Docker
- Storage: Local (folder `documents`)

**À personnaliser dans appsettings.json:**
```json
"JwtSettings": {
  "SecretKey": "VOTRE_CLÉ_SECRÈTE", // IMPORTANT: Générer une vraie clé
  "Issuer": "Kayon.Api",
  "Audience": "Kayon.Mobile"
}
```

## 🏃 Démarrage

### Mode Local (Visual Studio ou CLI)

```bash
# Depuis Kayon.Backend/Kayon.Documents.Api
dotnet run

# Ou avec hot reload
dotnet watch run
```

L'API démarre sur: **https://localhost:7263** (HTTPS) ou **http://localhost:5000** (HTTP)

Swagger disponible sur: **https://localhost:7263/swagger**

### Mode Docker

```bash
# Depuis Kayon.Backend
docker-compose up --build kayon-documents

# Ou complet (avec MongoDB, RabbitMQ, etc.)
docker-compose up --build
```

L'API démarre sur: **http://localhost:8083**

Mongo Express sur: **http://localhost:8082**

## 🧪 Test rapide

### 1. Générer un JWT token

D'abord, récupérez un token depuis Kayon.Api:

```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@kayon.com",
    "password": "Admin123!"
  }'
```

Copiez le `accessToken` de la réponse.

### 2. Lister les templates

```bash
curl -X GET http://localhost:5000/api/documents/templates \
  -H "Authorization: Bearer YOUR_TOKEN"
```

En Docker, remplacer `http://localhost:5000` par `http://localhost:8083`.

### 3. Générer un document test

```bash
curl -X POST http://localhost:5000/api/documents/generate \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "templateId": "YOUR_TEMPLATE_ID",
    "data": {
      "property": {
        "title": "Studio 75001",
        "price": 150000,
        "area": 28
      },
      "owner": {
        "name": "Jean Dupont",
        "email": "jean@example.com"
      }
    }
  }'
```

## 📊 Vérification santé

**API:**
```bash
curl http://localhost:5000/health
```

**MongoDB:**
```bash
# Depuis Mongo Express: http://localhost:8082
# Utilisateur: kayon
# Mot de passe: kayon
```

## 🐛 Troubleshooting

### "wkhtmltopdf not found"
```bash
# Vérifier wkhtmltopdf
wkhtmltopdf --version

# Installer wkhtmltopdf si absent
# https://wkhtmltopdf.org/downloads.html
```

### "MongoDB connection failed"
```bash
# Vérifier MongoDB est démarré
# Mode local:  mongod
# Mode Docker: docker-compose up mongo
```

### "HTML validation failed"
Vérifier que le template HTML ne contient pas de scripts/iframes et respecte la limite de taille.

## 📝 Structure du projet

```
Kayon.Documents.Api/
├── Controllers/          # REST endpoints
│   └── DocumentsController.cs
├── Services/            # Business logic
│   ├── DocumentTemplateService.cs
│   ├── DocumentGenerationService.cs
│   ├── HtmlTemplateService.cs
│   ├── HtmlValidationService.cs
│   ├── PdfConverterService.cs
│   ├── FileStorageService.cs
│   ├── BlobStorageService.cs
│   └── LocalBlobStorageService.cs
├── Models/              # MongoDB documents
│   ├── DocumentTemplate.cs
│   └── GeneratedDocument.cs
├── DTOs/                # API contracts
│   ├── DocumentTemplateDto.cs
│   ├── GenerateDocumentRequest.cs
│   ├── GenerateDocumentResponse.cs
│   └── ApiResponse.cs
├── Configurations/      # Settings
├── Validators/          # FluentValidation
├── Program.cs          # DI + middleware
├── appsettings.json
└── Dockerfile
```

## 🔐 Sécurité

### À FAIRE AVANT PRODUCTION

1. **JWT Secret Key**
   - [ ] Générer une clé forte (256 bits min)
   - [ ] Stocker dans variable d'environnement

2. **MongoDB**
   - [ ] Activer authentification (username/password)
   - [ ] Activer SSL/TLS
   - [ ] Restreindre accès IP

3. **Stockage**
   - [ ] Utiliser Azure Blob Storage (production)
   - [ ] Configurer CORS correctement
   - [ ] Implémenter signed URLs pour downloads

4. **Rate Limiting**
   - [ ] Ajouter middleware rate limiting
   - [ ] Limiter /generate endpoint

## 📚 Ressources

- [Documentation complète](./README.md)
- [Architecture Documents](../ARCHITECTURE.md)
- [Intégration API](../INTEGRATION.md)
- [Sécurité](../SECURITY.md)

## 💡 Prochaines étapes

1. **Upload de templates**
  - Utiliser POST /api/documents/templates/upload (multipart/form-data)
  - Valider templates HTML
  - Extraire les variables Scriban

2. **UI Back-office**
   - Créer interface de gestion des templates
   - Preview/test avant génération

3. **Monitoring**
   - Ajouter OpenTelemetry
   - Logs structurés
   - Métriques Prometheus

4. **Optimisations**
   - Cache Redis pour templates
   - Queue asynchrone (RabbitMQ)
   - Thumbnails des PDFs

## 🆘 Support

Pour questions/bugs:
1. Vérifier les logs: `dotnet run` affiche les erreurs
2. Consulter Swagger: `/swagger`
3. Vérifier MongoDB Express: `http://localhost:8082`
4. Lire les commentaires du code

---

**Bon développement! 🎉**
