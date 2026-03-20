# Kayon.Documents.Api

Service de génération de documents pour la plateforme Kayon.

**Responsabilités:**
- Gestion des templates HTML personnalisés par agence
- Génération de documents PDF à partir de templates HTML + données
- Stockage des templates HTML dans Azure Blob Storage
- Audit des documents générés

## Architecture

```
Workflow de génération:
1. Client → API: Upload template HTML
2. API → Validation: Vérifie sécurité HTML (pas de JS/iframes)
3. API → Azure Blob: Stocke template HTML
4. API → MongoDB: Crée métadonnées template

Génération:
1. Client → API: Requête de génération avec template ID + données
2. API → MongoDB: Récupère métadonnées template
3. API → Azure Blob: Télécharge template HTML
4. API → Scriban: Rend template avec données ({{variable}} → valeurs)
5. API → DinkToPdf: Convertit HTML rendu en PDF
6. API → Storage: Stocke le PDF
7. API → MongoDB: Crée enregistrement du document généré
8. API → Client: Retourne URL du PDF
```

## Stack

- **.NET 9**
- **MongoDB (Azure Cosmos DB)**: Stockage des métadonnées templates et documents générés
- **Azure Blob Storage**: Stockage des fichiers HTML templates
- **Scriban**: Moteur de templating ({{variable}} syntax)
- **DinkToPdf (wkhtmltopdf)**: Conversion HTML → PDF
- **HtmlAgilityPack**: Validation HTML
- **FluentValidation**: Validation des requêtes

## Installation

### Prérequis

- .NET 9 SDK
- MongoDB ou Azure Cosmos DB
- wkhtmltopdf (inclus dans Docker)

### Configuration locale

```bash
# Windows PowerShell
cd Kayon.Backend/Kayon.Documents.Api

# Restaurer les packages NuGet
dotnet restore

# Installer wkhtmltopdf (Windows)
# Télécharger depuis: https://wkhtmltopdf.org/downloads.html
# Ou utiliser Chocolatey:
choco install wkhtmltopdf

# Démarrer l'API
dotnet run
```

### Configuration Docker

```bash
# Du répertoire Kayon.Backend
docker-compose up --build kayon-documents
```

## Endpoints API

### Templates

```http
# Lister les templates de l'agence
GET /api/documents/templates
Authorization: Bearer <jwt_token>

# Récupérer un template spécifique
GET /api/documents/templates/{id}
Authorization: Bearer <jwt_token>

# Upload un nouveau template HTML
POST /api/documents/templates/upload
Authorization: Bearer <jwt_token>
Content-Type: multipart/form-data

Form Data:
- name: "Affiche Vitrine Moderne"
- description: "Template pour affiches immobilières"
- type: "poster"
- htmlFile: <file.html>

Response:
{
  "templateId": "507f1f77bcf86cd799439011",
  "name": "Affiche Vitrine Moderne",
  "htmlUrl": "https://kayonstorage.blob.core.windows.net/templates/...",
  "detectedVariables": ["property.title", "property.price", "agency.name"],
  "validationWarnings": [],
  "fileSizeBytes": 12543
}

# Supprimer un template (soft delete)
DELETE /api/documents/templates/{id}
Authorization: Bearer <jwt_token>
```

### Documents générés

```http
# Générer un document
POST /api/documents/generate
Authorization: Bearer <jwt_token>
Content-Type: application/json

{
  "templateId": "507f1f77bcf86cd799439011",
  "propertyId": "507f1f77bcf86cd799439012",
  "ownerId": "507f1f77bcf86cd799439013",
  "data": {
    "property": {
      "title": "Studio 75001",
      "price": 150000,
      "area": 28
    },
    "owner": {
      "name": "Jean Dupont",
      "email": "jean@example.com"
    },
    "agency": {
      "name": "Kayon Immobilier",
      "logo": "https://..."
    }
  },
  "outputFileName": "Document_Studio_75001"
}

# Lister les documents générés
GET /api/documents/generated
Authorization: Bearer <jwt_token>

# Télécharger un document
GET /api/documents/download/{documentId}

# Récupérer les infos d'un document généré
GET /api/documents/generated/{id}
Authorization: Bearer <jwt_token>
```

### Santé

```http
GET /health
```

## Exemple d'utilisation

### 1. Créer un template HTML

