# Validation ALTCHA à l'inscription (backend)

## Objectif
Sécuriser l'inscription utilisateur contre les bots en exigeant la résolution d'un challenge ALTCHA côté backend, comme pour la connexion.

## Fonctionnement
- Le frontend génère et résout un challenge ALTCHA, puis envoie le payload dans le champ `altchaPayload` lors de l'appel à l'API d'inscription.
- Le backend (méthode POST /api/users) :
  1. Vérifie la présence du champ `AltchaPayload` dans le DTO d'inscription.
  2. Valide le challenge via le service `IAltchaService`.
  3. Si le challenge est absent ou invalide, retourne une erreur explicite (400 Bad Request).
  4. Si le challenge est valide, poursuit la création du compte et l'envoi de l'email de confirmation.

## Exemple de payload attendu
```json
{
  "firstName": "Jean",
  "lastName": "Dupont",
  "email": "jean.dupont@example.com",
  "phone": "0600000000",
  "password": "motdepasse",
  "altchaPayload": "{...json ALTCHA...}"
}
```

## Messages d'erreur
- Si le challenge est absent :
  - `{"message": "Validation ALTCHA requise", "errors": ["Le challenge de sécurité n'est pas résolu"]}`
- Si le challenge est invalide :
  - `{"message": "Validation ALTCHA échouée", "errors": ["Le challenge de sécurité n'est pas valide"]}`

## Bonnes pratiques
- Toujours transmettre un challenge ALTCHA valide lors de l'inscription.
- Ne pas réutiliser un challenge déjà consommé (protection anti-replay).
- En cas d'échec, afficher le message d'erreur retourné à l'utilisateur.

## Référence code
- DTO : `Kayon.Api.Models.RegisterUserDto` (propriété `AltchaPayload`)
- Contrôleur : `Kayon.Api.Controllers.UsersController` (POST)
- Service : `Kayon.Api.Services.AltchaService`

---
Pour toute question, contacter l'équipe backend.