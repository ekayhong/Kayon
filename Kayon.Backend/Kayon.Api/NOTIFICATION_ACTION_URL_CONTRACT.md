# Notification `actionUrl` Contract (Backend)

This document defines the backend contract for `actionUrl` fields emitted in notification payloads.

## Purpose
Guarantee predictable navigation behavior across Web, iOS, and Android clients.

## Validation Source of Truth
Backend validation is implemented in:
- `Kayon.Api/Services/NotificationActionUrlValidator.cs`

Frontend resolution is implemented in:
- `kayon_mobile/lib/features/notification/presentation/services/notification_action_resolver.dart`

## Supported formats

### Internal routes (direct)
- `/dashboard`
- `/transactions`
- `/settings`
- `/profile`
- `/properties`
- `/properties-sale`
- `/properties-rental`
- `/property-form`
- `/social/calendar`

### Internal aliases (normalized by backend)
- `/home` -> `/dashboard`
- `/transaction` -> `/transactions`
- `/transactions/list` -> `/transactions`
- `/property` -> `/properties`
- `/properties/list` -> `/properties`
- `/social` -> `/social/calendar`

### Dynamic internal routes
- `/property-detail?propertyId=<id>`
  - accepted keys: `propertyId`, `id`, `property`
- `/social/multidiffusion?propertyId=<id>[&propertyReference=<ref>]`
  - accepted id keys: `propertyId`, `id`
- `/social/editor?propertyId=<id>`
  - accepted id keys: `propertyId`, `id`

### Custom app deep links
- `kayon://property-detail?propertyId=<id>`
- `kayon://social/editor?propertyId=<id>`
- `kayon://social/multidiffusion?propertyId=<id>&propertyReference=<ref>`

### External URLs
- `https://...`
- `http://...`

## Rejected values
- Empty or whitespace-only values are treated as no action.
- Unsupported schemes (`mailto:`, `tel:`, etc.) are rejected.
- Unknown internal routes are rejected.
- Dynamic routes without required parameters are rejected.
- Invalid URI syntax is rejected.

## API behavior
Notification creation endpoints reject invalid `actionUrl` with `400 BadRequest`.

## Producer recommendations
- Emit canonical internal routes when possible.
- Always include required query params for dynamic routes.
- Prefer `propertyId` as key name for consistency.
- Keep URLs ASCII-safe and URI-encoded.

## Example payloads

```json
{
  "type": "info",
  "title": "Nouveau prospect",
  "message": "Un nouveau prospect a ete ajoute.",
  "actionUrl": "/transactions"
}
```

```json
{
  "type": "info",
  "title": "Bien mis a jour",
  "message": "Le bien a ete modifie.",
  "actionUrl": "/property-detail?propertyId=prop-42"
}
```

```json
{
  "type": "success",
  "title": "Publication reseaux sociaux",
  "message": "Votre contenu est pret.",
  "actionUrl": "/social/editor?propertyId=prop-42"
}
```

```json
{
  "type": "info",
  "title": "Actualite",
  "message": "Voir plus",
  "actionUrl": "https://example.org/news"
}
```
