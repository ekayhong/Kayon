// ============================================================
// Kayon — Infrastructure Azure (Free Tier)
// Rejouable : az deployment group create --template-file infra/main.bicep --parameters infra/main.bicepparam
// ============================================================

targetScope = 'resourceGroup'

// ── Paramètres généraux ──────────────────────────────────────
@description('Environnement cible')
@allowed(['prod', 'staging'])
param env string = 'prod'

@description('Si true -> restreindre l\'accès public au Key Vault (requires Private Endpoint)')
param restrictKeyVaultNetwork bool = false

@description('Région Azure')
param location string = resourceGroup().location

@description('Préfixe pour tous les noms de ressources')
param appName string = 'kayon'

// ── Secrets injectés via bicepparam (jamais en dur) ──────────
@secure()
param jwtSecretKey string

param mongoDbAdminUsername string = 'kayonapp'

@secure()
param mongoDbAdminPassword string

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
param ghcrPat string

@secure()
param smtpUser string

@secure()
param smtpPass string

param smtpHost string = 'ssl0.ovh.net'
param smtpPort int = 587
param smtpFrom string = 'subscription@kayon.fr'

// ── Paramètres non-secrets ───────────────────────────────────
param facebookAppId string = '929879046319728'
param stripeSuccessUrl string = 'https://kayon.app/stripe/success'
param stripeCancelUrl string = 'https://kayon.app/stripe/cancel'
param facebookRedirectUri string = 'https://kayon.app/oauth/facebook/callback'
param frontendBaseUrl string = 'https://app.kayon.fr'

@description('Email pour les alertes budget (obligatoire)')
param alertEmail string

@description('Seuil budget mensuel en USD avant alerte')
param budgetAlertUsd int = 10

// ── Noms des ressources ──────────────────────────────────────
var prefix = '${appName}-${env}'
var containerAppEnvName = '${prefix}-env'
var logAnalyticsName = '${prefix}-logs'
var appInsightsName = '${prefix}-insights'
var storageName = '${replace(appName, '-', '')}storage${env}'
var cosmosClusterName = '${prefix}-mongo'
var keyVaultName = '${appName}-kv-${env}'

// ── Tags communs — appliqués à toutes les ressources ─────────
// Permet de filtrer dans Cost Management et d'identifier les ressources Kayon
var commonTags = {
  project: appName
  environment: env
  managedBy: 'bicep'
}

// ── Modules ──────────────────────────────────────────────────

module monitoring 'modules/monitoring.bicep' = {
  name: 'monitoring'
  params: {
    location: location
    logAnalyticsName: logAnalyticsName
    appInsightsName: appInsightsName
    tags: commonTags
  }
}

module cosmosDb 'modules/cosmosdb.bicep' = {
  name: 'cosmosdb'
  params: {
    location: location
    clusterName: cosmosClusterName
    adminUsername: mongoDbAdminUsername
    adminPassword: mongoDbAdminPassword
    env: env
    tags: commonTags
  }
}

// NOTE : Service Bus supprimé — remplacé par Outbox Pattern sur MongoDB ($0/mois)
// Voir Kayon.Backend/Kayon.Api/Services/BillingEventsConsumer.cs pour l'explication complète.

module storage 'modules/storage.bicep' = {
  name: 'storage'
  params: {
    location: location
    storageName: storageName
    tags: commonTags
    allowedOrigins: [
      'https://app.kayon.fr'
      'https://www.kayon.fr'
      'http://localhost:8085'
      frontendBaseUrl
    ]
  }
}

// ── Managed Identities (avant Key Vault — on a besoin des principalIds) ──
module managedIdentity 'modules/managed-identity.bicep' = {
  name: 'managed-identity'
  params: {
    location: location
    prefix: prefix
    tags: commonTags
  }
}

// ── Key Vault (après Managed Identity — on passe les principalIds) ────────
module keyVault 'modules/keyvault.bicep' = {
  name: 'keyvault'
  params: {
    location: location
    keyVaultName: keyVaultName
    tags: commonTags
    // RBAC
    apiPrincipalId: managedIdentity.outputs.apiIdentityPrincipalId
    billingPrincipalId: managedIdentity.outputs.billingIdentityPrincipalId
    documentsPrincipalId: managedIdentity.outputs.documentsIdentityPrincipalId
    socialPrincipalId: managedIdentity.outputs.socialIdentityPrincipalId
    // Monitoring (optionnel) : resourceId du workspace Log Analytics pour activer les Diagnostic Settings
    logAnalyticsResourceId: monitoring.outputs.logAnalyticsResourceId
    // Network restriction (pass true only if Private Endpoint is configured)
    restrictNetwork: restrictKeyVaultNetwork
    // Secrets
    jwtSecretKey: jwtSecretKey
    mongoDbConnectionString: cosmosDb.outputs.connectionString
    stripeApiKey: stripeApiKey
    stripeWebhookSecret: stripeWebhookSecret
    firebaseServiceAccountJson: firebaseServiceAccountJson
    backOfficeApiKey: backOfficeApiKey
    facebookAppSecret: facebookAppSecret
    altchaHmacKey: altchaHmacKey
    downloadUrlSigningKey: downloadUrlSigningKey
    storageConnectionString: storage.outputs.connectionString
    // SMTP secrets (host, port, from go to Container Apps, not Key Vault)
    smtpUser: smtpUser
    smtpPassword: smtpPass
    // Network restriction (pass true only if Private Endpoint is configured)
    restrictNetwork: restrictKeyVaultNetwork
  }
}

