// ── Azure Cosmos DB for MongoDB (vCore) ──────────────────────
// Free tier : M0, 32 GB stockage, 1 vCore partagé
// Compatible MongoDB driver — même connection string format
// 1 cluster gratuit par subscription

param location string
param clusterName string
param tags object = {}

@secure()
param adminPassword string
param adminUsername string = 'kayon-app'

@description('Environnement cible — conditionne les règles firewall')
@allowed(['prod', 'staging'])
param env string = 'prod'

resource cosmosCluster 'Microsoft.DocumentDB/mongoClusters@2024-02-15-preview' = {
  name: clusterName
  location: location
  tags: tags
  properties: {
    administratorLogin: adminUsername
    administratorLoginPassword: adminPassword
    serverVersion: '7.0'
    nodeGroupSpecs: [
      {
        kind: 'Shard'
        nodeCount: 1
        sku: 'M0'          // Free tier
        diskSizeGB: 32
        enableHa: false    // HA non dispo sur M0
      }
    ]
  }
}

// Firewall : autoriser tous les services Azure (IPs internes 0.0.0.0 → 0.0.0.0)
// Container Apps n'ont pas d'IP fixe — ils passent par les services Azure
resource allowAzureServices 'Microsoft.DocumentDB/mongoClusters/firewallRules@2024-02-15-preview' = {
  parent: cosmosCluster
  name: 'allow-azure-services'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0'
  }
}

// Firewall ouvert pour le dev local — UNIQUEMENT en staging
// En prod, seuls les services Azure ont accès (règle ci-dessus)
// Pour accéder depuis ton poste en prod : az cosmosdb mongo cluster firewall rule create ...
resource allowAllDev 'Microsoft.DocumentDB/mongoClusters/firewallRules@2024-02-15-preview' = if (env == 'staging') {
  parent: cosmosCluster
  name: 'allow-all-dev'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '255.255.255.255'
  }
}

// Connection string format MongoDB standard
var connectionString = 'mongodb+srv://${adminUsername}:${adminPassword}@${cosmosCluster.properties.connectionString}'

output clusterName string = cosmosCluster.name
output connectionString string = connectionString
output host string = cosmosCluster.properties.connectionString
