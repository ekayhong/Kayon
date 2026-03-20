# Social API Contract (Mobile <-> Backend)

## Current backend endpoints (implemented)
- GET /api/social/feed
  - Auth: Bearer required
  - Response example:
    - message: string
    - user: string
    - timestamp: ISO datetime

- GET /api/social/admin/ping
  - Auth: X-Super-Admin-Key header
  - Response example:
    - message: string
    - timestamp: ISO datetime

- GET /api/social/snapshot/{propertyId}
  - Auth: Bearer required
  - Response:
    - property: { propertyId, title, city, priceLabel, coverUrl }
    - posts: [{ id, platform, text, mediaUrl, status, scheduledAt }]
    - activeConnections: int

- POST /api/social/content/generate
  - Auth: Bearer required
  - Body: { propertyId: string, type: "story|reel|carousel|post" }
  - Response:
    - propertyId: string
    - type: string
    - text: string
    - hashtags: string[]
    - ctaSuggestions: string[]
    - mediaUrls: string[]

- POST /api/social/plans/schedule
  - Auth: Bearer required
  - Body: { propertyId: string, scheduledAt: ISO datetime }
  - Response: 200 with { id, propertyId, status, scheduledAt }

- POST /api/social/plans/publish-now
  - Auth: Bearer required
  - Body: { propertyId: string }
  - Response: 200 with { id, propertyId, status, publishedAt }

- GET /api/social/calendar?from={iso}&to={iso}
  - Auth: Bearer required
  - Response:
    - [{ id, title, imageUrl, platform, status, startAt }]

- PATCH /api/social/calendar/{itemId}/move
  - Auth: Bearer required
  - Body: { newDate: ISO datetime, platform: string }
  - Response: 200 with { id, startAt, platform, status }

## Target endpoints (to implement next)
## Target endpoints (next iterations)
- DELETE /api/social/calendar/{itemId}
- GET /api/social/connections
- POST /api/social/connections

## Enum conventions (string, lowercase)
- platform: facebook, instagram, linkedin, tiktok
- post type: story, reel, carousel, post
- status: draft, scheduled, published, boosted, failed
