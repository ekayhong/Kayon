param(
    [string]$BuildName = "1.0.0",
    [int]$BuildNumber = 1,
    [string]$ApiBaseUrl = "https://kayon-api.agreeablemushroom-a4831006.francecentral.azurecontainerapps.io",
    [string]$BillingBaseUrl = "https://billing.kayon.fr",
    [string]$DocumentsBaseUrl = "https://documents.kayon.fr/api",
    [string]$SocialBaseUrl = "https://social.kayon.fr/api",
    [string]$StripePublishableKey = "pk_live_51TK7FNF1hvsYdS1EFJPQqwZMd10s3f4OQ3on2oXpROXIXUczDbctSlCrfrefIHBZKYZ7Fs7zvd06H7sgVPnzlfCr00gvcq8pOr"
)

$ErrorActionPreference = "Stop"

Write-Host "Installing dependencies..."
flutter pub get
if ($LASTEXITCODE -ne 0) { throw "flutter pub get failed with exit code $LASTEXITCODE" }

Write-Host "Generating code..."
dart run build_runner build --delete-conflicting-outputs
if ($LASTEXITCODE -ne 0) { throw "build_runner failed with exit code $LASTEXITCODE" }

Write-Host "Building Android App Bundle (release)..."
flutter build appbundle --release `
    --build-name=$BuildName `
    --build-number=$BuildNumber `
    --dart-define=API_BASE_URL=$ApiBaseUrl `
    --dart-define=BILLING_BASE_URL=$BillingBaseUrl `
    --dart-define=DOCUMENTS_BASE_URL=$DocumentsBaseUrl `
    --dart-define=SOCIAL_BASE_URL=$SocialBaseUrl `
    --dart-define=STRIPE_PUBLISHABLE_KEY=$StripePublishableKey
if ($LASTEXITCODE -ne 0) { throw "flutter build appbundle failed with exit code $LASTEXITCODE" }

Write-Host "AAB generated at build/app/outputs/bundle/release/app-release.aab"
