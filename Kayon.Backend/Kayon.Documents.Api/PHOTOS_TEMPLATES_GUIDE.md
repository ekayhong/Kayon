# 📸 Guide d'utilisation des Photos dans les Templates

Ce guide explique comment utiliser les photos (medias) dans les templates de documents avec Scriban.

## 🎯 Syntaxe de base Scriban

Le moteur de templating **Scriban** supporte nativement les boucles, conditions et filtres.

### Variables simples
```html
{{ property.title }}
{{ property.price }}
{{ agency.name }}
```

### Conditions
```html
{{ if property.price > 100000 }}
  <p>Bien de prestige</p>
{{ else }}
  <p>Opportunité à saisir</p>
{{ end }}
```

### Boucles
```html
{{ for item in collection }}
  <div>{{ item.name }}</div>
{{ end }}
```

### Filtres
```html
{{ property.price | format: '#,##0' }} €
{{ property.created_at | date: '%d/%m/%Y' }}
{{ property.description | truncate: 100 }}
```

## 🖼️ Structure des Medias

Chaque bien (property) contient une liste `medias` avec les propriétés suivantes:

```json
{
  "property": {
    "title": "Studio Paris 15e",
    "price": 250000,
    "medias": [
      {
        "id": "media-123",
        "url": "https://storage.example.com/photo1.jpg",
        "type": "photo",
        "description": "Vue salon",
        "order": 0
      },
      {
        "id": "media-124",
        "url": "https://storage.example.com/photo2.jpg",
        "type": "photo",
        "description": "Cuisine équipée",
        "order": 1
      }
    ]
  }
}
```

### Propriétés disponibles

| Propriété | Type | Description |
|-----------|------|-------------|
| `id` | string | Identifiant unique du média |
| `url` | string | URL complète de l'image |
| `type` | string | Type du média (`photo` ou `video`) |
| `description` | string? | Description optionnelle |
| `order` | int | Ordre d'affichage (0 = première photo) |

## 📋 Exemples d'utilisation

### 1. Afficher la photo principale

```html
<div class="main-photo">
  {{ if property.medias && property.medias.size > 0 }}
    <img src="{{ property.medias[0].url }}" alt="{{ property.title }}">
  {{ else }}
    <p>Aucune photo disponible</p>
  {{ end }}
</div>
```

### 2. Galerie de toutes les photos

```html
<h2>Galerie Photos ({{ property.medias.size }} photos)</h2>

<div class="photo-grid">
  {{ for photo in property.medias }}
    <div class="photo-item">
      <img src="{{ photo.url }}" alt="{{ photo.description | default: 'Photo du bien' }}">
      
      {{ if photo.description }}
        <p class="caption">{{ photo.description }}</p>
      {{ end }}
    </div>
  {{ end }}
</div>
```

### 3. Limiter le nombre de photos

Afficher seulement les 3 premières photos:

```html
{{ for photo in property.medias | limit: 3 }}
  <img src="{{ photo.url }}" alt="Photo {{ for.index + 1 }}">
{{ end }}
```

### 4. Numérotation des photos

```html
{{ for photo in property.medias }}
  <div class="photo-card">
    <span class="photo-number">{{ for.index + 1 }}/{{ property.medias.size }}</span>
    <img src="{{ photo.url }}">
  </div>
{{ end }}
```

### 5. Photos avec descriptions uniquement

Afficher seulement les photos qui ont une description:

```html
{{ for photo in property.medias }}
  {{ if photo.description }}
    <figure>
      <img src="{{ photo.url }}">
      <figcaption>{{ photo.description }}</figcaption>
    </figure>
  {{ end }}
{{ end }}
```

### 6. Grille responsive

```html
<style>
  .photo-grid {
    display: grid;
    grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
    gap: 20px;
  }
  .photo-grid img {
    width: 100%;
    height: 200px;
    object-fit: cover;
    border-radius: 8px;
  }
</style>

<div class="photo-grid">
  {{ for photo in property.medias }}
    <img src="{{ photo.url }}" alt="{{ photo.description }}">
  {{ end }}
</div>
```

### 7. Photo de couverture + miniatures

```html
<!-- Photo principale grande -->
{{ if property.medias.size > 0 }}
<div class="cover-photo">
  <img src="{{ property.medias[0].url }}" alt="Photo principale">
</div>
{{ end }}

<!-- Miniatures des autres photos -->
{{ if property.medias.size > 1 }}
<div class="thumbnails">
  {{ for photo in property.medias | offset: 1 }}
    <img src="{{ photo.url }}" class="thumbnail">
  {{ end }}
</div>
{{ end }}
```

### 8. Mosaïque de photos (layout complexe)

```html
<div class="mosaic">
  {{ if property.medias.size >= 1 }}
    <div class="main-large">
      <img src="{{ property.medias[0].url }}">
    </div>
  {{ end }}
  
  {{ if property.medias.size >= 3 }}
    <div class="secondary-grid">
      {{ for photo in property.medias | offset: 1 | limit: 2 }}
        <img src="{{ photo.url }}">
      {{ end }}
    </div>
  {{ end }}
</div>
```

## 🎨 Styles CSS recommandés

