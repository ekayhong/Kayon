// ── Azure Static Web Apps (3x Free tier) ─────────────────────
// - kayon-website    : site vitrine (HTML statique)
// - kayon-backoffice : Blazor WASM
// - kayon-mobile-web : Flutter Web
// SWA Free tier — location fixe westeurope

param prefix string
param tags object = {}

// Static Web Apps — régions supportées limitées par Azure :
// westus2, centralus, eastus2, westeurope, eastasia
// westeurope est la seule option européenne disponible
var swaLocation = 'westeurope'

resource websiteSwa 'Microsoft.Web/staticSites@2023-01-01' = {
  name: '${prefix}-website'
  location: swaLocation
  tags: tags
  sku: {
    name: 'Free'
    tier: 'Free'
  }
  properties: {
    stagingEnvironmentPolicy: 'Disabled'
    allowConfigFileUpdates: true
    buildProperties: {
      skipGithubActionWorkflowGeneration: true
    }
  }
}

resource backofficeSwa 'Microsoft.Web/staticSites@2023-01-01' = {
  name: '${prefix}-backoffice'
  location: swaLocation
  tags: tags
  sku: {
    name: 'Free'
    tier: 'Free'
  }
  properties: {
    stagingEnvironmentPolicy: 'Disabled'
    allowConfigFileUpdates: true
    buildProperties: {
      skipGithubActionWorkflowGeneration: true
    }
  }
}

resource mobileWebSwa 'Microsoft.Web/staticSites@2023-01-01' = {
  name: '${prefix}-mobile-web'
  location: swaLocation
  tags: tags
  sku: {
    name: 'Free'
    tier: 'Free'
  }
  properties: {
    stagingEnvironmentPolicy: 'Disabled'
    allowConfigFileUpdates: true
    buildProperties: {
      skipGithubActionWorkflowGeneration: true
    }
  }
}

output websiteName string = websiteSwa.name
@secure()
output websiteDeployToken string = websiteSwa.listSecrets().properties.apiKey
output backofficeName string = backofficeSwa.name
@secure()
output backofficeDeployToken string = backofficeSwa.listSecrets().properties.apiKey
output mobileWebName string = mobileWebSwa.name
@secure()
output mobileWebDeployToken string = mobileWebSwa.listSecrets().properties.apiKey
