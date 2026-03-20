// ============================================================
// Kayon — Infrastructure Azure (Free Tier)
// Rejouable : az deployment group create --template-file infra/main.bicep --parameters infra/main.bicepparam
// ============================================================

targetScope = 'resourceGroup'

// ── Paramètres généraux ──────────────────────────────────────
@description('Environnement cible')
@allowed(['prod', 'staging'])
param env string = 'prod'

@description('Région Azure')
param location string = resourceGroup().location

@description('Préfixe pour tous les noms de ressources')
param appName string = 'kayon'

// ── Secrets injectés via bicepparam (jamais en dur) ──────────
@secure()
param jwtSecretKey string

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

// ── Paramètres non-secrets ───────────────────────────────────
param facebookAppId string = '929879046319728'
param stripeSuccessUrl string = 'https://kayon.app/stripe/success'
param stripeCancelUrl string = 'https://kayon.app/stripe/cancel'
param facebookRedirectUri string = 'https://kayon.app/oauth/facebook/callback'

@description('Email pour les alertes budget (obligatoire)')
param alertEmail string

@description('Seuil budget mensuel en USD avant alerte')
param budgetAlertUsd int = 10

// ── Noms des ressources ──────────────────────────────────────
var prefix = '${appName}-${env}'
var containerAppEnvName = '${prefix}-env'
var serviceBusName = '${appName}servicebus${env}'
var logAnalyticsName = '${prefix}-logs'
var appInsightsName = '${prefix}-insights'
var storageName = '${replace(appName, '-', '')}storage${env}'
var cosmosClusterName = '${prefix}-mongo'
var cosmosAdminUsername = 'kayon-app'

// ── Modules ──────────────────────────────────────────────────

module monitoring 'modules/monitoring.bicep' = {
  name: 'monitoring'
  params: {
    location: location
    logAnalyticsName: logAnalyticsName
    appInsightsName: appInsightsName
  }
}

module cosmosDb 'modules/cosmosdb.bicep' = {
  name: 'cosmosdb'
  params: {
    location: location
    clusterName: cosmosClusterName
    adminUsername: cosmosAdminUsername
    adminPassword: mongoDbAdminPassword
  }
}

module serviceBus 'modules/servicebus.bicep' = {
  name: 'servicebus'
  params: {
    location: location
    namespaceName: serviceBusName
  }
}

module storage 'modules/storage.bicep' = {
  name: 'storage'
  params: {
    location: location
    storageName: storageName
  }
}

module containerApps 'modules/container-apps.bicep' = {
  name: 'container-apps'
  params: {
    location: location
    envName: containerAppEnvName
    logAnalyticsWorkspaceId: monitoring.outputs.logAnalyticsWorkspaceId
    logAnalyticsKey: monitoring.outputs.logAnalyticsKey
    appInsightsConnectionString: monitoring.outputs.appInsightsConnectionString
    // secrets
    jwtSecretKey: jwtSecretKey
    mongoDbConnectionString: cosmosDb.outputs.connectionString
    stripeApiKey: stripeApiKey
    stripeWebhookSecret: stripeWebhookSecret
    firebaseServiceAccountJson: firebaseServiceAccountJson
    backOfficeApiKey: backOfficeApiKey
    facebookAppSecret: facebookAppSecret
    altchaHmacKey: altchaHmacKey
    serviceBusConnectionString: serviceBus.outputs.connectionString
    storageConnectionString: storage.outputs.connectionString
    // non-secrets
    facebookAppId: facebookAppId
    stripeSuccessUrl: stripeSuccessUrl
    stripeCancelUrl: stripeCancelUrl
    facebookRedirectUri: facebookRedirectUri
  }
}

module staticWebApps 'modules/static-web-apps.bicep' = {
  name: 'static-web-apps'
  params: {
    prefix: prefix
  }
}

module budget 'modules/budget.bicep' = {
  name: 'budget'
  params: {
    alertEmail: alertEmail
    budgetAmountUsd: budgetAlertUsd
  }
}

// ── Outputs ──────────────────────────────────────────────────
output containerAppEnvId string = containerApps.outputs.envId
output kayonApiUrl string = containerApps.outputs.kayonApiUrl
output kayonBillingUrl string = containerApps.outputs.kayonBillingUrl
output kayonDocumentsUrl string = containerApps.outputs.kayonDocumentsUrl
output kayonSocialUrl string = containerApps.outputs.kayonSocialUrl
output websiteSwaName string = staticWebApps.outputs.websiteName
output backofficeSwaName string = staticWebApps.outputs.backofficeName
output mobileWebSwaName string = staticWebApps.outputs.mobileWebName
output appInsightsConnectionString string = monitoring.outputs.appInsightsConnectionString
output appInsightsInstrumentationKey string = monitoring.outputs.appInsightsInstrumentationKey
output serviceBusNamespace string = serviceBus.outputs.namespaceName
output cosmosDbHost string = cosmosDb.outputs.host
