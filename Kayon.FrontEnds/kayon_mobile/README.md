# kayon_mobile

Multiplatform real estate front-end (web-first) with clean architecture, reusable components, and demo data.

## Quick start

1) Install dependencies:

```
flutter pub get
```

2) Run on web:

```
flutter run -d chrome
```

3) Run on mobile:

```
flutter run -d ios
flutter run -d android
```

## API base URLs by platform

You can override backend URLs with `--dart-define` globally or per platform.

Global overrides:

```
--dart-define=API_BASE_URL=http://localhost:8080
--dart-define=BILLING_BASE_URL=http://localhost:8081
--dart-define=DOCUMENTS_BASE_URL=http://localhost:8083/api
--dart-define=SOCIAL_BASE_URL=http://localhost:8084/api
--dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_xxx_or_pk_live_xxx
```

Per-platform overrides (recommended):

```
--dart-define=API_BASE_URL_WEB=http://localhost:8080
--dart-define=API_BASE_URL_ANDROID=http://10.0.2.2:8080
--dart-define=API_BASE_URL_IOS=http://localhost:8080
```

Example (web):

```
flutter run -d chrome \
	--dart-define=API_BASE_URL_WEB=http://localhost:8080 \
	--dart-define=BILLING_BASE_URL_WEB=http://localhost:8081 \
	--dart-define=DOCUMENTS_BASE_URL_WEB=http://localhost:8083/api \
	--dart-define=SOCIAL_BASE_URL_WEB=http://localhost:8084/api
```

## Azure configuration

Use public HTTPS endpoints for Azure environments.

Example endpoints:

- API: `https://api.kayon.fr`
- Billing: `https://billing.kayon.fr`
- Documents: `https://documents.kayon.fr/api`
- Social: `https://social.kayon.fr/api`

Web release build for Azure:

```
flutter build web --release \
	--dart-define=API_BASE_URL_WEB=https://api.kayon.fr \
	--dart-define=BILLING_BASE_URL_WEB=https://billing.kayon.fr \
	--dart-define=DOCUMENTS_BASE_URL_WEB=https://documents.kayon.fr/api \
	--dart-define=SOCIAL_BASE_URL_WEB=https://social.kayon.fr/api \
	--dart-define=STRIPE_PUBLISHABLE_KEY=pk_live_xxx
```

Mobile release builds for Azure backends:

```
flutter build apk --release \
	--dart-define=API_BASE_URL=https://api.kayon.fr \
	--dart-define=BILLING_BASE_URL=https://billing.kayon.fr \
	--dart-define=DOCUMENTS_BASE_URL=https://documents.kayon.fr/api \
	--dart-define=SOCIAL_BASE_URL=https://social.kayon.fr/api \
	--dart-define=STRIPE_PUBLISHABLE_KEY=pk_live_xxx
```

```
flutter build ipa --release \
	--dart-define=API_BASE_URL=https://api.kayon.fr \
	--dart-define=BILLING_BASE_URL=https://billing.kayon.fr \
	--dart-define=DOCUMENTS_BASE_URL=https://documents.kayon.fr/api \
	--dart-define=SOCIAL_BASE_URL=https://social.kayon.fr/api \
	--dart-define=STRIPE_PUBLISHABLE_KEY=pk_live_xxx
```

## Tests et non-régression

Les tests de kayon_mobile sont exécutés automatiquement dans la CI GitHub Actions :

- sur chaque `pull_request` qui touche `Kayon.FrontEnds/kayon_mobile/**`
- sur chaque `push` sur `main` qui touche `Kayon.FrontEnds/kayon_mobile/**`
- juste avant les déploiements Android et Web du mobile

Le workflow lance d'abord la génération de code (`build_runner`), puis la suite de tests :

```bash
flutter test test --coverage --concurrency 8
```

La couverture de lignes est calculée automatiquement dans la CI et affichée comme indicateur de suivi.

Les déploiements mobile sont configurés pour dépendre de ce job de tests, afin de bloquer les régressions avant publication.

## Android deployment (Play Store)

### 1) Configure application ID

Before first publication, choose a permanent package name and set it in:

```
android/gradle.properties
```

Example:

```
KAYON_ANDROID_APPLICATION_ID=fr.kayon.mobile
```

### 2) Configure signing keys

Create your upload keystore (one time) and store it securely.

Copy and fill:

```
android/key.properties.example -> android/key.properties
```

Expected fields:

```
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=../upload-keystore.jks
```

Do not commit `android/key.properties` or keystore files.

### 3) Build release AAB locally

PowerShell:

```powershell
./scripts/build-android-release.ps1 -BuildName 1.0.0 -BuildNumber 1
```

Bash:

```bash
./scripts/build-android-release.sh
```

Output:

```
build/app/outputs/bundle/release/app-release.aab
```

### 4) Build and deploy with GitHub Actions

Use workflow:

```
.github/workflows/deploy-mobile-android.yml
```

