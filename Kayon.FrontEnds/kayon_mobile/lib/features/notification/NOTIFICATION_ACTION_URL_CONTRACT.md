# Contrat Backend `actionUrl` pour les notifications

## Objectif
Définir un format stable pour le champ `actionUrl` envoyé par le backend afin que l'application mobile/web ouvre la bonne destination de façon fiable.

Ce contrat est implémenté par:
- `NotificationActionResolver`
- écran `NotificationsCenterScreen`

## Principes
- Toujours envoyer un `actionUrl` explicite quand une notification doit ouvrir une vue.
- Préférer les routes internes (`/xxx`) pour la navigation dans l'app.
- Utiliser des URL `https://...` uniquement pour les cibles externes.
- Pour les routes dynamiques, fournir tous les paramètres requis.
- Les clés de query string sont sensibles au nom attendu (`propertyId`, `id`, etc.).

## Formats supportés

### 1) Routes internes directes
Format:
- `/dashboard`
- `/transactions`
- `/settings`
- `/profile`
- `/properties`
- `/properties-sale`
- `/properties-rental`
- `/property-form`
- `/social/calendar`

Exemple JSON:
```json
{
  "title": "Nouveau prospect",
  "message": "Un nouveau prospect a ete ajoute.",
  "actionUrl": "/transactions"
}
```

### 2) Aliases internes (compatibilite)
Le resolver convertit automatiquement:
- `/home` -> `/dashboard`
- `/transaction` -> `/transactions`
- `/transactions/list` -> `/transactions`
- `/property` -> `/properties`
- `/properties/list` -> `/properties`
- `/social` -> `/social/calendar`

Recommandation backend:
- Envoyer directement la route canonique.

### 3) Routes dynamiques internes

#### Detail bien
Route cible: `/property-detail`
Parametre requis: `propertyId` (ou `id`, ou `property`)
Exemples valides:
- `/property-detail?propertyId=prop-42`
- `/property-detail?id=prop-42`

Exemple JSON:
```json
{
  "title": "Bien mis a jour",
  "message": "Le bien T3 a ete modifie.",
  "actionUrl": "/property-detail?propertyId=prop-42"
}
```

#### Social multidiffusion
Route cible: `/social/multidiffusion`
Parametre requis: `propertyId` (ou `id`)
Parametre optionnel: `propertyReference`
Exemple:
- `/social/multidiffusion?propertyId=prop-42&propertyReference=REF-2026-01`

#### Social editor
Route cible: `/social/editor`
Parametre requis: `propertyId` (ou `id`)
Exemple:
- `/social/editor?propertyId=prop-42`

### 4) Schema applicatif `kayon://`
Supporte pour compatibilite deep links.
Exemples:
- `kayon://property-detail?propertyId=prop-42`
- `kayon://social/editor?propertyId=prop-42`

### 5) Liens externes
Format:
- `https://...`
- `http://...`

Comportement:
- Ouverture via `url_launcher`.
- Si non ouvrable, message utilisateur affiche.

## Cas rejetes
Ces valeurs ne doivent pas etre emises (ou seront ignorees):
- chaine vide
- schema non supporte (`mailto:`, `tel:`, etc.)
- route dynamique sans parametre requis (ex: `/property-detail` sans id)
- URI invalide

## Recommandations backend
- Toujours produire une URL ASCII propre, encodee (`Uri.EscapeDataString` equivalent).
- Eviter les espaces non encodes et caracteres reserves non echappes.
- Standardiser les IDs (`propertyId`) pour limiter les ambiguities.
- Journaliser les `actionUrl` emis dans les logs backend pour diagnostic.

## Checklist QA
- Notification vers dashboard: ouvre bien l'ecran dashboard.
- Notification detail bien avec `propertyId`: ouvre detail bien cible.
- Notification social editor: ouvre editor avec bon `propertyId`.
- Notification externe `https`: ouvre navigateur/app externe.
- Notification avec action invalide: aucun crash, message utilisateur visible.
