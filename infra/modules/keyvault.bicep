// ── Azure Key Vault ───────────────────────────────────────────
// Stocke tous les secrets — accès via Managed Identity (RBAC)
// SKU Standard
//
// ⚠️  LIMITES GRATUITES KEY VAULT
// Key Vault n'a PAS de tier gratuit fixe — facturation à l'usage :
//   - Secrets ops : $0.03 / 10 000 opérations
//   - Aucun frais fixe mensuel (contrairement à Service Bus)
//
// Avec cette config (10 secrets, 4 services, scale-to-zero) :
//   - ~8 lectures/démarrage × 200 démarrages/mois = 1 600 ops → ~$0.005/mois
//   - Pire cas (1 000 démarrages) = 10 000 ops → $0.03/mois
//
// ⚠️  ACTIONS POUR RESTER DANS LES LIMITES :
//   1. Ne PAS augmenter softDeleteRetentionInDays au-delà de 7 (minimum)
//      → chaque purge manuelle = opérations supplémentaires
//   2. Ne PAS activer la rotation automatique des secrets (Key Rotation)
//      → chaque rotation = opérations facturées
//   3. Ne PAS stocker de certificats TLS ici (renouvellement = $3/cert)
//      → utiliser les certificats managés gratuits des Container Apps / SWA
//   4. Ne PAS créer de clés HSM (Premium SKU requis, ~$1/clé/mois)
//      → on utilise uniquement des secrets (texte), pas de clés crypto
//   5. Surveiller dans Azure Cost Management : filtre "Key Vault" > "Secrets"
//
// Référence pricing : https://azure.microsoft.com/pricing/details/key-vault

param location string
param keyVaultName string
param tags object = {}

// Principal IDs des Managed Identities (pour RBAC)
param apiPrincipalId string
param billingPrincipalId string
param documentsPrincipalId string
param socialPrincipalId string
// NOTE: backofficePrincipalId supprimé — Vue.js SWA n'accède pas au Key Vault

// Optional: resourceId du Log Analytics workspace pour envoyer les diagnostics
param logAnalyticsResourceId string = ''

// Optionnel: restreindre l'accès public (mettre true + config Private Endpoint pour prod)
@description('Si true -> publicNetworkAccess Disabled + networkAcls.defaultAction = Deny')
param restrictNetwork bool = false

// Secrets à stocker
@secure()
param jwtSecretKey string
@secure()
param mongoDbConnectionString string
@secure()
param stripeApiKey string
@secure()
param stripeWebhookSecret string
@secure()
param firebaseServiceAccountJson string
@secure()
param backOfficeApiKey string
@secure()
param facebookAppSecret string
@secure()
param altchaHmacKey string
@secure()
param downloadUrlSigningKey string
@secure()
param storageConnectionString string
// SMTP config
@secure()
param smtpUser string
@secure()
param smtpPassword string
// ── Key Vault ─────────────────────────────────────────────────
resource keyVault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: keyVaultName
  location: location
  tags: tags
  properties: {
    sku: {
      family: 'A'
      name: 'standard'
    }
    tenantId: subscription().tenantId
    enableRbacAuthorization: true   // RBAC plutôt qu'access policies (moderne)
    enableSoftDelete: true
    softDeleteRetentionInDays: 7    // minimum = 7 jours
    enabledForDeployment: false
    enabledForTemplateDeployment: false
    enabledForDiskEncryption: false
    publicNetworkAccess: (restrictNetwork ? 'Disabled' : 'Enabled')
    networkAcls: {
      defaultAction: (restrictNetwork ? 'Deny' : 'Allow')
      bypass: 'AzureServices'
    }
  }
}

// ── Diagnostic Settings (optionnel) ─────────────────────────
// Si un Log Analytics workspace resourceId est fourni, on envoie les logs et métriques
resource keyVaultDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = if (logAnalyticsResourceId != '') {
  name: '${keyVault.name}-diagnostics'
  scope: keyVault
  properties: {
    workspaceId: logAnalyticsResourceId
    logs: [
      {
        category: 'AuditEvent'
        enabled: true
        retentionPolicy: { enabled: false days: 0 }
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
        retentionPolicy: { enabled: false days: 0 }
      }
    ]
  }
}

