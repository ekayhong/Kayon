# Politique de sécurité - Kayon

## Signaler une vulnérabilité

### 🔒 Signalement responsable

Si tu découvres une vulnérabilité de sécurité, **ne la publie pas** sur les issues publiques.

À la place, envoie un email à:
```
📧 admin@kayon.fr
```

**Inclure dans le rapport**:
- Description détaillée de la vulnérabilité
- Étapes pour la reproduire
- Impact potentiel
- Suggestions de correction (si applicable)
- Ton contact (email, Discord)

**Temps de réponse**: 48h maximum

### 🛡️ Politique de divulgation

1. Tu rapportes la vulnérabilité
2. Nous confirmonsla réception (24h)
3. Nous travaillons sur un fix
4. Nous publions le patch
5. Nous te créditions (si souhaité)

**Délai standard**: 30 jours avant divulgation publique

---

## Bonnes pratiques de sécurité

### Backend (.NET)

✅ **À faire**:
```csharp
// Validation stricte
public async Task<IActionResult> CreateProperty(CreatePropertyRequest request)
{
    if (!ModelState.IsValid) return BadRequest(ModelState);
    
    var tenantId = User.FindFirst("tenant_id")?.Value;
    if (string.IsNullOrEmpty(tenantId)) return Unauthorized();
    
    // Sanitize inputs
    var title = HtmlEncoder.Default.Encode(request.Title);
    
    return Ok(await _service.CreateAsync(tenantId, request));
}

// Rate limiting par tenant
[Authorize]
[RateLimit(30, TimeSpan.FromMinutes(1))]
public async Task<IActionResult> GetProperties()
{
    // ...
}

// Logging sécurisé (pas de données sensibles)
_logger.LogInformation("Property created for tenant {TenantId}", tenantId);
// ❌ Pas: _logger.LogInformation("JWT: {Token}", jwtToken);
```

❌ **À éviter**:
```csharp
// SQL injection
var query = $"SELECT * FROM Properties WHERE Id = '{id}'";
// ✅ À la place: parameterized queries

// CORS ouvert
builder.Services.AddCors(o => o.AddDefaultPolicy(b => b.AllowAnyOrigin()));
// ✅ À la place: WhitelistSpecificOrigins

// Secrets en code
private const string ApiKey = "sk-123abc...";
// ✅ À la place: Configuration/Key Vault
```

### Frontend Mobile (Flutter)

✅ **À faire**:
```dart
// Secure storage pour tokens
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final storage = FlutterSecureStorage();
await storage.write(key: 'jwt_token', value: token);
final token = await storage.read(key: 'jwt_token');

// HTTPS enforcement
final client = HttpClient();
client.badCertificateCallback = (cert, host, port) => false; // No self-signed

// Input validation
if (title.length < 3 || title.length > 200) {
  throw ValidationException('Invalid title length');
}

// Check permissions avant accès camera
final hasPermission = await _permissionService.checkCameraPermission();
```

❌ **À éviter**:
```dart
// Tokens en SharedPreferences (pas sécurisé)
sharedPrefs.setString('token', token); // ❌

// Endpoints HTTP en clair
const String API_URL = "http://api.kayon.fr"; // ❌

// Logs avec données sensibles
print('Token: $jwtToken'); // ❌
```

### Frontend Web (Vue)

✅ **À faire**:
```typescript
// Content Security Policy
<meta http-equiv="Content-Security-Policy"
      content="default-src 'self'; script-src 'self' cdn.trusted.com; style-src 'self' 'unsafe-inline'">

// XSS prevention
<template>
  <!-- Vue auto-escapes par défaut -->
  <p>{{ userInput }}</p> <!-- Safe -->
  
  <!-- Pour HTML, utiliser sanitizer -->
  <div v-html="sanitizedHtml"></div>
</template>

// CSRF token
import { useCSRFToken } from '@/composables/useCSRFToken'
const { csrfToken } = useCSRFToken()
fetch('/api/properties', {
  method: 'POST',
  headers: { 'X-CSRF-Token': csrfToken }
})

// Secure HTTP headers
response.setHeader('X-Content-Type-Options', 'nosniff');
response.setHeader('X-Frame-Options', 'DENY');
response.setHeader('X-XSS-Protection', '1; mode=block');
```

❌ **À éviter**:
```typescript
// XSS via dangerouslySetInnerHTML (Vue: v-html)
<div v-html="untrustedHTML"></div> // ❌

// Plaintext secrets
const API_KEY = 'sk-123abc...'; // ❌

// No CORS restrictions
fetch('https://api.anything.com') // ❌
```

