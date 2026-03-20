// ── Azure Container Apps (4 services backend) ────────────────
// Free tier : 180 000 vCPU-s + 360 000 GiB-s / mois
// Consumption plan — scale to zero quand inactif

param location string
param envName string
param logAnalyticsWorkspaceId string
@secure()
param logAnalyticsKey string
param appInsightsConnectionString string

// Secrets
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
param serviceBusConnectionString string
@secure()
param storageConnectionString string

// Non-secrets
param facebookAppId string
param stripeSuccessUrl string
param stripeCancelUrl string
param facebookRedirectUri string

// Image registry — GitHub Container Registry (gratuit)
// Format : ghcr.io/<github-org>/<image>:latest
param registryServer string = 'ghcr.io'
param githubOrg string = 'REPLACE_ME_GITHUB_ORG'

// ── Container Apps Environment ────────────────────────────────
resource env 'Microsoft.App/managedEnvironments@2023-05-01' = {
  name: envName
  location: location
  properties: {
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: logAnalyticsWorkspaceId
        sharedKey: logAnalyticsKey
      }
    }
  }
}

// ── Variables communes ────────────────────────────────────────
var commonEnv = [
  { name: 'ASPNETCORE_ENVIRONMENT', value: 'Production' }
  { name: 'ASPNETCORE_URLS', value: 'http://+:8080' }
  { name: 'ApplicationInsights__ConnectionString', value: appInsightsConnectionString }
  { name: 'JwtSettings__Issuer', value: 'Kayon.Api' }
  { name: 'JwtSettings__Audience', value: 'Kayon.Mobile' }
  { name: 'JwtSettings__ExpirationInMinutes', value: '60' }
  { name: 'JwtSettings__RefreshTokenExpirationInDays', value: '7' }
]

var commonSecretEnv = [
  { name: 'JwtSettings__SecretKey', secretRef: 'jwt-secret-key' }
  { name: 'MongoDbSettings__ConnectionString', secretRef: 'mongodb-connection-string' }
]

// ── kayon-api ─────────────────────────────────────────────────
resource kayonApi 'Microsoft.App/containerApps@2023-05-01' = {
  name: 'kayon-api'
  location: location
  properties: {
    managedEnvironmentId: env.id
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        targetPort: 8080
        transport: 'http'
        corsPolicy: {
          allowedOrigins: ['*']
          allowedMethods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS']
          allowedHeaders: ['*']
        }
      }
      secrets: [
        { name: 'jwt-secret-key', value: jwtSecretKey }
        { name: 'mongodb-connection-string', value: mongoDbConnectionString }
        { name: 'firebase-service-account-json', value: firebaseServiceAccountJson }
        { name: 'backoffice-api-key', value: backOfficeApiKey }
        { name: 'altcha-hmac-key', value: altchaHmacKey }
        { name: 'servicebus-connection-string', value: serviceBusConnectionString }
        { name: 'storage-connection-string', value: storageConnectionString }
      ]
    }
    template: {
      containers: [
        {
          name: 'kayon-api'
          image: '${registryServer}/${githubOrg}/kayon-api:latest'
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: concat(commonEnv, commonSecretEnv, [
            { name: 'MongoDbSettings__DatabaseName', value: 'kayon_db' }
            { name: 'FirebaseSettings__ServiceAccountJson', secretRef: 'firebase-service-account-json' }
            { name: 'BackOfficeApiKey', secretRef: 'backoffice-api-key' }
            { name: 'Altcha__HmacKey', secretRef: 'altcha-hmac-key' }
            { name: 'StorageSettings__Provider', value: 'AzureBlob' }
            { name: 'StorageSettings__AzureConnectionString', secretRef: 'storage-connection-string' }
            { name: 'StorageSettings__AzureContainer', value: 'kayon-uploads' }
            { name: 'RabbitMqSettings__ConnectionString', secretRef: 'servicebus-connection-string' }
          ])
          probes: [
            {
              type: 'Liveness'
              httpGet: {
                path: '/health'
                port: 8080
              }
              initialDelaySeconds: 15
              periodSeconds: 30
            }
          ]
        }
      ]
      scale: {
        minReplicas: 0
        maxReplicas: 2
        rules: [
          {
            name: 'http-scaling'
            http: {
              metadata: {
                concurrentRequests: '10'
              }
            }
          }
        ]
      }
    }
  }
}

