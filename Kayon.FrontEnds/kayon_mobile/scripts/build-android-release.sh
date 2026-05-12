#!/usr/bin/env bash
set -euo pipefail

BUILD_NAME="${BUILD_NAME:-1.0.0}"
BUILD_NUMBER="${BUILD_NUMBER:-1}"
API_BASE_URL="${API_BASE_URL:-https://kayon-api.agreeablemushroom-a4831006.francecentral.azurecontainerapps.io}"
BILLING_BASE_URL="${BILLING_BASE_URL:-https://billing.kayon.fr}"
DOCUMENTS_BASE_URL="${DOCUMENTS_BASE_URL:-https://documents.kayon.fr/api}"
SOCIAL_BASE_URL="${SOCIAL_BASE_URL:-https://social.kayon.fr/api}"
STRIPE_PUBLISHABLE_KEY="${STRIPE_PUBLISHABLE_KEY:-pk_live_51TK7FNF1hvsYdS1EFJPQqwZMd10s3f4OQ3on2oXpROXIXUczDbctSlCrfrefIHBZKYZ7Fs7zvd06H7sgVPnzlfCr00gvcq8pOr}"

echo "Installing dependencies..."
flutter pub get

echo "Generating code..."
dart run build_runner build --delete-conflicting-outputs

echo "Building Android App Bundle (release)..."
flutter build appbundle --release \
  --build-name="$BUILD_NAME" \
  --build-number="$BUILD_NUMBER" \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  --dart-define=BILLING_BASE_URL="$BILLING_BASE_URL" \
  --dart-define=DOCUMENTS_BASE_URL="$DOCUMENTS_BASE_URL" \
  --dart-define=SOCIAL_BASE_URL="$SOCIAL_BASE_URL" \
  --dart-define=STRIPE_PUBLISHABLE_KEY="$STRIPE_PUBLISHABLE_KEY"

echo "AAB generated at build/app/outputs/bundle/release/app-release.aab"
