// ── Azure Cosmos DB for MongoDB (vCore) ──────────────────────
// Free tier : M0, 32 GB stockage, 1 vCore partagé
// Compatible MongoDB driver — même connection string format
// 1 cluster gratuit par subscription

param location string
param clusterName string

@secure()
param adminPassword string
param adminUsername string = 'kayon-app'

resource cosmosCluster 'Microsoft.DocumentDB/mongoClusters@2024-02-15-preview' = {
  name: clusterName
  location: location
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

// Firewall : autoriser tous les services Azure + IPs dynamiques Container Apps
resource allowAzureServices 'Microsoft.DocumentDB/mongoClusters/firewallRules@2024-02-15-preview' = {
  parent: cosmosCluster
  name: 'allow-azure-services'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0' // 0.0.0.0 -> 0.0.0.0 = tous les services Azure
  }
}

// Pour le dev local — à supprimer en prod strict
resource allowAll 'Microsoft.DocumentDB/mongoClusters/firewallRules@2024-02-15-preview' = {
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
