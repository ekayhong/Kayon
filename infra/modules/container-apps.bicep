// ── Azure Container Apps (4 services backend) ────────────────
// Free tier : 180 000 vCPU-s + 360 000 GiB-s / mois
// Consumption plan — scale to zero quand inactif
// Secrets via Key Vault + Managed Identity (pas de secrets en clair)

param location string
param envName string
param logAnalyticsWorkspaceId string
@secure()
param logAnalyticsKey string
param logAnalyticsResourceId string   // Pour les Diagnostic Settings
param appInsightsConnectionString string
param tags object = {}

// Managed Identity IDs (une par service)
param apiIdentityId string
param apiIdentityClientId string
param billingIdentityId string
param billingIdentityClientId string
param documentsIdentityId string
param documentsIdentityClientId string
param socialIdentityId string
param socialIdentityClientId string

// URIs Key Vault (format : https://<vault>.vault.azure.net/secrets/<name>/<version>)
param kvSecretUriJwt string
param kvSecretUriMongo string
param kvSecretUriStripeKey string
param kvSecretUriStripeWebhook string
param kvSecretUriFirebase string
param kvSecretUriBackOfficeKey string
param kvSecretUriFacebookSecret string
param kvSecretUriAltcha string
param kvSecretUriStorage string

// Non-secrets
param facebookAppId string
param stripeSuccessUrl string
param stripeCancelUrl string
param facebookRedirectUri string

// Image registry — GitHub Container Registry (gratuit)
param registryServer string = 'ghcr.io'
param githubOrg string = 'ekayhong'

// ── Container Apps Environment ────────────────────────────────
resource env 'Microsoft.App/managedEnvironments@2023-05-01' = {
  name: envName
  location: location
  tags: tags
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

// Secrets référencés depuis Key Vault (communs à tous les services)
var commonSecretEnv = [
  { name: 'JwtSettings__SecretKey', secretRef: 'jwt-secret-key' }
  { name: 'MongoDbSettings__ConnectionString', secretRef: 'mongodb-connection-string' }
]

// ── kayon-api ─────────────────────────────────────────────────
// minReplicas: 1 — évite le cold start sur le service principal
// Les autres services restent à 0 (scale-to-zero) pour économiser les ressources
resource kayonApi 'Microsoft.App/containerApps@2023-05-01' = {
  name: 'kayon-api'
  location: location
  tags: tags
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${apiIdentityId}': {}
    }
  }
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
        { name: 'jwt-secret-key',                keyVaultUrl: kvSecretUriJwt,          identity: apiIdentityId }
        { name: 'mongodb-connection-string',      keyVaultUrl: kvSecretUriMongo,        identity: apiIdentityId }
        { name: 'firebase-service-account-json',  keyVaultUrl: kvSecretUriFirebase,     identity: apiIdentityId }
        { name: 'backoffice-api-key',             keyVaultUrl: kvSecretUriBackOfficeKey,identity: apiIdentityId }
        { name: 'altcha-hmac-key',                keyVaultUrl: kvSecretUriAltcha,       identity: apiIdentityId }
        { name: 'storage-connection-string',      keyVaultUrl: kvSecretUriStorage,      identity: apiIdentityId }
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
          env: concat(commonEnv, [
            { name: 'AZURE_CLIENT_ID', value: apiIdentityClientId }
          ], commonSecretEnv, [
            { name: 'MongoDbSettings__DatabaseName',          value: 'kayon_db' }
            { name: 'FirebaseSettings__ServiceAccountJson',   secretRef: 'firebase-service-account-json' }
            { name: 'BackOfficeApiKey',                       secretRef: 'backoffice-api-key' }
            { name: 'Altcha__HmacKey',                        secretRef: 'altcha-hmac-key' }
            { name: 'StorageSettings__Provider',              value: 'AzureBlob' }
            { name: 'StorageSettings__AzureConnectionString', secretRef: 'storage-connection-string' }
            { name: 'StorageSettings__AzureContainer',        value: 'kayon-uploads' }
          ])
          probes: [
            {
              type: 'Startup'
              httpGet: { path: '/health', port: 8080 }
              initialDelaySeconds: 5
              periodSeconds: 5
              failureThreshold: 12   // 60s max au démarrage
            }
            {
              type: 'Readiness'
              httpGet: { path: '/health', port: 8080 }
              periodSeconds: 10
              failureThreshold: 3
            }
            {
              type: 'Liveness'
              httpGet: { path: '/health', port: 8080 }
              initialDelaySeconds: 30
              periodSeconds: 30
            }
          ]
        }
      ]
      scale: {
        // minReplicas: 0 — scale-to-zero pour rester dans le free tier
        // Cold start ~5-10s acceptable en phase de démarrage
        // Passer à 1 uniquement si le trafic justifie le coût (~$7-8/mois)
        minReplicas: 0
        maxReplicas: 2
        rules: [
          {
            name: 'http-scaling'
            http: { metadata: { concurrentRequests: '10' } }
          }
        ]
      }
    }
  }
}

