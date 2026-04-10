// Module Bicep pour déployer une Azure Function App (plan Consumption) pour la purge automatique Kayon
// Utilise une identité managée et variables d'environnement pour MongoDB

param name string
param location string = resourceGroup().location
param storageAccountName string
param appInsightsName string
param mongoDbConnectionString string
param mongoDbDatabaseName string
param pendingUserMaxAgeHours int = 24

resource storage 'Microsoft.Storage/storageAccounts@2022-09-01' existing = {
  name: storageAccountName
}

resource appInsights 'Microsoft.Insights/components@2020-02-02' existing = {
  name: appInsightsName
}

// Ajout du plan d'hébergement Azure Functions (Consumption Plan)
resource functionPlan 'Microsoft.Web/serverfarms@2022-09-01' = {
  name: '${name}-plan'
  location: location
  sku: {
    name: 'Y1' // Y1 = Consumption
    tier: 'Dynamic'
  }
  kind: 'functionapp'
}

resource functionApp 'Microsoft.Web/sites@2022-09-01' = {
  name: name
  location: location
  kind: 'functionapp'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: functionPlan.id
    siteConfig: {
      appSettings: [
        {
          name: 'AzureWebJobsStorage'
          value: storage.properties.primaryEndpoints.blob
        }
        {
          name: 'FUNCTIONS_WORKER_RUNTIME'
          value: 'dotnet'
        }
        {
          name: 'MongoDb__ConnectionString'
          value: mongoDbConnectionString
        }
        {
          name: 'MongoDb__DatabaseName'
          value: mongoDbDatabaseName
        }
        {
          name: 'PendingUser__MaxAgeHours'
          value: string(pendingUserMaxAgeHours)
        }
        {
          name: 'APPINSIGHTS_INSTRUMENTATIONKEY'
          value: appInsights.properties.InstrumentationKey
        }
      ]
    }
    httpsOnly: true
  }
  dependsOn: [storage]
}

output functionAppName string = functionApp.name
output functionAppPrincipalId string = functionApp.identity.principalId
