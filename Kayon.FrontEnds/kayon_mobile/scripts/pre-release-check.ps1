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

Write-Host "Running kayon_mobile pre-release checks..."

$errors = @()

$apiBaseUrl = Require-Env -Name "API_BASE_URL" -Errors ([ref]$errors)
$billingBaseUrl = Require-Env -Name "BILLING_BASE_URL" -Errors ([ref]$errors)
$documentsBaseUrl = Require-Env -Name "DOCUMENTS_BASE_URL" -Errors ([ref]$errors)
$socialBaseUrl = Require-Env -Name "SOCIAL_BASE_URL" -Errors ([ref]$errors)
$stripeKey = Require-Env -Name "STRIPE_PUBLISHABLE_KEY" -Errors ([ref]$errors)

$keystoreBase64 = Require-Env -Name "ANDROID_KEYSTORE_BASE64" -Errors ([ref]$errors)
$keystorePassword = Require-Env -Name "ANDROID_KEYSTORE_PASSWORD" -Errors ([ref]$errors)
$keyAlias = Require-Env -Name "ANDROID_KEY_ALIAS" -Errors ([ref]$errors)
$keyPassword = Require-Env -Name "ANDROID_KEY_PASSWORD" -Errors ([ref]$errors)
$playServiceJson = Require-Env -Name "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON" -Errors ([ref]$errors)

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

if ($playServiceJson -and -not $playServiceJson.Contains('"type"')) {
    $errors += "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON does not look like a valid JSON key"
}

if ($errors.Count -gt 0) {
    Write-Host ""
    Write-Host "Pre-release checks failed:" -ForegroundColor Red
    foreach ($err in $errors) {
        Write-Host " - $err" -ForegroundColor Red
    }
    exit 1
}

Write-Host "All pre-release checks passed." -ForegroundColor Green
exit 0
