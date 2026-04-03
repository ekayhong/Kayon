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
	--dart-define=SOCIAL_BASE_URL_WEB=https://social.kayon.fr/api
```

Mobile release builds for Azure backends:

```
flutter build apk --release \
	--dart-define=API_BASE_URL=https://api.kayon.fr \
	--dart-define=BILLING_BASE_URL=https://billing.kayon.fr \
	--dart-define=DOCUMENTS_BASE_URL=https://documents.kayon.fr/api \
	--dart-define=SOCIAL_BASE_URL=https://social.kayon.fr/api
```

```
flutter build ipa --release \
	--dart-define=API_BASE_URL=https://api.kayon.fr \
	--dart-define=BILLING_BASE_URL=https://billing.kayon.fr \
	--dart-define=DOCUMENTS_BASE_URL=https://documents.kayon.fr/api \
	--dart-define=SOCIAL_BASE_URL=https://social.kayon.fr/api
```

### GitHub Actions example

```yaml
env:
	API_BASE_URL_WEB: ${{ secrets.API_BASE_URL_WEB }}
	BILLING_BASE_URL_WEB: ${{ secrets.BILLING_BASE_URL_WEB }}
	DOCUMENTS_BASE_URL_WEB: ${{ secrets.DOCUMENTS_BASE_URL_WEB }}
	SOCIAL_BASE_URL_WEB: ${{ secrets.SOCIAL_BASE_URL_WEB }}

steps:
	- uses: subosito/flutter-action@v2
	- run: flutter pub get
	- run: >
		flutter build web --release
		--dart-define=API_BASE_URL_WEB=${API_BASE_URL_WEB}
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