// Diagnostic Settings kayon-api → Log Analytics
resource diagApi 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'diag-kayon-api'
  scope: kayonApi
  properties: {
    workspaceId: logAnalyticsResourceId
    logs: [
      {
        category: 'ContainerAppConsoleLogs'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
      {
        category: 'ContainerAppSystemLogs'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
    ]
  }
}

// ── kayon-billing ─────────────────────────────────────────────
resource kayonBilling 'Microsoft.App/containerApps@2023-05-01' = {
  name: 'kayon-billing'
  location: location
  tags: tags
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${billingIdentityId}': {}
    }
  }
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
        { name: 'jwt-secret-key',              keyVaultUrl: kvSecretUriJwt,           identity: billingIdentityId }
        { name: 'mongodb-connection-string',   keyVaultUrl: kvSecretUriMongo,         identity: billingIdentityId }
        { name: 'stripe-api-key',              keyVaultUrl: kvSecretUriStripeKey,     identity: billingIdentityId }
        { name: 'stripe-webhook-secret',       keyVaultUrl: kvSecretUriStripeWebhook, identity: billingIdentityId }
        { name: 'backoffice-api-key',          keyVaultUrl: kvSecretUriBackOfficeKey, identity: billingIdentityId }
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
          env: concat(commonEnv, [
            { name: 'AZURE_CLIENT_ID', value: billingIdentityClientId }
          ], commonSecretEnv, [
            { name: 'MongoDbSettings__DatabaseName',  value: 'kayon_billing_db' }
            { name: 'StripeSettings__ApiKey',         secretRef: 'stripe-api-key' }
            { name: 'StripeSettings__WebhookSecret',  secretRef: 'stripe-webhook-secret' }
            { name: 'StripeSettings__SuccessUrl',     value: stripeSuccessUrl }
            { name: 'StripeSettings__CancelUrl',      value: stripeCancelUrl }
            { name: 'NotificationSettings__ApiBaseUrl', value: 'https://${kayonApi.properties.configuration.ingress.fqdn}' }
            { name: 'NotificationSettings__ApiKey',   secretRef: 'backoffice-api-key' }
          ])
          probes: [
            {
              type: 'Startup'
              httpGet: { path: '/health', port: 8080 }
              initialDelaySeconds: 5
              periodSeconds: 5
              failureThreshold: 12
            }
            {
              type: 'Readiness'
              httpGet: { path: '/health', port: 8080 }
              periodSeconds: 10
              failureThreshold: 3
            }
            {
              type: 'Liveness'
              httpGet: { path: '/health', port: 8080 }
              initialDelaySeconds: 30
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
            http: { metadata: { concurrentRequests: '10' } }
          }
        ]
      }
    }
  }
}

