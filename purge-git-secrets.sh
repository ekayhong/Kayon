#!/bin/bash
# ============================================================
# SCRIPT DE PURGE DES SECRETS DE L'HISTORIQUE GIT
# ============================================================
# Prérequis : git-filter-repo
#   pip install git-filter-repo
#   ou : brew install git-filter-repo
#
# ATTENTION : Ce script réécrit l'historique git.
# Tous les collaborateurs devront faire un fresh clone après.
# ============================================================

set -e

echo "=== Vérification de git-filter-repo ==="
if ! command -v git-filter-repo &> /dev/null; then
    echo "ERREUR: git-filter-repo n'est pas installé."
    echo "Installer avec : pip install git-filter-repo"
    exit 1
fi

echo "=== Backup de sécurité ==="
BACKUP_DIR="../kayon-backup-$(date +%Y%m%d-%H%M%S)"
echo "Création du backup dans $BACKUP_DIR ..."
cp -r . "$BACKUP_DIR"
echo "Backup créé : $BACKUP_DIR"

echo ""
echo "=== Purge des fichiers sensibles de l'historique ==="

# Supprimer les fichiers qui ne doivent JAMAIS avoir été commités
git filter-repo --force \
  --path Kayon.Backend/.env --invert-paths

git filter-repo --force \
  --path Kayon.FrontEnds/Kayon.BackOffice/.env --invert-paths

# Remplacer les secrets dans les fichiers qui restent dans le repo
# (appsettings avec vraies valeurs dans l'historique)
echo ""
echo "=== Remplacement des secrets dans l'historique ==="

# Firebase private key
git filter-repo --force \
  --replace-text <(echo "-----BEGIN PRIVATE KEY-----==>REDACTED_PRIVATE_KEY")

# Stripe API key réelle
git filter-repo --force \
  --replace-text <(echo "REDACTED_STRIPE_KEY==>REDACTED_STRIPE_KEY")

# Stripe webhook secret réel
git filter-repo --force \
  --replace-text <(echo "whsec_hQZdWcswUvjhSAdYJukHRUpAYDY13Kve==>REDACTED_WEBHOOK_SECRET")

# JWT Secret key réelle
git filter-repo --force \
  --replace-text <(echo "REDACTED_JWT_SECRET==>REDACTED_JWT_SECRET")

# Facebook App Secret
git filter-repo --force \
  --replace-text <(echo "33dc937efa5908b92df298e8d04d83f1==>REDACTED_FB_SECRET")

# BackOffice API Key
git filter-repo --force \
  --replace-text <(echo "ca2c96cf9d5854fbeeab8141f85e5d6c3d9af64a10378c73a089cbf1fbf2ac40==>REDACTED_BACKOFFICE_KEY")

# Application Insights Instrumentation Key
git filter-repo --force \
  --replace-text <(echo "9b550628-4fdb-4c75-8a1e-1767921cd9b9==>REDACTED_APP_INSIGHTS_KEY")

# Azure ClientSecret BackOffice
git filter-repo --force \
  --replace-text <(echo "ImR8Q~oGFjNpd5~biCG_0NXy3IkRccdAB6vZ6cUI==>REDACTED_CLIENT_SECRET")

# Firebase API keys
git filter-repo --force \
  --replace-text <(echo "AIzaSyBnDlzJo0ndpOZZvSshSoRSMkwBZab2cOs==>REDACTED_FIREBASE_API_KEY")

git filter-repo --force \
  --replace-text <(echo "AIzaSyD1ceu_ufqy2ADBUmyKm-k7Du_4LwJ6dKc==>REDACTED_FIREBASE_API_KEY")

# MongoDB passwords dans appsettings.Production.json
git filter-repo --force \
  --replace-text <(echo "mongodb://admin:password123@==>mongodb://REDACTED_USER:REDACTED_PASS@")

echo ""
echo "=== Nettoyage du repo ==="
git reflog expire --expire=now --all
git gc --prune=now --aggressive

echo ""
echo "=== TERMINÉ ==="
echo ""
echo "PROCHAINES ÉTAPES OBLIGATOIRES :"
echo "1. Vérifier que les secrets sont bien purgés :"
echo "   git log --all --full-history -- Kayon.Backend/.env"
echo ""
echo "2. Force push sur toutes les branches :"
echo "   git push origin --force --all"
echo "   git push origin --force --tags"
echo ""
echo "3. IMPORTANT : Révoquer et régénérer TOUS les secrets exposés :"
echo "   - Stripe : https://dashboard.stripe.com/apikeys"
echo "   - Firebase : https://console.firebase.google.com/ > Service Accounts"
echo "   - Facebook : https://developers.facebook.com/"
echo "   - Azure App Insights : Régénérer la clé d'instrumentation"
echo "   - JWT Secret : Générer une nouvelle clé (openssl rand -base64 64)"
echo ""
echo "4. Demander à tous les collaborateurs de faire un fresh clone"
