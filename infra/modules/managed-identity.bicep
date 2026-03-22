// ── Managed Identity ─────────────────────────────────────────
// Une identité par service backend — accès Key Vault sans credentials

param location string
param prefix string
param tags object = {}

// Une identité par Container App
resource identityApi 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-id-api'
  location: location
  tags: tags
}

resource identityBilling 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-id-billing'
  location: location
  tags: tags
}

resource identityDocuments 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-id-documents'
  location: location
  tags: tags
}

resource identitySocial 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-id-social'
  location: location
  tags: tags
}

resource identityBackoffice 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-id-backoffice'
  location: location
  tags: tags
}

output apiIdentityId string = identityApi.id
output apiIdentityClientId string = identityApi.properties.clientId
output apiIdentityPrincipalId string = identityApi.properties.principalId

output billingIdentityId string = identityBilling.id
output billingIdentityClientId string = identityBilling.properties.clientId
output billingIdentityPrincipalId string = identityBilling.properties.principalId

output documentsIdentityId string = identityDocuments.id
output documentsIdentityClientId string = identityDocuments.properties.clientId
output documentsIdentityPrincipalId string = identityDocuments.properties.principalId

output socialIdentityId string = identitySocial.id
output socialIdentityClientId string = identitySocial.properties.clientId
output socialIdentityPrincipalId string = identitySocial.properties.principalId

output backofficeIdentityId string = identityBackoffice.id
output backofficeIdentityClientId string = identityBackoffice.properties.clientId
output backofficeIdentityPrincipalId string = identityBackoffice.properties.principalId
