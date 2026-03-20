// ── Azure Service Bus Standard ────────────────────────────────
// Remplace RabbitMQ
// Free tier Standard : 1M ops/mois, 1000 queues/topics, 5 GB stockage

param location string
param namespaceName string

resource serviceBusNamespace 'Microsoft.ServiceBus/namespaces@2022-10-01-preview' = {
  name: namespaceName
  location: location
  sku: {
    name: 'Standard'
    tier: 'Standard'
  }
  properties: {}
}

// Queue principale billing (équivalent RabbitMQ billing.notifications)
resource billingQueue 'Microsoft.ServiceBus/namespaces/queues@2022-10-01-preview' = {
  parent: serviceBusNamespace
  name: 'billing-notifications'
  properties: {
    maxSizeInMegabytes: 1024
    defaultMessageTimeToLive: 'P14D'
    deadLetteringOnMessageExpiration: true
    enablePartitioning: false
  }
}

// Topic billing.donation.* (équivalent exchange RabbitMQ)
resource billingTopic 'Microsoft.ServiceBus/namespaces/topics@2022-10-01-preview' = {
  parent: serviceBusNamespace
  name: 'billing'
  properties: {
    maxSizeInMegabytes: 1024
    defaultMessageTimeToLive: 'P14D'
    enablePartitioning: false
  }
}

resource billingDonationSubscription 'Microsoft.ServiceBus/namespaces/topics/subscriptions@2022-10-01-preview' = {
  parent: billingTopic
  name: 'billing-donation-all'
  properties: {
    deadLetteringOnMessageExpiration: true
    defaultMessageTimeToLive: 'P14D'
    maxDeliveryCount: 10
  }
}

// Authorization rule pour les apps
resource sendListenRule 'Microsoft.ServiceBus/namespaces/authorizationRules@2022-10-01-preview' = {
  parent: serviceBusNamespace
  name: 'kayon-app'
  properties: {
    rights: ['Send', 'Listen', 'Manage']
  }
}

output namespaceName string = serviceBusNamespace.name
@secure()
output connectionString string = sendListenRule.listKeys().primaryConnectionString