// Diagnostic Settings kayon-billing → Log Analytics
resource diagBilling 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'diag-kayon-billing'
  scope: kayonBilling
  properties: {
    workspaceId: logAnalyticsResourceId
    logs: [
      {
        category: 'ContainerAppConsoleLogs'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
      {
        category: 'ContainerAppSystemLogs'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
    ]
  }
}

// ── kayon-documents ───────────────────────────────────────────
resource kayonDocuments 'Microsoft.App/containerApps@2023-05-01' = {
  name: 'kayon-documents'
  location: location
  tags: tags
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${documentsIdentityId}': {}
    }
  }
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
        { name: 'jwt-secret-key',            keyVaultUrl: kvSecretUriJwt,     identity: documentsIdentityId }
        { name: 'mongodb-connection-string', keyVaultUrl: kvSecretUriMongo,   identity: documentsIdentityId }
        { name: 'storage-connection-string', keyVaultUrl: kvSecretUriStorage, identity: documentsIdentityId }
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
          env: concat(commonEnv, [
            { name: 'AZURE_CLIENT_ID', value: documentsIdentityClientId }
          ], commonSecretEnv, [
            { name: 'MongoDbSettings__DatabaseName',          value: 'kayon_documents_db' }
            { name: 'StorageSettings__Provider',              value: 'AzureBlob' }
            { name: 'StorageSettings__AzureConnectionString', secretRef: 'storage-connection-string' }
            { name: 'StorageSettings__AzureContainer',        value: 'kayon-documents' }
            { name: 'DOTNET_SYSTEM_GLOBALIZATION_INVARIANT',  value: 'true' }
          ])
          probes: [
            {
              type: 'Startup'
              httpGet: { path: '/health', port: 8080 }
              initialDelaySeconds: 10
              periodSeconds: 5
              failureThreshold: 18   // 90s max — Playwright lent au démarrage
            }
            {
              type: 'Readiness'
              httpGet: { path: '/health', port: 8080 }
              periodSeconds: 10
              failureThreshold: 3
            }
            {
              type: 'Liveness'
              httpGet: { path: '/health', port: 8080 }
              initialDelaySeconds: 60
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
            http: { metadata: { concurrentRequests: '5' } }
          }
        ]
      }
    }
  }
}

// Diagnostic Settings kayon-documents → Log Analytics
resource diagDocuments 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'diag-kayon-documents'
  scope: kayonDocuments
  properties: {
    workspaceId: logAnalyticsResourceId
    logs: [
      {
        category: 'ContainerAppConsoleLogs'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
      {
        category: 'ContainerAppSystemLogs'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
    ]
  }
}

// ── kayon-social ──────────────────────────────────────────────
resource kayonSocial 'Microsoft.App/containerApps@2023-05-01' = {
  name: 'kayon-social'
  location: location
  tags: tags
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${socialIdentityId}': {}
    }
  }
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
        { name: 'jwt-secret-key',            keyVaultUrl: kvSecretUriJwt,            identity: socialIdentityId }
        { name: 'mongodb-connection-string', keyVaultUrl: kvSecretUriMongo,          identity: socialIdentityId }
        { name: 'facebook-app-secret',       keyVaultUrl: kvSecretUriFacebookSecret, identity: socialIdentityId }
        { name: 'backoffice-api-key',        keyVaultUrl: kvSecretUriBackOfficeKey,  identity: socialIdentityId }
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
          env: concat(commonEnv, [
            { name: 'AZURE_CLIENT_ID', value: socialIdentityClientId }
          ], commonSecretEnv, [
            { name: 'MongoDbSettings__DatabaseName', value: 'kayon_social_db' }
            { name: 'FacebookApp__AppId',            value: facebookAppId }
            { name: 'FacebookApp__AppSecret',        secretRef: 'facebook-app-secret' }
            { name: 'FacebookApp__RedirectUri',      value: facebookRedirectUri }
            { name: 'SuperAdminApiKey',              secretRef: 'backoffice-api-key' }
          ])
          probes: [
            {
              type: 'Startup'
              httpGet: { path: '/health', port: 8080 }
              initialDelaySeconds: 5
              periodSeconds: 5
              failureThreshold: 12
            }
            {
              type: 'Readiness'
              httpGet: { path: '/health', port: 8080 }
              periodSeconds: 10
              failureThreshold: 3
            }
            {
              type: 'Liveness'
              httpGet: { path: '/health', port: 8080 }
              initialDelaySeconds: 30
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
            http: { metadata: { concurrentRequests: '10' } }
          }
        ]
      }
    }
  }
}

// Diagnostic Settings kayon-social → Log Analytics
resource diagSocial 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'diag-kayon-social'
  scope: kayonSocial
  properties: {
    workspaceId: logAnalyticsResourceId
    logs: [
      {
        category: 'ContainerAppConsoleLogs'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
      {
        category: 'ContainerAppSystemLogs'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
        retentionPolicy: { enabled: false, days: 0 }
      }
    ]
  }
}

// ── Outputs ───────────────────────────────────────────────────
output envId string = env.id
output kayonApiUrl string = 'https://${kayonApi.properties.configuration.ingress.fqdn}'
output kayonBillingUrl string = 'https://${kayonBilling.properties.configuration.ingress.fqdn}'
output kayonDocumentsUrl string = 'https://${kayonDocuments.properties.configuration.ingress.fqdn}'
output kayonSocialUrl string = 'https://${kayonSocial.properties.configuration.ingress.fqdn}'
