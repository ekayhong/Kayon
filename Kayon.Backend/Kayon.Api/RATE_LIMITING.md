# Rate Limiting - Protection contre les attaques par force brute

## 🛡️ Vue d'ensemble

Le rate limiting a été implémenté pour protéger l'API contre les attaques par force brute, notamment sur les endpoints d'authentification.

## 📦 Package utilisé

- **AspNetCoreRateLimit** v5.0.0
- Documentation : https://github.com/stefanprodan/AspNetCoreRateLimit

## ⚙️ Configuration

### Développement (`appsettings.Development.json`)

Limites plus souples pour faciliter le développement :
- **Login** : 10 tentatives / 15 minutes
- **Signup** : 5 inscriptions / heure
- **Général** : 100 requêtes / minute
- **Whitelist** : localhost (127.0.0.1, ::1)

### Production (`appsettings.Production.json`)

Limites strictes pour la sécurité :
- **Login** : 
  - 5 tentatives / 15 minutes
  - 10 tentatives / heure
- **Signup** : 
  - 2 inscriptions / heure
  - 3 inscriptions / 24 heures
- **Refresh Token** : 10 requêtes / 5 minutes
- **Général** : 
  - 30 requêtes / minute
  - 200 requêtes / 15 minutes
  - 500 requêtes / heure

## 🚫 Réponse en cas de dépassement

Quand un utilisateur dépasse les limites :
- **Code HTTP** : 429 Too Many Requests
- **Headers** :
  - `X-Rate-Limit-Limit` : Limite totale
  - `X-Rate-Limit-Remaining` : Requêtes restantes
  - `X-Rate-Limit-Reset` : Timestamp de réinitialisation
  - `Retry-After` : Secondes avant de réessayer

## 🔧 Endpoints protégés

### Authentification (priorité haute)
- `POST /api/auth/login` - Protection stricte contre le bruteforce
- `POST /api/auth/signup` - Prévention de création massive de comptes
- `POST /api/auth/refresh` - Limitation des refreshs de token

### Endpoints exemptés
- `GET /health` - Monitoring toujours accessible
- `GET /swagger/*` - Documentation API accessible

## 📊 Détection de l'IP cliente

L'API utilise plusieurs méthodes pour identifier l'IP :
1. Header `X-Real-IP` (proxy/load balancer)
2. Header `X-ClientId` (identification custom)
3. IP de connexion directe

## 🔒 Sécurité supplémentaire

### Recommandations
1. **Nginx/Load Balancer** : Ajouter une limite au niveau infrastructure
2. **WAF** : Azure Application Gateway ou Cloudflare
3. **Monitoring** : Logger les IPs qui atteignent les limites
4. **Blocklist** : Bannir automatiquement les IPs malveillantes

### Pour ajouter une IP à la whitelist

```json
"IpWhitelist": [
  "123.45.67.89",  // IP autorisée
  "10.0.0.0/8"     // Range d'IPs internes
]
```

## 🧪 Tests

### Tester le rate limiting

```bash
# Tester 6 tentatives de login (doit bloquer à la 6ème)
for i in {1..6}; do
  curl -X POST http://localhost:8080/api/auth/login \
    -H "Content-Type: application/json" \
    -d '{"email":"test@test.com","password":"wrong"}' \
    -v
  echo "Tentative $i"
done
```

### Vérifier les headers de rate limit

```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"wrong"}' \
  -I
```

Vous devriez voir :
```
X-Rate-Limit-Limit: 5
X-Rate-Limit-Remaining: 4
X-Rate-Limit-Reset: 1678901234
```

## 📈 Monitoring

### Événements à surveiller

1. **429 Too Many Requests** : Quelles IPs sont bloquées ?
2. **Tentatives répétées** : Patterns d'attaque ?
3. **Pics inhabituels** : Trafic légitime ou attaque ?

### Logs recommandés

```csharp
// À ajouter dans AuthController
_logger.LogWarning("Rate limit atteint pour IP {IP} sur {Endpoint}", 
    HttpContext.Connection.RemoteIpAddress, 
    HttpContext.Request.Path);
```

## 🔄 Migration progressive

Si vous avez déjà des utilisateurs en production :

1. **Phase 1** : Activer avec limites très souples
2. **Phase 2** : Monitorer pendant 1 semaine
3. **Phase 3** : Ajuster les limites selon les patterns réels
4. **Phase 4** : Durcir progressivement

## ❓ FAQ

### Un utilisateur légitime peut-il être bloqué ?

Oui, si :
- Réseau partagé (bureau, café) avec même IP
- Utilisateur oublie son mot de passe et fait plusieurs tentatives
- Script automatique mal configuré

**Solution** : Implémenter un système de déblocage manuel ou automatique après X heures.

### Comment désactiver le rate limiting pour les tests ?

1. Ajouter votre IP dans `IpWhitelist`
2. Ou désactiver temporairement : `"EnableEndpointRateLimiting": false`

### Le rate limiting fonctionne-t-il derrière un reverse proxy ?

Oui, si le proxy transmet l'IP réelle via `X-Real-IP` ou `X-Forwarded-For`.

Configuration Nginx :
```nginx
proxy_set_header X-Real-IP $remote_addr;
proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
```

## 📚 Ressources

- [AspNetCoreRateLimit GitHub](https://github.com/stefanprodan/AspNetCoreRateLimit)
- [OWASP Rate Limiting](https://owasp.org/www-community/controls/Blocking_Brute_Force_Attacks)
- [RFC 6585 - HTTP Status Code 429](https://tools.ietf.org/html/rfc6585#section-4)