L'agence crée un fichier HTML avec les variables Scriban:
```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <style>
        body { font-family: Arial; padding: 20px; }
        .header { background: #003366; color: white; padding: 15px; }
        .price { font-size: 24px; color: #00CC66; font-weight: bold; }
    </style>
</head>
<body>
    <div class="header">
        <h1>{{ agency.name }}</h1>
    </div>
    
    <h2>{{ property.title }}</h2>
    <p class="price">{{ property.price }} EUR</p>
    <p>Surface: {{ property.area }} m²</p>
    <p>Description: {{ property.description }}</p>
    
    <hr>
    <p><strong>Contact:</strong> {{ owner.name }}</p>
    <p>Email: {{ owner.email }}</p>
</body>
</html>
Téléphone: {{owner.phone}}

Agence: {{agency.name}}
Email: {{agency.email}}
Téléphone: {{agency.phone}}
```

### 2. Upload du template HTML

L'agence exporte le fichier HTML (via GrapesJS ou autre) et le télécharge:

```bash
curl -X POST http://localhost:8083/api/documents/templates/upload \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -F "name=Affiche Vitrine Moderne" \
  -F "description=Template pour affiches immobilières" \
  -F "type=poster" \
  -F "htmlFile=@template.html"
```

**Réponse:**
```json
{
  "success": true,
  "message": "Template uploaded successfully",
  "data": {
    "templateId": "507f1f77bcf86cd799439011",
    "name": "Affiche Vitrine Moderne",
    "htmlUrl": "https://kayonstorage.blob.core.windows.net/templates/agency-123/uuid.html",
    "detectedVariables": ["property.title", "property.price", "property.area", "property.description", "owner.name", "owner.email", "agency.name"],
    "validationWarnings": [],
    "fileSizeBytes": 1247
  }
}
```

### 3. Générer un document

```bash
curl -X POST http://localhost:8083/api/documents/generate \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "templateId": "507f1f77bcf86cd799439011",
    "propertyId": "property-456",
    "data": {
      "property": {
        "title": "Studio 75001",
        "price": 150000,
        "area": 28,
        "description": "Beau studio lumineux avec vue"
      },
      "owner": {
        "name": "Jean Dupont",
        "email": "jean@dupont.fr"
      },
      "agency": {
        "name": "Kayon Immobilier"
      }
    }
  }'
```

**Réponse:**
```json
{
  "success": true,
  "message": "Document generated successfully",
  "data": {
    "documentId": "doc-789",
    "status": "success",
    "fileUrl": "http://localhost:8083/documents/agency-123/Studio_75001_20250211_120000.pdf",
    "fileName": "Studio_75001_20250211_120000.pdf",
    "fileSize": 245000
  }
}
```

### 4. Télécharger le document

```bash
curl -X GET http://localhost:8083/api/documents/download/doc-789 \
  -o document.pdf
```

## Configuration

### appsettings.json

```json
{
  "MongoDbSettings": {
    "ConnectionString": "mongodb://localhost:27017",
    "DatabaseName": "kayon_documents_db"
  },
  "StorageSettings": {
    "Provider": "Local",
    "LocalRootPath": "documents",
    "PublicBaseUrl": "http://localhost:8083/documents",
    "AzureBlobConnectionString": "",
    "AzureContainer": "document-templates"
  }
}
```

### Variables d'environnement (Production Azure)

```bash
MongoDbSettings__ConnectionString=mongodb+srv://user:pass@cluster.mongodb.net/kayon_documents_db
JwtSettings__SecretKey=YOUR_SECRET_KEY
StorageSettings__Provider=Local
StorageSettings__LocalRootPath=/app/documents
StorageSettings__AzureBlobConnectionString=DefaultEndpointsProtocol=https;...
StorageSettings__AzureContainer=document-templates
```

## Sécurité

- ✅ Authentification JWT Bearer
- ✅ Multitenancy (isolation par agencyId)
- ✅ Validation HTML stricte (pas de JS/iframes)
- ✅ Soft-delete des templates (isActive flag)
- ✅ Audit des documents générés (createdBy, timestamps)
- ✅ Extraction automatique des variables
- ✅ Nettoyage des fichiers temporaires
- ✅ Validation des données avec FluentValidation

## HTML Template Guidelines

### Variables autorisées

Format: `{{ variable.name }}`

