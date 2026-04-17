# Configuration des Secrets - Guide Développeur

## ⚠️ Important : Sécurité

Les vrais secrets (API keys, mots de passe, JWT keys) ne doivent **JAMAIS** être commités dans git.

## Configuration Locale

### Pour le développement local (`appsettings.Development.json`)

1. **Copier le template :**
   ```bash
   cp Kayon.Backend/Kayon.Api/appsettings.Development.json.example \
      Kayon.Backend/Kayon.Api/appsettings.Development.json
   ```

2. **Remplacer les valeurs REPLACE_ME avec vos vrais secrets :**
   - `REPLACE_ME_SMTP_USER` → votre email OVH (ex: `ekayhong@kayon.fr`)
   - `REPLACE_ME_SMTP_PASSWORD` → votre mot de passe OVH
   - `REPLACE_ME_JWT_SECRET_MIN_32_CHARS` → clé JWT secrète (min 32 caractères)
   - Autres valeurs selon vos besoins locaux

3. **Ne pas committer ce fichier :** Il est ignoré par `.gitignore`

### Pour la production (`appsettings.Production.json`)

⚠️ **La configuration production ne doit PAS être sur le disque local.**

Utiliser **Azure Key Vault** ou **variables d'environnement** :

```bash
# Dans Container Apps, Functions, ou App Service :
export JWT_SECRET_KEY="votre-clé-secrète-32-chars"
export SMTP_USER="ekayhong@kayon.fr"
export SMTP_PASS="votre-mot-de-passe"
```

Ou via `.env` dans Docker :
```bash
JWT_SECRET_KEY=votre-clé-secrète-32-chars
SMTP_USER=ekayhong@kayon.fr
SMTP_PASS=votre-mot-de-passe
```

## Secrets Actuellement Exposés en Public

⚠️ **ACTION IMMÉDIATE REQUISE** - Ces secrets ont été vus en public sur GitHub :

1. **SMTP Password:** `Fitahina2026!`
   - ✅ À faire: Changer le mot de passe du compte OVH `ekayhong@kayon.fr`

2. **JWT Secret Key:** `mnl7csAfdFiUxhidlE24iLq4JoWBMI1a31dv3JYQROZ0ETN5WbgmHUcBsqUE9W+uYBpqIgNkQh0g58mNWG5TuA==`
   - ✅ À faire: Régénérer cette clé dans `appsettings.Development.json`

## Hiérarchie de Configuration (.NET)

ASP.NET Core charge les fichiers dans cet ordre (dernière valeur gagne) :

1. `appsettings.json` (values avec REPLACE_ME - versionnées)
2. `appsettings.{Environment}.json` (appsettings.Development.json/.Production.json - locales, ignorées)
3. Variables d'environnement (export KEY=value)

**Exemple :**
```json
/* appsettings.json */
{ "JwtSettings": { "SecretKey": "REPLACE_ME_JWT_SECRET" } }

/* appsettings.Development.json (non versionnée) */
{ "JwtSettings": { "SecretKey": "vraie-clé-de-dev-32-chars" } }

/* Au runtime → utilise la vraie clé de Development.json */
```

## CI/CD Production (Azure)

Pour déployer en prod sans fichiers locaux :

### Option 1 : Azure Key Vault
```csharp
// Dans Program.cs
builder.Configuration.AddAzureKeyVault(
    new Uri($"https://{vaultName}.vault.azure.net/"),
    new DefaultAzureCredential());
```

### Option 2 : Variables d'environnement Container Apps
Dans Azure Portal → Container Apps → Environment variables :
```
JWT_SECRET_KEY = <vraie-valeur>
SMTP_USER = <vraie-email>
SMTP_PASS = <vrai-mot-de-passe>
```

## Checklist Sécurité

- [ ] `appsettings.Development.json` créé localement avec vrais secrets
- [ ] `appsettings.Production.json` n'existe PAS en local (utiliser Azure Key Vault)
- [ ] `.gitignore` contient `appsettings.*.json` (sauf `.example`)
- [ ] Jamais faire `git add appsettings.Development.json`
- [ ] Vérifier avant commit : `git status` doit montrer `.gitignore` modifié, pas les fichiers de secrets
- [ ] Révocation des anciens secrets exposés en public

## Ressources

- [ASP.NET Core Configuration](https://learn.microsoft.com/en-us/aspnet/core/fundamentals/configuration/?view=aspnetcore-8.0)
- [Azure Key Vault Configuration Provider](https://learn.microsoft.com/en-us/azure/developer/dotnet/key-vault-configuration-provider)
- [Environment-based settings in .NET](https://learn.microsoft.com/en-us/dotnet/core/runtime-config/)
