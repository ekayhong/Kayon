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
  az deployment group show \
    --resource-group "$RESOURCE_GROUP" \
    --name "$(az deployment group list --resource-group $RESOURCE_GROUP --query '[0].name' -o tsv)" \
    --query "properties.outputs" \
    -o table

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