// ── kayon-billing ─────────────────────────────────────────────
resource kayonBilling 'Microsoft.App/containerApps@2023-05-01' = {
  name: 'kayon-billing'
  location: location
  properties: {
    managedEnvironmentId: env.id
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        targetPort: 8080
        transport: 'http'
      }
      secrets: [
        { name: 'jwt-secret-key', value: jwtSecretKey }
        { name: 'mongodb-connection-string', value: mongoDbConnectionString }
        { name: 'stripe-api-key', value: stripeApiKey }
        { name: 'stripe-webhook-secret', value: stripeWebhookSecret }
        { name: 'backoffice-api-key', value: backOfficeApiKey }
        { name: 'servicebus-connection-string', value: serviceBusConnectionString }
      ]
    }
    template: {
      containers: [
        {
          name: 'kayon-billing'
          image: '${registryServer}/${githubOrg}/kayon-billing:latest'
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: concat(commonEnv, commonSecretEnv, [
            { name: 'MongoDbSettings__DatabaseName', value: 'kayon_billing_db' }
            { name: 'StripeSettings__ApiKey', secretRef: 'stripe-api-key' }
            { name: 'StripeSettings__WebhookSecret', secretRef: 'stripe-webhook-secret' }
            { name: 'StripeSettings__SuccessUrl', value: stripeSuccessUrl }
            { name: 'StripeSettings__CancelUrl', value: stripeCancelUrl }
            { name: 'NotificationSettings__ApiBaseUrl', value: 'https://${kayonApi.properties.configuration.ingress.fqdn}' }
            { name: 'NotificationSettings__ApiKey', secretRef: 'backoffice-api-key' }
            { name: 'RabbitMqSettings__ConnectionString', secretRef: 'servicebus-connection-string' }
          ])
          probes: [
            {
              type: 'Liveness'
              httpGet: {
                path: '/health'
                port: 8080
              }
              initialDelaySeconds: 15
              periodSeconds: 30
            }
          ]
        }
      ]
      scale: {
        minReplicas: 0
        maxReplicas: 2
        rules: [
          {
            name: 'http-scaling'
            http: {
              metadata: {
                concurrentRequests: '10'
              }
            }
          }
        ]
      }
    }
  }
}

// ── kayon-documents ───────────────────────────────────────────
resource kayonDocuments 'Microsoft.App/containerApps@2023-05-01' = {
  name: 'kayon-documents'
  location: location
  properties: {
    managedEnvironmentId: env.id
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        targetPort: 8080
        transport: 'http'
      }
      secrets: [
        { name: 'jwt-secret-key', value: jwtSecretKey }
        { name: 'mongodb-connection-string', value: mongoDbConnectionString }
        { name: 'storage-connection-string', value: storageConnectionString }
      ]
    }
    template: {
      containers: [
        {
          name: 'kayon-documents'
          image: '${registryServer}/${githubOrg}/kayon-documents:latest'
          resources: {
            cpu: json('0.5')   // Playwright a besoin de plus
            memory: '1Gi'
          }
          env: concat(commonEnv, commonSecretEnv, [
            { name: 'MongoDbSettings__DatabaseName', value: 'kayon_documents_db' }
            { name: 'StorageSettings__Provider', value: 'AzureBlob' }
            { name: 'StorageSettings__AzureConnectionString', secretRef: 'storage-connection-string' }
            { name: 'StorageSettings__AzureContainer', value: 'kayon-documents' }
            { name: 'DOTNET_SYSTEM_GLOBALIZATION_INVARIANT', value: 'true' }
          ])
          probes: [
            {
              type: 'Liveness'
              httpGet: {
                path: '/health'
                port: 8080
              }
              initialDelaySeconds: 40  // Playwright prend du temps au démarrage
              periodSeconds: 30
            }
          ]
        }
      ]
      scale: {
        minReplicas: 0
        maxReplicas: 2
        rules: [
          {
            name: 'http-scaling'
            http: {
              metadata: {
                concurrentRequests: '5'
              }
            }
          }
        ]
      }
    }
  }
}

// ── kayon-social ──────────────────────────────────────────────
resource kayonSocial 'Microsoft.App/containerApps@2023-05-01' = {
  name: 'kayon-social'
  location: location
  properties: {
    managedEnvironmentId: env.id
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        targetPort: 8080
        transport: 'http'
      }
      secrets: [
        { name: 'jwt-secret-key', value: jwtSecretKey }
        { name: 'mongodb-connection-string', value: mongoDbConnectionString }
        { name: 'facebook-app-secret', value: facebookAppSecret }
        { name: 'backoffice-api-key', value: backOfficeApiKey }
      ]
    }
    template: {
      containers: [
        {
          name: 'kayon-social'
          image: '${registryServer}/${githubOrg}/kayon-social:latest'
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
          env: concat(commonEnv, commonSecretEnv, [
            { name: 'MongoDbSettings__DatabaseName', value: 'kayon_social_db' }
            { name: 'FacebookApp__AppId', value: facebookAppId }
            { name: 'FacebookApp__AppSecret', secretRef: 'facebook-app-secret' }
            { name: 'FacebookApp__RedirectUri', value: facebookRedirectUri }
            { name: 'SuperAdminApiKey', secretRef: 'backoffice-api-key' }
          ])
          probes: [
            {
              type: 'Liveness'
              httpGet: {
                path: '/health'
                port: 8080
              }
              initialDelaySeconds: 15
              periodSeconds: 30
            }
          ]
        }
      ]
      scale: {
        minReplicas: 0
        maxReplicas: 2
        rules: [
          {
            name: 'http-scaling'
            http: {
              metadata: {
                concurrentRequests: '10'
              }
            }
          }
        ]
      }
    }
  }
}

// ── Outputs ───────────────────────────────────────────────────
output envId string = env.id
output kayonApiUrl string = 'https://${kayonApi.properties.configuration.ingress.fqdn}'
output kayonBillingUrl string = 'https://${kayonBilling.properties.configuration.ingress.fqdn}'
output kayonDocumentsUrl string = 'https://${kayonDocuments.properties.configuration.ingress.fqdn}'
output kayonSocialUrl string = 'https://${kayonSocial.properties.configuration.ingress.fqdn}'
