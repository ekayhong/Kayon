# ✅ Validation Kayon.Documents.Api

Checklist complète pour valider que Kayon.Documents.Api est operational et intégré.

## 🔧 Phase 1: Configuration de base

### 1.1 Dépendances .NET
```bash
cd Kayon.Backend/Kayon.Documents.Api
dotnet restore
```

**Validation:** Aucun erreur, tous packages téléchargés

### 1.2 Vérifier wkhtmltopdf installé (hors Docker)
```powershell
# Windows
where wkhtmltopdf

# Linux
which wkhtmltopdf

# macOS
which wkhtmltopdf
```

**Résultat attendu:** Chemin vers l'exécutable
**Si manquant:** 
- Windows: Installer wkhtmltopdf depuis site officiel
- Linux: `apt-get install wkhtmltopdf`
- macOS: `brew install wkhtmltopdf`

### 1.3 Mongo Express (pour inspecter MongoDB)
```bash
docker-compose up mongo-express
# Accès: http://localhost:8082
```

---

## 🚀 Phase 2: Démarrage local

### 2.1 Démarrage en développement
```bash
cd Kayon.Backend/Kayon.Documents.Api
dotnet run
```

**Output attendu:**
```
info: Microsoft.Hosting.Lifetime[14]
      Now listening on: https://localhost:7263
      Now listening on: http://localhost:5000
```

### 2.2 Vérifier Swagger
```
https://localhost:7263/swagger/index.html
```

**Page doit afficher:**
- [✅] 5 endpoints (GET templates, GET template/{id}, POST generate, etc)
- [✅] Section "Authorize" en haut à droite

### 2.3 Health check
```bash
curl http://localhost:5000/health -i
```

**Résultat attendu:**
```
HTTP/1.1 200 OK
Content-Type: application/json

{"status":"Healthy"}
```

---

## 🔐 Phase 3: Authentification JWT

### 3.1 Obtenir JWT token de Kayon.Api
```bash
# Kayon.Api doit être en cours d'exécution
cd Kayon.Backend/Kayon.Api
dotnet run

# Dans autre terminal:
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

**Réponse:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "...",
  "expiresIn": 3600
}
```

**Copier la valeur:** `token` (enlever "Bearer " si présent)

### 3.2 Vérifier le JWT
```bash
curl -X GET http://localhost:5000/api/documents/templates \
  -H "Authorization: Bearer YOUR_JWT_TOKEN_HERE"

En Docker, remplacer `http://localhost:5000` par `http://localhost:8083`.
```

**Résultat attendu:**
```
HTTP/1.1 200 OK
Content-Type: application/json

{
  "success": true,
  "message": "Templates retrieved successfully",
  "data": []
}
```

---

## 📝 Phase 4: Créer un template de test

### 4.1 Préparer un template HTML

1. Créer un fichier `template.html`:
```html
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8" />
  <style>
    body { font-family: Arial; }
    .price { font-weight: bold; }
  </style>
</head>
<body>
  <h1>{{ property.address }}</h1>
  <p>{{ property.description }}</p>
  <p class="price">{{ property.price }} EUR</p>
  <p>{{ date }}</p>
</body>
</html>
```

2. Enregistrer le fichier (ex: `template.html`)

### 4.2 Ajouter le template via API

```bash
curl -X POST http://localhost:5000/api/documents/templates/upload \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -F "name=Affiche vitrine" \
  -F "description=Affiche pour vitrine agence" \
  -F "type=poster" \
  -F "htmlFile=@template.html"
```

En Docker, remplacer `http://localhost:5000` par `http://localhost:8083`.

### 4.3 Lister les templates
```bash
curl -X GET http://localhost:5000/api/documents/templates \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

**Résultat:** Template devrait apparaître dans la liste

---

## 📄 Phase 5: Générer un document

### 5.1 Appel de génération
```bash
curl -X POST http://localhost:5000/api/documents/generate \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "templateId": "TEMPLATE_ID_DE_MONGO",
    "propertyId": "prop-123",
    "ownerId": "owner-456",
    "outputFileName": "affiche-mon-bien.pdf",
    "data": {
      "property": {
        "address": "75 Avenue des Champs-Élysées, 75008 Paris",
        "description": "Magnifique penthouse avec vue panoramique",
        "price": 2500000
      },
      "date": "2025-02-11"
    }
  }'
```

**Réponse attendue:**
```json
{
  "success": true,
  "data": {
    "documentId": "doc-789",
    "status": "success",
    "fileUrl": "http://localhost:5000/documents/affiche-mon-bien.pdf",
    "fileName": "affiche-mon-bien.pdf",
    "fileSize": 45000,
    "errorMessage": null
  }
}
```

### 5.2 Télécharger le PDF généré
```bash
curl -X GET http://localhost:5000/api/documents/download/doc-789 \
  -o affiche-mon-bien.pdf
```

**Validation:**
- Fichier sauvegardé localement
- Peut être ouvert dans Adobe Reader
- Contient les données injectées (adresse, prix, etc.)

---

## 🧪 Phase 6: Tests d'intégration

### 6.1 Test des erreurs

**Test 1: JWT invalide**
```bash
curl -X GET http://localhost:5000/api/documents/templates \
  -H "Authorization: Bearer INVALID_TOKEN"
```
**Résultat:** `HTTP 401 Unauthorized`

**Test 2: Template non trouvé**
```bash
curl -X POST http://localhost:5000/api/documents/generate \
  -H "Authorization: Bearer YOUR_JWT" \
  -H "Content-Type: application/json" \
  -d '{
    "templateId": "NON_EXISTENT",
    "data": {}
  }'
