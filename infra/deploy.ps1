# ============================================================
# Déploiement infrastructure Kayon sur Azure via Bicep
# Rejouable — idempotent
#
# Prérequis :
#   az login
#   az account set --subscription "<subscription-id>"
#
# Usage :
#   .\infra\deploy.ps1
#   .\infra\deploy.ps1 -WhatIf   (dry-run)
# ============================================================

param(
    [switch]$WhatIf
)

$ErrorActionPreference = "Stop"

$RESOURCE_GROUP = "rg-kayon-prod"
$LOCATION       = "francecentral"
$SCRIPT_DIR     = Split-Path -Parent $MyInvocation.MyCommand.Path
$ROOT_DIR       = Split-Path -Parent $SCRIPT_DIR
$TEMPLATE       = Join-Path $SCRIPT_DIR "main.bicep"
$PARAMS         = Join-Path $SCRIPT_DIR "main.bicepparam"
$TIMESTAMP      = Get-Date -Format "yyyyMMdd-HHmmss"
$DEPLOYMENT_NAME = "kayon-infra-$TIMESTAMP"

if (-not (Test-Path $PARAMS)) {
    throw "Fichier de paramètres introuvable: $PARAMS"
}

$paramsContent = Get-Content -Path $PARAMS -Raw
$isProd = $paramsContent -match "(?im)^\s*param\s+env\s*=\s*'prod'\s*$"
$usesStripeTestKey = $paramsContent -match "(?im)^\s*param\s+stripeApiKey\s*=\s*'sk_test_"

if ($isProd -and $usesStripeTestKey) {
    throw "Refus du déploiement: env=prod avec Stripe test key (sk_test_) détectée dans main.bicepparam."
}

if ($WhatIf) {
    Write-Host "=== MODE DRY-RUN (what-if) ===" -ForegroundColor Cyan
}

Write-Host "`n=== Vérification Azure CLI ===" -ForegroundColor Cyan
az account show --query "{subscription:name, id:id}" -o table

Write-Host "`n=== Création du Resource Group (si inexistant) ===" -ForegroundColor Cyan
az group create --name $RESOURCE_GROUP --location $LOCATION --output none
Write-Host "Resource Group : $RESOURCE_GROUP ($LOCATION)"

Write-Host "`n=== Déploiement Bicep ===" -ForegroundColor Cyan

if ($WhatIf) {
    az deployment group create `
        --what-if `
        --resource-group $RESOURCE_GROUP `
        --template-file $TEMPLATE `
        --parameters $PARAMS `
        --name $DEPLOYMENT_NAME
} else {
    az deployment group create `
        --resource-group $RESOURCE_GROUP `
        --template-file $TEMPLATE `
        --parameters $PARAMS `
        --name $DEPLOYMENT_NAME `
        --output table

    Write-Host "`n=== Outputs du déploiement ===" -ForegroundColor Cyan
    $outputs = az deployment group show `
        --resource-group $RESOURCE_GROUP `
        --name $DEPLOYMENT_NAME `
        --query "properties.outputs" -o json | ConvertFrom-Json

    Write-Host "`n=== Valeurs a copier dans GitHub Secrets ===" -ForegroundColor Yellow
    Write-Host "APPLICATIONINSIGHTS_CONNECTION_STRING :"
    Write-Host "  $($outputs.appInsightsConnectionString.value)"
    Write-Host "APP_INSIGHTS_INSTRUMENTATION_KEY :"
    Write-Host "  $($outputs.appInsightsInstrumentationKey.value)"
    Write-Host "KAYON_API_URL :"
    Write-Host "  $($outputs.kayonApiUrl.value)"
    Write-Host "KAYON_BILLING_URL :"
    Write-Host "  $($outputs.kayonBillingUrl.value)"
    Write-Host "KAYON_DOCUMENTS_URL :"
    Write-Host "  $($outputs.kayonDocumentsUrl.value)"
    Write-Host "KAYON_SOCIAL_URL :"
    Write-Host "  $($outputs.kayonSocialUrl.value)"
    Write-Host "MONGODB_CONNECTION_STRING :"
    Write-Host "  $($outputs.mongoDbConnectionString.value)"

    Write-Host "`n=== Tokens Static Web Apps (a copier dans GitHub Secrets) ===" -ForegroundColor Yellow
    Write-Host "AZURE_STATIC_WEB_APPS_TOKEN_WEBSITE :"
    az staticwebapp secrets list --name "kayon-prod-website" --resource-group $RESOURCE_GROUP --query "properties.apiKey" -o tsv 2>$null
    Write-Host "AZURE_STATIC_WEB_APPS_TOKEN_BACKOFFICE :"
    az staticwebapp secrets list --name "kayon-prod-backoffice" --resource-group $RESOURCE_GROUP --query "properties.apiKey" -o tsv 2>$null
    Write-Host "AZURE_STATIC_WEB_APPS_TOKEN_MOBILE :"
    az staticwebapp secrets list --name "kayon-prod-mobile-web" --resource-group $RESOURCE_GROUP --query "properties.apiKey" -o tsv 2>$null
}

Write-Host "`n=== Terminé ===" -ForegroundColor Green