### Infrastructure (Azure/Bicep)

✅ **À faire**:
```bicep
// Encryption at rest
param cosmosDbEncryptionEnabled bool = true

// Key Vault pour tous les secrets
resource keyVault 'Microsoft.KeyVault/vaults@2023-02-01' = {
  name: keyVaultName
  properties: {
    enableSoftDelete: true
    enablePurgeProtection: true
  }
}

// Managed Identity (pas de connection strings)
resource containerApp 'Microsoft.App/containerApps@2023-04-01-preview' = {
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${managedIdentity.id}': {}
    }
  }
}

// Network isolation
resource vnet 'Microsoft.Network/virtualNetworks@2023-02-01' = {
  properties: {
    addressSpace: {
      addressPrefixes: ['10.0.0.0/16']
    }
  }
}
```

❌ **À éviter**:
```bicep
// Connection strings en plaintext
param cosmosDbConnection string = 'DefaultEndpointProtocol=https;...'

// Pas de encryption
param encryption bool = false

// Ports ouverts au monde
nsgRule: {
  sourceAddressPrefix: '*'
  access: 'Allow'
}
```

---

## Checkliste avant production

### Avant tout déploiement

- [ ] **SAST**: `dotnet analyze` sans warnings de sécurité
- [ ] **Secrets**: Aucun secret en .env ou config files
- [ ] **Dependencies**: `npm audit` / `dotnet list package --outdated`
- [ ] **SSL/TLS**: HTTPS enforced, A+ rating (ssllabs.com)
- [ ] **Headers**: CSP, X-Frame-Options, HSTS configurés
- [ ] **CORS**: Whitelist explicite (pas AllowAnyOrigin)
- [ ] **Rate Limiting**: Activé et testé
- [ ] **Logging**: Pas de données sensibles
- [ ] **Backups**: Cosmos DB backups configurés
- [ ] **Monitoring**: App Insights actif

### Post-déploiement

- [ ] Vérifier logs pour warnings de sécurité
- [ ] Tester OWASP Top 10 vulnérabilités
- [ ] Penetration testing (si budget)
- [ ] Certification de sécurité (optionnel: SOC 2)

---

## Sécurité par défaut

### Authentification

- **JWT** avec expiration 60 min
- **Refresh tokens** 7 jours (stockés sécurisés)
- **Multi-factor auth** recommandé en production
- **Firebase Auth** pour OAuth (Google/Microsoft)

### Autorisation

- **RBAC** (Role-Based Access Control)
- **Tenant isolation** via tenantId check systématique
- **Resource-level permissions** (user peut voir seulement ses biens)

### Chiffrement

| Données | Chiffrement | Localisation |
|---------|-------------|--------------|
| En transit | TLS 1.3 | Partout |
| Au repos (DB) | AES-256 | Cosmos DB managed |
| Au repos (Blobs) | AES-256 | Azure Storage managed |
| Secrets | Key Vault encryption | Azure Key Vault |
| Tokens | Signed JWT | Memory (pas persisté) |

### Audit & Compliance

- **Audit logging**: User actions tracées
- **RGPD compliant**: Data export/delete/anonymization
- **Retention**: 90 days logs, puis suppression

---

## Secrets management

### Développement local

```bash
# Ne jamais committer .env.local
echo ".env.local" >> .gitignore

# Utiliser des placeholders
SMTP_PASSWORD=REPLACE_ME_LOCALLY
```

### Production

```bash
# Tous les secrets dans Key Vault
az keyvault secret set \
  --vault-name kayon-vault \
  --name "SmtpPassword" \
  --value "actual-password"

# Container App accède via Managed Identity
# Jamais de connection strings en clair
```

---

## Incident response

### Si une brèche est découverte

1. **Isolate**: Arrêter le service affecté
2. **Assess**: Déterminer scope et impact
3. **Notify**: Contacter utilisateurs si données exposées
4. **Fix**: Patcher la vulnérabilité
5. **Rotate**: Renouveler secrets compromis
6. **Review**: Post-mortem et amélioration

### Contacts d'urgence

| Rôle | Email | Délai réponse |
|------|-------|--------------|
| Sécurité | security@kayon.fr | 1h |
| Ops | ops@kayon.fr | 30 min |
| DPO | dpo@kayon.fr | 24h |

---

## Ressources externes

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [CWE Top 25](https://cwe.mitre.org/top25/)
- [Azure Security Baseline](https://docs.microsoft.com/en-us/security/benchmark/)
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework/)

---

**Version**: 1.0  
**Dernière mise à jour**: May 2026  
**Mainteneur**: security@kayon.fr