### Galerie responsive moderne

```css
.photo-gallery {
  margin: 40px 0;
}

.photo-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 20px;
}

.photo-item {
  position: relative;
  border-radius: 8px;
  overflow: hidden;
  box-shadow: 0 4px 12px rgba(0,0,0,0.15);
}

.photo-item img {
  width: 100%;
  height: 250px;
  object-fit: cover;
  display: block;
  transition: transform 0.3s ease;
}

.photo-item:hover img {
  transform: scale(1.05);
}

.photo-caption {
  background: rgba(0, 0, 0, 0.8);
  color: white;
  padding: 12px;
  font-size: 14px;
  text-align: center;
}

.photo-number {
  position: absolute;
  top: 10px;
  left: 10px;
  background: rgba(0, 102, 204, 0.9);
  color: white;
  width: 35px;
  height: 35px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: bold;
}
```

## 🔍 Variables Scriban utiles dans les boucles

| Variable | Description |
|----------|-------------|
| `for.index` | Index de l'élément (commence à 0) |
| `for.first` | `true` si c'est le premier élément |
| `for.last` | `true` si c'est le dernier élément |
| `for.even` | `true` si l'index est pair |
| `for.odd` | `true` si l'index est impair |
| `collection.size` | Nombre d'éléments dans la collection |

Exemples:

```html
{{ for photo in property.medias }}
  <div class="photo {{ if for.first }}first{{ end }} {{ if for.last }}last{{ end }}">
    Photo #{{ for.index + 1 }}
  </div>
{{ end }}
```

## 🛡️ Gestion des cas limites

### Vérifier que les photos existent

```html
{{ if property.medias && property.medias.size > 0 }}
  <!-- Afficher les photos -->
{{ else }}
  <p>Aucune photo disponible pour ce bien</p>
{{ end }}
```

### Valeur par défaut pour la description

```html
{{ photo.description | default: 'Photo sans description' }}
```

### Image de fallback

```html
<img src="{{ photo.url | default: 'https://placeholder.example.com/noimage.jpg' }}" 
     alt="{{ photo.description }}">
```

## 📦 Structure de données complète pour test

```json
{
  "property": {
    "title": "Appartement T3 avec vue mer",
    "price": 350000,
    "area": 75,
    "rooms_count": 3,
    "medias": [
      {
        "id": "1",
        "url": "https://storage.example.com/salon.jpg",
        "type": "photo",
        "description": "Salon lumineux avec vue mer",
        "order": 0
      },
      {
        "id": "2",
        "url": "https://storage.example.com/cuisine.jpg",
        "type": "photo",
        "description": "Cuisine équipée",
        "order": 1
      },
      {
        "id": "3",
        "url": "https://storage.example.com/chambre.jpg",
        "type": "photo",
        "description": "Chambre principale",
        "order": 2
      },
      {
        "id": "4",
        "url": "https://storage.example.com/sdb.jpg",
        "type": "photo",
        "description": "Salle de bain moderne",
        "order": 3
      }
    ]
  },
  "agency": {
    "name": "Kayon Immobilier",
    "email": "contact@kayon.com",
    "phone": "+33 1 23 45 67 89"
  }
}
```

## 🚀 Template complet d'exemple

Voir le fichier `Templates/example-with-photos.html` pour un exemple complet fonctionnel avec:
- Photo principale en grand format
- Galerie complète de toutes les photos
- Numérotation et descriptions
- Gestion des cas sans photos
- Styles CSS modernes et responsive

## 📚 Ressources Scriban

Documentation officielle: https://github.com/scriban/scriban/tree/master/doc

### Filtres utiles

| Filtre | Description | Exemple |
|--------|-------------|---------|
| `default` | Valeur par défaut si null | `{{ photo.description \| default: 'N/A' }}` |
| `limit` | Limite le nombre d'éléments | `{{ medias \| limit: 5 }}` |
| `offset` | Commence à partir d'un index | `{{ medias \| offset: 1 }}` |
| `size` | Nombre d'éléments | `{{ medias.size }}` |
| `first` | Premier élément | `{{ medias \| first }}` |
| `last` | Dernier élément | `{{ medias \| last }}` |

## ✅ Checklist avant génération

- [ ] Vérifier que `property.medias` est bien passé dans les données
- [ ] S'assurer que les URLs des photos sont absolues (https://)
- [ ] Tester le template avec 0, 1, 5 et 20 photos
- [ ] Vérifier le responsive avec différentes tailles d'écran
- [ ] Valider l'absence de JavaScript/iframes dans le HTML
- [ ] Tester avec des photos sans description
- [ ] Valider la taille du PDF généré (< 10 MB recommandé)

## 🎯 Cas d'usage recommandés

### Affiche vitrine (poster)
- 1-3 photos maximum
- Grande photo principale
- Mise en page épurée

### Dossier de présentation
- Toutes les photos en galerie
- Descriptions de chaque pièce
- Layout professionnel

### Flyer A4
- 2-4 photos clés
- Mosaïque attractive
- Texte + visuels équilibrés

### Brochure multi-pages
- Section par pièce avec photo
- Vue d'ensemble + détails
- Navigation claire
