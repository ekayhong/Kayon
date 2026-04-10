# Android App Links (deep link email confirmation)

1. **AndroidManifest.xml** (dans <application>)

```xml
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data
        android:scheme="https"
        android:host="kayon.fr"
        android:pathPrefix="/confirm-email" />
</intent-filter>
```

2. **assetlinks.json** (à placer à la racine de https://kayon.fr/.well-known/assetlinks.json)

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "com.kayon.app",
      "sha256_cert_fingerprints": [
        "AA:BB:CC:...:ZZ"  // Remplace par le fingerprint de ta release key
      ]
    }
  }
]
```

---
# iOS Universal Links

1. **Xcode > Signing & Capabilities > Associated Domains**

Ajoute :
```
applinks:kayon.fr
```

2. **apple-app-site-association** (à placer à la racine de https://kayon.fr/.well-known/apple-app-site-association)

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appID": "TEAMID.com.kayon.app", // Remplace TEAMID par ton Team ID Apple
        "paths": [ "/confirm-email*" ]
      }
    ]
  }
}
```

---
# Flutter
- Ajoute le package `uni_links` dans pubspec.yaml
- Teste sur un vrai appareil (pas sur l’émulateur web)

---
# Résultat
- Un clic sur le lien d’email ouvre l’app si installée (Android/iOS), sinon le site web.
- Le token est transmis à l’app qui gère la confirmation.
- Fallback automatique sur le web si l’app n’est pas installée.
