// ── Azure Cosmos DB for MongoDB (vCore) ──────────────────────
// Free tier : 32 GB stockage, 1 vCore partagé
// Compatible MongoDB driver — même connection string format
// 1 cluster gratuit par subscription

param location string
param clusterName string
param tags object = {}

@secure()
param adminPassword string
param adminUsername string = 'kayonapp'

@description('Environnement cible — conditionne les règles firewall')
@allowed(['prod', 'staging'])
param env string = 'prod'

resource cosmosCluster 'Microsoft.DocumentDB/mongoClusters@2025-09-01' = {
  name: clusterName
  location: location
  tags: tags
  properties: {
    administrator: {
      userName: adminUsername
      password: adminPassword
    }
    serverVersion: '7.0'
    sharding: {
      shardCount: 1
    }
    storage: {
      sizeGb: 32
    }
    highAvailability: {
      targetMode: 'Disabled'
    }
    compute: {
      tier: 'Free'   // Free tier — 1 cluster gratuit par subscription
    }
  }
}

// Firewall : autoriser tous les services Azure (IPs internes 0.0.0.0 → 0.0.0.0)
resource allowAzureServices 'Microsoft.DocumentDB/mongoClusters/firewallRules@2025-09-01' = {
  parent: cosmosCluster
  name: 'allow-azure-services'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0'
  }
}

// Firewall ouvert pour le dev local — UNIQUEMENT en staging
// En prod, seuls les services Azure internes ont accès
resource allowAllDev 'Microsoft.DocumentDB/mongoClusters/firewallRules@2025-09-01' = if (env == 'staging') {
  parent: cosmosCluster
  name: 'allow-all-dev'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '255.255.255.255'
  }
}

// cosmosCluster.properties.connectionString peut retourner une URL complète
// On extrait juste le hostname : kayon-prod-mongo.mongocluster.cosmos.azure.com
// Format retourné : mongodb+srv://<user>:<pass>@kayon-prod-mongo.mongocluster.cosmos.azure.com/?params
var connectionStringFull = cosmosCluster.properties.connectionString
var hostOnly = split(split(connectionStringFull, '@')[1], '/')[0]
var encodedPassword = replace(replace(replace(adminPassword, '@', '%40'), '!', '%21'), '#', '%23')
var connectionString = 'mongodb+srv://${adminUsername}:${encodedPassword}@${hostOnly}/?tls=true&authMechanism=SCRAM-SHA-256&retrywrites=false&maxIdleTimeMS=120000'

output clusterName string = cosmosCluster.name
output connectionString string = connectionString
output host string = cosmosCluster.properties.connectionString
