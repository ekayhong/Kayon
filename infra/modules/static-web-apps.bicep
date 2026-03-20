// ── Azure Static Web Apps (3x Free tier) ─────────────────────
// - kayon-website  : site vitrine (HTML statique)
// - kayon-backoffice : Blazor WASM
// - kayon-mobile-web : Flutter Web

param location string
param prefix string

// Les SWA Free tier ne supportent que ces régions
var swaLocation = 'westeurope'

resource websiteSwa 'Microsoft.Web/staticSites@2023-01-01' = {
  name: '${prefix}-website'
  location: swaLocation
  sku: {
    name: 'Free'
    tier: 'Free'
  }
  properties: {
    stagingEnvironmentPolicy: 'Disabled'
    allowConfigFileUpdates: true
    buildProperties: {
      skipGithubActionWorkflowGeneration: true // on gère nos propres workflows
    }
  }
}

resource backofficeSwa 'Microsoft.Web/staticSites@2023-01-01' = {
  name: '${prefix}-backoffice'
  location: swaLocation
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
output websiteDeployToken string = websiteSwa.listSecrets().properties.apiKey
output backofficeName string = backofficeSwa.name
output backofficeDeployToken string = backofficeSwa.listSecrets().properties.apiKey
output mobileWebName string = mobileWebSwa.name
output mobileWebDeployToken string = mobileWebSwa.listSecrets().properties.apiKey