**Recommended naming:**
```
property.title          # Titre du bien
property.price          # Prix
property.area           # Surface m²
property.description    # Description
property.location       # Localisation
property.features       # Caractéristiques
property.medias         # 🖼️ Liste des photos (voir PHOTOS_TEMPLATES_GUIDE.md)

owner.name              # Nom propriétaire
owner.email             # Email
owner.phone             # Téléphone

agency.name             # Nom agence
agency.email            # Email agence
agency.phone            # Téléphone agence
agency.logo             # URL du logo
```

**Propriétés des photos (property.medias):**
```
photo.id                # Identifiant unique
photo.url               # URL complète de l'image
photo.type              # Type: "photo" ou "video"
photo.description       # Description optionnelle
photo.order             # Ordre d'affichage (0 = première)
```

### Limitations de sécurité

**Interdits:**
- `<script>` tags
- `<iframe>` tags
- Event handlers: `onclick`, `onerror`, `onload`, etc.
- `javascript:` protocol

**Autorisés:**
- Tous les tags HTML standards
- CSS styling
- Images (via `<img src="...">`)
- Liens (`<a href="...">`)

### De bonnes pratiques

```html
<!-- ✅ OK: Variables simples -->
<h1>{{ property.title }}</h1>
<p>Prix: {{ property.price }} EUR</p>

<!-- ✅ OK: CSS styling -->
<style>
  .price { font-size: 24px; color: green; font-weight: bold; }
</style>

<!-- ✅ OK: Images -->
<img src="{{ agency.logo }}" alt="Logo" style="max-width: 200px;">

<!-- ❌ INTERDIT: JavaScript -->
<button onclick="alert('test')">Click</button>

<!-- ❌ INTERDIT: Scripts -->
<script>console.log('test');</script>

<!-- ❌ INTERDIT: Iframes -->
<iframe src="..."></iframe>
```

## Troubleshooting

### "Failed to convert HTML to PDF"

Vérifiez:
1. wkhtmltopdf est installé: `wkhtmltopdf --version`
2. HTML est valide (pas d'erreurs de validation)
3. Toutes les images utilisent des URLs absolues

### "HTML validation failed"

Le fichier HTML contient:
- Des tags interdits (`<script>`, `<iframe>`, etc.)
- Des event handlers JavaScript
- Du javascript: protocol

Corrigez le HTML et réessayez.

### "DinkToPdf library not found"

Docker: Assurez-vous que `libwkhtmltox.so` est dans le PATH
Local: Installez wkhtmltopdf depuis https://wkhtmltopdf.org/

### "Template file not found"

Vérifiez que le fichier template est stocké au bon endroit:
- Local: `documents` folder relatif
- Azure Blob: Container `kayon-documents`

## 📸 Support des Photos dans les Templates

✅ **Désormais disponible!** Les templates supportent l'affichage des photos via les boucles Scriban.

### Exemple rapide

```html
<!-- Afficher la photo principale -->
{{ if property.medias && property.medias.size > 0 }}
  <img src="{{ property.medias[0].url }}" alt="{{ property.title }}">
{{ end }}

<!-- Galerie de toutes les photos -->
<div class="photo-grid">
  {{ for photo in property.medias }}
    <img src="{{ photo.url }}" alt="{{ photo.description }}">
  {{ end }}
</div>
```

### Ressources

- 📖 **[Guide complet: PHOTOS_TEMPLATES_GUIDE.md](./PHOTOS_TEMPLATES_GUIDE.md)** - Documentation détaillée avec exemples
- 🎨 **[Template d'exemple: Templates/example-with-photos.html](./Templates/example-with-photos.html)** - Template HTML complet fonctionnel

Le guide contient:
- Syntaxe Scriban (boucles, conditions, filtres)
- Exemples de galeries photos
- Layouts responsive
- Gestion des cas limites
- Structure de données complète

## Améliorations futures

- [x] Support des images dans templates
- [x] Support des boucles (listes de propriétés, photos)
- [ ] Cache distribué (Redis) pour templates
- [ ] Upload async avec job queue
- [ ] Webhook notifications après génération
- [ ] Support DOCX directement (sans conversion PDF)
- [ ] Signatures numériques et certification
- [ ] Export CSV des documents générés
- [ ] Versioning des templates
- [ ] Rollback de versions de template

## Documentation supplémentaire

- [Guide des Photos dans les Templates](./PHOTOS_TEMPLATES_GUIDE.md) ✨
- [Architecture Documents](../ARCHITECTURE.md)
- [Configuration MongoDB](../README.md)
- [Intégration API](../INTEGRATION.md)