// ── Container Apps (après Key Vault — on passe les URIs des secrets) ─────
module containerApps 'modules/container-apps.bicep' = {
  name: 'container-apps'
  params: {
    location: location
    envName: containerAppEnvName
    logAnalyticsWorkspaceId: monitoring.outputs.logAnalyticsWorkspaceId
    logAnalyticsKey: monitoring.outputs.logAnalyticsKey
    appInsightsConnectionString: monitoring.outputs.appInsightsConnectionString
    tags: commonTags
    // Managed Identities
    apiIdentityId: managedIdentity.outputs.apiIdentityId
    apiIdentityClientId: managedIdentity.outputs.apiIdentityClientId
    billingIdentityId: managedIdentity.outputs.billingIdentityId
    billingIdentityClientId: managedIdentity.outputs.billingIdentityClientId
    documentsIdentityId: managedIdentity.outputs.documentsIdentityId
    documentsIdentityClientId: managedIdentity.outputs.documentsIdentityClientId
    socialIdentityId: managedIdentity.outputs.socialIdentityId
    socialIdentityClientId: managedIdentity.outputs.socialIdentityClientId
    // backoffice supprimé des Container Apps — déployé sur SWA
    // URIs Key Vault
    kvSecretUriJwt: keyVault.outputs.secretUriJwt
    kvSecretUriMongo: keyVault.outputs.secretUriMongo
    kvSecretUriStripeKey: keyVault.outputs.secretUriStripeKey
    kvSecretUriStripeWebhook: keyVault.outputs.secretUriStripeWebhook
    kvSecretUriFirebase: keyVault.outputs.secretUriFirebase
    kvSecretUriBackOfficeKey: keyVault.outputs.secretUriBackOfficeKey
    kvSecretUriFacebookSecret: keyVault.outputs.secretUriFacebookSecret
    kvSecretUriAltcha: keyVault.outputs.secretUriAltcha
    kvSecretUriDocumentDownloadSigningKey: keyVault.outputs.secretUriDocumentDownloadSigningKey
    kvSecretUriStorage: keyVault.outputs.secretUriStorage
    // SMTP secrets
    kvSecretUriSmtpUser: keyVault.outputs.secretUriSmtpUser
    kvSecretUriSmtpPass: keyVault.outputs.secretUriSmtpPass
    smtpHost: smtpHost
    smtpPort: smtpPort
    smtpFrom: smtpFrom
    // Non-secrets
    facebookAppId: facebookAppId
    stripeSuccessUrl: stripeSuccessUrl
    stripeCancelUrl: stripeCancelUrl
    facebookRedirectUri: facebookRedirectUri
    // GHCR registry
    ghcrUsername: 'ekayhong'
    ghcrPat: ghcrPat
  }
}

module staticWebApps 'modules/static-web-apps.bicep' = {
  name: 'static-web-apps'
  params: {
    prefix: prefix
    tags: commonTags
  }
}

module budget 'modules/budget.bicep' = {
  name: 'budget'
  params: {
    alertEmail: alertEmail
    budgetAmountUsd: budgetAlertUsd
  }
}

module functionApp 'modules/function-app.bicep' = {
  name: 'function-app'
  params: {
    name: '${prefix}-purge-func'
    location: location
    storageAccountName: storageName
    appInsightsName: appInsightsName
    mongoDbConnectionString: cosmosDb.outputs.connectionString
    mongoDbDatabaseName: 'kayon' // adapte si besoin
    pendingUserMaxAgeHours: 24
  }
}

// ── Outputs ──────────────────────────────────────────────────
output containerAppEnvId string = containerApps.outputs.envId
output kayonApiUrl string = containerApps.outputs.kayonApiUrl
output kayonBillingUrl string = containerApps.outputs.kayonBillingUrl
output kayonDocumentsUrl string = containerApps.outputs.kayonDocumentsUrl
output kayonSocialUrl string = containerApps.outputs.kayonSocialUrl
output websiteSwaName string = staticWebApps.outputs.websiteName
output mobileWebSwaName string = staticWebApps.outputs.mobileWebName
output kayonBackofficeSwaName string = staticWebApps.outputs.backofficeName
output appInsightsConnectionString string = monitoring.outputs.appInsightsConnectionString
output appInsightsInstrumentationKey string = monitoring.outputs.appInsightsInstrumentationKey
output cosmosDbHost string = cosmosDb.outputs.host
output mongoDbConnectionString string = cosmosDb.outputs.connectionString
output keyVaultUri string = keyVault.outputs.keyVaultUri
