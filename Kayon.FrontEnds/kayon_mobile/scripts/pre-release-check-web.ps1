param(
    [switch]$AllowDefaults
)

$ErrorActionPreference = "Stop"

function Get-EnvValue {
    param([string]$Name)
    return [Environment]::GetEnvironmentVariable($Name)
}

function Require-Env {
    param(
        [string]$Name,
        [ref]$Errors
    )

    $value = Get-EnvValue -Name $Name
    if ([string]::IsNullOrWhiteSpace($value)) {
        $Errors.Value += "Missing required variable: $Name"
        return $null
    }

    return $value.Trim()
}

function Require-HttpsUrl {
    param(
        [string]$Name,
        [string]$Value,
        [ref]$Errors
    )

    if (-not [Uri]::IsWellFormedUriString($Value, [UriKind]::Absolute)) {
        $Errors.Value += "Invalid URL for ${Name}: $Value"
        return
    }

    $uri = [Uri]$Value
    if ($uri.Scheme -ne "https") {
        $Errors.Value += "URL must be https for ${Name}: $Value"
    }
}

function Require-StartsWith {
    param(
        [string]$Name,
        [string]$Value,
        [string]$Prefix,
        [ref]$Errors
    )

    if (-not $Value.StartsWith($Prefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        $Errors.Value += "$Name must start with $Prefix"
    }
}

Write-Host "Running kayon_mobile web pre-release checks..."

$errors = @()

$apiBaseUrl = Require-Env -Name "API_BASE_URL" -Errors ([ref]$errors)
$billingBaseUrl = Require-Env -Name "BILLING_BASE_URL" -Errors ([ref]$errors)
$documentsBaseUrl = Require-Env -Name "DOCUMENTS_BASE_URL" -Errors ([ref]$errors)
$socialBaseUrl = Require-Env -Name "SOCIAL_BASE_URL" -Errors ([ref]$errors)
$stripeKey = Require-Env -Name "STRIPE_PUBLISHABLE_KEY" -Errors ([ref]$errors)

$firebaseApiKey = Require-Env -Name "FIREBASE_WEB_API_KEY" -Errors ([ref]$errors)
$firebaseAppId = Require-Env -Name "FIREBASE_WEB_APP_ID" -Errors ([ref]$errors)
$firebaseSenderId = Require-Env -Name "FIREBASE_MESSAGING_SENDER_ID" -Errors ([ref]$errors)
$firebaseProjectId = Require-Env -Name "FIREBASE_PROJECT_ID" -Errors ([ref]$errors)
$firebaseAuthDomain = Require-Env -Name "FIREBASE_AUTH_DOMAIN" -Errors ([ref]$errors)
$firebaseStorageBucket = Require-Env -Name "FIREBASE_STORAGE_BUCKET" -Errors ([ref]$errors)
$fcmWebVapidKey = Require-Env -Name "FCM_WEB_VAPID_KEY" -Errors ([ref]$errors)

if ($apiBaseUrl) { Require-HttpsUrl -Name "API_BASE_URL" -Value $apiBaseUrl -Errors ([ref]$errors) }
if ($billingBaseUrl) { Require-HttpsUrl -Name "BILLING_BASE_URL" -Value $billingBaseUrl -Errors ([ref]$errors) }
if ($documentsBaseUrl) { Require-HttpsUrl -Name "DOCUMENTS_BASE_URL" -Value $documentsBaseUrl -Errors ([ref]$errors) }
if ($socialBaseUrl) { Require-HttpsUrl -Name "SOCIAL_BASE_URL" -Value $socialBaseUrl -Errors ([ref]$errors) }

if ($documentsBaseUrl -and -not $documentsBaseUrl.EndsWith("/api", [System.StringComparison]::OrdinalIgnoreCase)) {
    $errors += "DOCUMENTS_BASE_URL should end with /api"
}

if ($socialBaseUrl -and -not $socialBaseUrl.EndsWith("/api", [System.StringComparison]::OrdinalIgnoreCase)) {
    $errors += "SOCIAL_BASE_URL should end with /api"
}

if ($stripeKey) {
    if (-not $AllowDefaults) {
        Require-StartsWith -Name "STRIPE_PUBLISHABLE_KEY" -Value $stripeKey -Prefix "pk_live_" -Errors ([ref]$errors)
    }
    else {
        if (-not ($stripeKey.StartsWith("pk_live_") -or $stripeKey.StartsWith("pk_test_"))) {
            $errors += "STRIPE_PUBLISHABLE_KEY should start with pk_live_ or pk_test_"
        }
    }
}

if ($firebaseSenderId -and -not ($firebaseSenderId -match '^[0-9]+$')) {
    $errors += "FIREBASE_MESSAGING_SENDER_ID should be numeric"
}

if ($firebaseAuthDomain -and -not $firebaseAuthDomain.Contains('.')) {
    $errors += "FIREBASE_AUTH_DOMAIN does not look valid"
}

if ($firebaseStorageBucket -and -not $firebaseStorageBucket.Contains('.')) {
    $errors += "FIREBASE_STORAGE_BUCKET does not look valid"
}

if ($fcmWebVapidKey -and $fcmWebVapidKey.Length -lt 20) {
    $errors += "FCM_WEB_VAPID_KEY looks too short"
}

if ($errors.Count -gt 0) {
    Write-Host ""
    Write-Host "Web pre-release checks failed:" -ForegroundColor Red
    foreach ($err in $errors) {
        Write-Host " - $err" -ForegroundColor Red
    }
    exit 1
}

Write-Host "All web pre-release checks passed." -ForegroundColor Green
exit 0