Required secrets:

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`
- `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`
- `API_BASE_URL`
- `BILLING_BASE_URL`
- `DOCUMENTS_BASE_URL`
- `SOCIAL_BASE_URL`
- `STRIPE_PUBLISHABLE_KEY`

`GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` must contain the full JSON content of a Google Play service account key with permission to release the app.

`ANDROID_KEYSTORE_BASE64` must be the raw Base64 content of the `.jks` file, without quotes or extra whitespace.
The decoded file must be named `upload-keystore.jks` at the root of `Kayon.FrontEnds/kayon_mobile`.
Example generation commands:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes('upload-keystore.jks'))
```

```bash
base64 -w 0 upload-keystore.jks
```

Manual run options (`workflow_dispatch`):

- `build_name` (versionName)
- `build_number` (versionCode)
- `publish_to_play` (`true` to publish, `false` to build/upload artifact only)
- `track` (`internal`, `alpha`, `beta`, `production`)
- `release_status` (`draft`, `completed`, `halted`, `inProgress`, defaults to `draft` for draft Play apps)

Automatic push builds use the GitHub Actions run number as `versionCode` when no manual `build_number` is provided.

### 5) Automated release strategies

The workflow auto-detects the release context and applies the appropriate strategy:

| Event | Track | Build Name | Action |
|-------|-------|-----------|--------|
| `git push origin main` | internal | 1.0.0 | Build + publish internal track |
| `git tag v1.2.3 && git push --tags` | production | 1.2.3 | Build + publish production track |
| Manual `workflow_dispatch` | Custom | Custom | Build + optional publish with manual parameters |

**Release commands:**

```bash
# Automatic internal release (on main branch push)
git push origin main

# Automatic production release (via git tag)
git tag v1.2.3
git push --tags

# Manual release (UI: Actions → Deploy kayon-mobile Android → Run workflow)
# Choose track, release_status, build_name, and publish preference in the dialog
```

### 6) Publish on Play Console

1. Go to `Internal testing` track first.
2. Upload `app-release.aab`.
3. Validate app signing and release notes.
4. Promote progressively to open/production tracks.

### 7) Pre-release safety check

Run this before a production release to validate required environment variables and production URL formats:

```powershell
./scripts/pre-release-check.ps1
```

For non-production dry-runs that allow Stripe test keys:

```powershell
./scripts/pre-release-check.ps1 -AllowDefaults
```

Web-only check (for `deploy-mobile-web` pipeline):

```powershell
./scripts/pre-release-check-web.ps1
```

Web dry-run that allows Stripe test keys:

```powershell
./scripts/pre-release-check-web.ps1 -AllowDefaults
```

### GitHub Actions example

```yaml
env:
	API_BASE_URL_WEB: ${{ secrets.API_BASE_URL_WEB }}
	BILLING_BASE_URL_WEB: ${{ secrets.BILLING_BASE_URL_WEB }}
	DOCUMENTS_BASE_URL_WEB: ${{ secrets.DOCUMENTS_BASE_URL_WEB }}
	SOCIAL_BASE_URL_WEB: ${{ secrets.SOCIAL_BASE_URL_WEB }}
	STRIPE_PUBLISHABLE_KEY: ${{ secrets.STRIPE_PUBLISHABLE_KEY }}

steps:
	- uses: subosito/flutter-action@v2
	- run: flutter pub get
	- run: >
		flutter build web --release
		--dart-define=API_BASE_URL_WEB=${API_BASE_URL_WEB}
		--dart-define=STRIPE_PUBLISHABLE_KEY=${STRIPE_PUBLISHABLE_KEY}
		--dart-define=BILLING_BASE_URL_WEB=${BILLING_BASE_URL_WEB}
		--dart-define=DOCUMENTS_BASE_URL_WEB=${DOCUMENTS_BASE_URL_WEB}
		--dart-define=SOCIAL_BASE_URL_WEB=${SOCIAL_BASE_URL_WEB}
```

### Azure DevOps example

```yaml
variables:
	API_BASE_URL_WEB: $(API_BASE_URL_WEB)
	BILLING_BASE_URL_WEB: $(BILLING_BASE_URL_WEB)
	DOCUMENTS_BASE_URL_WEB: $(DOCUMENTS_BASE_URL_WEB)
	SOCIAL_BASE_URL_WEB: $(SOCIAL_BASE_URL_WEB)

steps:
	- script: flutter pub get
	- script: |
		flutter build web --release \
		  --dart-define=API_BASE_URL_WEB=$(API_BASE_URL_WEB) \
		  --dart-define=BILLING_BASE_URL_WEB=$(BILLING_BASE_URL_WEB) \
		  --dart-define=DOCUMENTS_BASE_URL_WEB=$(DOCUMENTS_BASE_URL_WEB) \
		  --dart-define=SOCIAL_BASE_URL_WEB=$(SOCIAL_BASE_URL_WEB)
	  displayName: Build web (Azure)
```

Notes:

- Use HTTPS only in Azure environments.
- Ensure CORS is enabled for your web domain(s).
- Keep URLs in CI/CD secrets and variable groups, not hardcoded in source.

## Highlights

- Responsive layout with desktop sidebar and mobile bottom nav
- Home hero search, dashboard overview, properties, clients, transactions
- Clean architecture (use cases, repositories, DI)
- Reusable UI components (cards, stat cards, search bar)