```
**Résultat:** `HTTP 404 Not Found`

**Test 3: Données invalides**
```bash
curl -X POST http://localhost:5000/api/documents/generate \
  -H "Authorization: Bearer YOUR_JWT" \
  -H "Content-Type: application/json" \
  -d '{
    "templateId": ""
  }'
```
**Résultat:** `HTTP 400 Bad Request` avec détail de validation

### 6.2 Test de concurrence
```bash
# Générer 5 documents simultanément
for i in {1..5}; do
  curl -X POST http://localhost:5000/api/documents/generate \
    -H "Authorization: Bearer YOUR_JWT" \
    -H "Content-Type: application/json" \
    -d '{
      "templateId": "TEMPLATE_ID",
      "data": {"property": {"name": "Bien '$i'"}}
    }' &
done
wait
```

**Validation:** Tous les documents générés sans erreur

### 6.3 Performance

**Mesurer temps de génération:**
```bash
time curl -X POST http://localhost:5000/api/documents/generate \
  -H "Authorization: Bearer YOUR_JWT" \
  -H "Content-Type: application/json" \
  -d '{
    "templateId": "TEMPLATE_ID",
    "data": {"property": {"address": "Test"}}
  }' -o /dev/null -s
```

**Seuils attendus:**
- Rendu HTML (Scriban): < 1 seconde
- Conversion PDF (DinkToPdf): < 10 secondes
- Temps total: < 15 secondes

---

## 🐳 Phase 7: Docker

### 7.1 Build image
```bash
cd Kayon.Backend/Kayon.Documents.Api
docker build -t kayon-documents:latest .
```

**Validation:**
- Build réussit sans erreur
- wkhtmltopdf disponible dans l'image

### 7.2 Docker compose
```bash
cd Kayon.Backend
docker-compose up kayon-documents
```

**Logs attendus:**
```
kayon-documents_1  | info: Microsoft.Hosting.Lifetime[14]
kayon-documents_1  |       Now listening on: http://0.0.0.0:8080
```

### 7.3 Tester depuis conteneur
```bash
# API est accessible sur port 8083 du host
curl http://localhost:8083/health
```

**Résultat:** `{"status":"Healthy"}`

---

## 📊 Phase 8: Monitoring & Logs

### 8.1 Vérifier les logs
```bash
# En local
dotnet run
# Logs directs dans console

# En Docker
docker-compose logs -f kayon-documents
```

**Doit voir:**
- `Application startup` message
- Aucun erreur lors de requêtes endpoints

### 8.2 Vérifier MongoDB
```bash
# Mongo Express: http://localhost:8082
Databases → kayon_documents_db → Collections

# Ou via mongosh:
mongosh
use kayon_documents_db
db.document_templates.find()
db.generated_documents.find()
```

---

## 📋 Phase 9: Données de test complètes

### 9.1 Script de setup complet

```bash
# script: setup-test-data.sh
#!/bin/bash

# Upload d'un template HTML
curl -X POST http://localhost:5000/api/documents/templates/upload \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -F "name=Affiche vitrine test" \
  -F "description=Template test" \
  -F "type=poster" \
  -F "htmlFile=@template.html"

# Récupérer le templateId depuis la réponse puis lancer la génération
TEMPLATE_ID="TEMPLATE_ID_FROM_RESPONSE"

# Générer un document
curl -X POST http://localhost:5000/api/documents/generate \
  -H "Authorization: Bearer $JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"templateId\": \"$TEMPLATE_ID\",
    \"data\": {
      \"property\": {
        \"address\": \"123 Test Street\",
        \"price\": 500000
      }
    }
  }"
```

---

## ✅ Checklist de validation finale

- [ ] .NET restore: `dotnet restore` réussit
- [ ] wkhtmltopdf: `which wkhtmltopdf` trouve executable
- [ ] Développement: `dotnet run` démarre sans erreur
- [ ] Swagger: http://localhost:7263/swagger fonctionne
- [ ] Health check: returns `{"status":"Healthy"}`
- [ ] JWT: Token récupéré de Kayon.Api
- [ ] Template: Template créé dans MongoDB
- [ ] Génération: Document généré avec succès
- [ ] PDF: Contient les données injectées
- [ ] Erreurs: Validation errors retournent 400
- [ ] Sécurité: JWT invalide retourne 401
- [ ] Docker: Build réussit
- [ ] Docker: Container démarre correctement
- [ ] Performance: Génération < 15 secondes

---

## 🐛 Troubleshooting courant

| Problème | Cause | Solution |
|----------|-------|----------|
| `wkhtmltopdf not found` | Pas installé | Installer via package manager |
| `JWT validation failed` | SecretKey différente | Vérifier appsettings.json |
| `MongoDB connection refused` | MongoDB down | `docker-compose up mongo` |
| `HTML validation failed` | Template invalide | Retirer scripts/iframes, réduire taille |
| `PDF conversion fails` | wkhtmltopdf issue | Vérifier wkhtmltopdf via CLI |
| `Port 8083 already in use` | App du même port | `netstat -tuln` ou changer port |

---

## 📞 Support

Si problème rencontré:

1. **Vérifier logs:**
   ```bash
   docker-compose logs kayon-documents | tail -50
   ```

2. **Tester wkhtmltopdf:**
  ```bash
  wkhtmltopdf --version
  ```

3. **Vérifier MongoDB:**
   ```bash
   mongosh
   db.adminCommand("ping")
   ```

---

**Dernier accès:** 2025-02-11
**Statut:** ✅ Production-ready pour testing
