#!/bin/bash
# ============================================================
# Déploiement infrastructure Kayon sur Azure via Bicep
# Rejouable — idempotent
#
# Prérequis :
#   az login
#   az account set --subscription "<subscription-id>"
#
# Usage :
#   bash infra/deploy.sh
#   bash infra/deploy.sh --what-if   (dry-run)
# ============================================================

set -e

RESOURCE_GROUP="rg-kayon-prod"
LOCATION="westeurope"
TEMPLATE="infra/main.bicep"
PARAMS="infra/main.bicepparam"

if [[ ! -f "$PARAMS" ]]; then
  echo "Fichier de paramètres introuvable: $PARAMS"
  exit 1
fi

if grep -Eq "^[[:space:]]*param[[:space:]]+env[[:space:]]*=[[:space:]]*'prod'[[:space:]]*$" "$PARAMS" && \
   grep -Eq "^[[:space:]]*param[[:space:]]+stripeApiKey[[:space:]]*=[[:space:]]*'sk_test_" "$PARAMS"; then
  echo "Refus du déploiement: env=prod avec Stripe test key (sk_test_) détectée dans main.bicepparam."
  exit 1
fi

# Dry-run si --what-if passé en argument
WHAT_IF=""
if [[ "$1" == "--what-if" ]]; then
  WHAT_IF="--what-if"
  echo "=== MODE DRY-RUN (what-if) ==="
fi

echo "=== Vérification Azure CLI ==="
az account show --query "{subscription:name, id:id}" -o table

echo ""
echo "=== Création du Resource Group (si inexistant) ==="
az group create \
  --name "$RESOURCE_GROUP" \
  --location "$LOCATION" \
  --output none
echo "Resource Group : $RESOURCE_GROUP ($LOCATION)"

echo ""
echo "=== Déploiement Bicep ==="
az deployment group create $WHAT_IF \
  --resource-group "$RESOURCE_GROUP" \
  --template-file "$TEMPLATE" \
  --parameters "$PARAMS" \
  --name "kayon-infra-$(date +%Y%m%d-%H%M%S)" \
  --output table

if [[ -z "$WHAT_IF" ]]; then
  echo ""
  echo "=== Outputs du déploiement ==="
  DEPLOYMENT_NAME=$(az deployment group list --resource-group $RESOURCE_GROUP --query '[0].name' -o tsv)
  az deployment group show \
    --resource-group "$RESOURCE_GROUP" \
    --name "$DEPLOYMENT_NAME" \
    --query "properties.outputs" \
    -o table

  echo ""
  echo "=== Valeurs à copier dans GitHub Secrets ==="
  OUTPUTS=$(az deployment group show \
    --resource-group "$RESOURCE_GROUP" \
    --name "$DEPLOYMENT_NAME" \
    --query "properties.outputs" -o json)

  echo "APPLICATIONINSIGHTS_CONNECTION_STRING :"
  echo $OUTPUTS | python3 -c "import sys,json; print(json.load(sys.stdin)['appInsightsConnectionString']['value'])" 2>/dev/null || echo "  → az deployment group show ... --query properties.outputs.appInsightsConnectionString.value"

  echo "APP_INSIGHTS_INSTRUMENTATION_KEY :"
  echo $OUTPUTS | python3 -c "import sys,json; print(json.load(sys.stdin)['appInsightsInstrumentationKey']['value'])" 2>/dev/null || echo "  → az deployment group show ... --query properties.outputs.appInsightsInstrumentationKey.value"

  echo "KAYON_API_URL :"
  echo $OUTPUTS | python3 -c "import sys,json; print(json.load(sys.stdin)['kayonApiUrl']['value'])" 2>/dev/null

  echo ""
  echo "=== Tokens Static Web Apps (à mettre dans GitHub Secrets) ==="
  echo "AZURE_STATIC_WEB_APPS_TOKEN_WEBSITE :"
  az staticwebapp secrets list --name "kayon-prod-website" --resource-group "$RESOURCE_GROUP" --query "properties.apiKey" -o tsv 2>/dev/null || echo "  (SWA pas encore créé)"
  echo "AZURE_STATIC_WEB_APPS_TOKEN_BACKOFFICE :"
  az staticwebapp secrets list --name "kayon-prod-backoffice" --resource-group "$RESOURCE_GROUP" --query "properties.apiKey" -o tsv 2>/dev/null || echo "  (SWA pas encore créé)"
  echo "AZURE_STATIC_WEB_APPS_TOKEN_MOBILE :"
  az staticwebapp secrets list --name "kayon-prod-mobile-web" --resource-group "$RESOURCE_GROUP" --query "properties.apiKey" -o tsv 2>/dev/null || echo "  (SWA pas encore créé)"
fi

echo ""
echo "=== Terminé ==="