// Ajuster network access si demandé
// (La création d'un Private Endpoint n'est pas faite ici ; activer restrictNetwork=true
// nécessite de provisionner un Private Endpoint séparément et d'ajouter des exceptions.)


// ── Secrets ───────────────────────────────────────────────────
resource secretJwt 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'jwt-secret-key'
  properties: { value: jwtSecretKey }
}

resource secretMongo 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'mongodb-connection-string'
  properties: { value: mongoDbConnectionString }
}

resource secretStripeKey 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'stripe-api-key'
  properties: { value: stripeApiKey }
}

resource secretStripeWebhook 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'stripe-webhook-secret'
  properties: { value: stripeWebhookSecret }
}

resource secretFirebase 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'firebase-service-account-json'
  properties: { value: firebaseServiceAccountJson }
}

resource secretBackOfficeKey 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'backoffice-api-key'
  properties: { value: backOfficeApiKey }
}

resource secretFacebookSecret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'facebook-app-secret'
  properties: { value: facebookAppSecret }
}

resource secretAltcha 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'altcha-hmac-key'
  properties: { value: altchaHmacKey }
}

resource secretDocumentDownloadSigningKey 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'document-download-signing-key'
  properties: { value: downloadUrlSigningKey }
}

resource secretStorage 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'storage-connection-string'
  properties: { value: storageConnectionString }
}

resource secretSmtpUser 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'smtp-user'
  properties: { value: smtpUser }
}

resource secretSmtpPassword 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: keyVault
  name: 'smtp-password'
  properties: { value: smtpPassword }
}

// ── RBAC : Key Vault Secrets User (lecture seule) ─────────────
// Role ID fixe Azure : 4633458b-17de-408a-b874-0445c86b69e6
var kvSecretsUserRoleId = '4633458b-17de-408a-b874-0445c86b69e6'

resource rbacApi 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(keyVault.id, apiPrincipalId, kvSecretsUserRoleId)
  scope: keyVault
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', kvSecretsUserRoleId)
    principalId: apiPrincipalId
    principalType: 'ServicePrincipal'
  }
}

resource rbacBilling 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(keyVault.id, billingPrincipalId, kvSecretsUserRoleId)
  scope: keyVault
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', kvSecretsUserRoleId)
    principalId: billingPrincipalId
    principalType: 'ServicePrincipal'
  }
}

resource rbacDocuments 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(keyVault.id, documentsPrincipalId, kvSecretsUserRoleId)
  scope: keyVault
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', kvSecretsUserRoleId)
    principalId: documentsPrincipalId
    principalType: 'ServicePrincipal'
  }
}

resource rbacSocial 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(keyVault.id, socialPrincipalId, kvSecretsUserRoleId)
  scope: keyVault
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', kvSecretsUserRoleId)
    principalId: socialPrincipalId
    principalType: 'ServicePrincipal'
  }
}
// NOTE: rbacBackoffice supprimé — Vue.js SWA n'a pas de Managed Identity

output keyVaultName string = keyVault.name
output keyVaultUri string = keyVault.properties.vaultUri

// URIs des secrets (référencés par les Container Apps)
output secretUriJwt string = secretJwt.properties.secretUri
output secretUriMongo string = secretMongo.properties.secretUri
output secretUriStripeKey string = secretStripeKey.properties.secretUri
output secretUriStripeWebhook string = secretStripeWebhook.properties.secretUri
output secretUriFirebase string = secretFirebase.properties.secretUri
output secretUriBackOfficeKey string = secretBackOfficeKey.properties.secretUri
output secretUriFacebookSecret string = secretFacebookSecret.properties.secretUri
output secretUriAltcha string = secretAltcha.properties.secretUri
output secretUriDocumentDownloadSigningKey string = secretDocumentDownloadSigningKey.properties.secretUri
output secretUriStorage string = secretStorage.properties.secretUri
output secretUriSmtpUser string = secretSmtpUser.properties.secretUri
output secretUriSmtpPass string = secretSmtpPassword.properties.secretUri
