# Kayon — Site Vitrine

Site vitrine de la plateforme Kayon, déployé sur **Azure Static Web Apps**.

🌐 **URL** : [https://www.kayon.fr](https://www.kayon.fr)

---

## Stack

- HTML5 / CSS3 / JavaScript vanilla — zéro framework, zéro dépendance JS externe
- Police : [Plus Jakarta Sans](https://fonts.google.com/specimen/Plus+Jakarta+Sans) (Google Fonts)
- Paiement : [Stripe Buy Button](https://stripe.com/docs/payment-links/buy-button) (popup)
- Formulaire contact : [Formspree](https://formspree.io) (`mlgokqdb`) → `contact@kayon.fr`
- Analytics : [Umami Cloud](https://cloud.umami.is) — RGPD-friendly, sans cookies
- Génération og:image : Puppeteer (script local)

---

## Structure

```
kayon_website/
├── index.html                  # Site complet (single file)
├── og-image-generator.html     # Template HTML pour générer l'og:image
├── generate-og-image.mjs       # Script Puppeteer → génère images/og-image.jpg
├── staticwebapp.config.json    # Config Azure Static Web Apps
├── images/
│   ├── logo.png                # Logo Kayon
│   ├── og-image.jpg            # Image Open Graph (1200×630) — générée
│   ├── screen-dashboard.jpg    # Screenshot dashboard (placeholder)
│   ├── screen-properties.jpg   # Screenshot propriétés (placeholder)
│   ├── screen-agency.jpg       # Screenshot agences (placeholder)
│   ├── screen-notifications.jpg# Screenshot notifications (placeholder)
│   └── README.md               # Guide remplacement screenshots
└── package.json                # puppeteer (devDependency)
```

---

## Sections du site

| Section | Ancre | Description |
|---|---|---|
| Hero | `#hero` | Tagline + 2 CTAs + pills plateformes |
| Problème | `#pain` | 3 pain points agences immo |
| Fonctionnalités | `#features` | 6 features MVP |
| Social Media | `#social-media` | Différenciant IA — en attente validation Facebook |
| Aperçu | `#screenshots` | 4 captures d'écran (placeholders) |
| Roadmap | `#roadmap` | ✅ Disponible / ⏳ En attente / 🔜 À venir |
| Tarifs | `#pricing` | 4 plans + section donation Stripe |
| Technologies | `#stack` | Schéma infra Azure interactif |
| À propos | `#about` | Histoire + mot du fondateur |
| Early Access | `#early-adopters` | Compteurs + value props |
| Contact | `#contact` | Formulaire Formspree |

---

## Thème

Thème fixe **Midnight** : `--primary: #3B82F6` / `--primary-dark: #1E40AF`

Fond dark : `#060810` · Surface : `#0d1117` · Surface2 : `#111827`

---

## Pricing

| Plan | Prix | Biens | Contacts | Photos/bien | Documents |
|---|---|---|---|---|---|
| Découverte | Gratuit + don | 50 | 100 | 3 | 30 |
| Starter | ~9€/mois | 100 | 300 | 6 | 60 |
| Pro | ~29€/mois | 300 | 1 000 | 15 | Illimité |
| Agence+ | ~59€/mois | Illimité | Illimité | 30 | Illimité |

> Plans Starter / Pro / Agence+ affichés avec badge "En réflexion" — non actifs.

---

## Intégrations

### Stripe
- Lien donation : `https://donate.stripe.com/14A6oH5HH7h0a71dO45J600`
- Buy Button ID : `buy_btn_1TKOLXF1hvsYdS1EUNCZMB5m`
- Publishable Key : `pk_live_51TK7FNF1hvsYdS1E...`
- Popup via `<stripe-buy-button>` dans une modale custom

### Formspree
- Form ID : `mlgokqdb`
- Destination : `contact@kayon.fr`
- Soumission via `fetch` API (pas de redirect)
- Honeypot anti-spam inclus

### Umami Analytics
- Website ID : `4b57623d-1ed4-4349-aaab-2c1d358cf0ff`
- Script : `https://cloud.umami.is/script.js`
- RGPD-friendly — aucun cookie, aucun consentement requis

---

## Générer l'og:image

```bash
node generate-og-image.mjs
```

Génère `images/og-image.jpg` (1200×630px, JPEG 95%) depuis `og-image-generator.html`.

Prérequis : `npm install` (puppeteer en devDependency).

---

## Déploiement

Le site est déployé automatiquement via GitHub Actions sur Azure Static Web Apps à chaque push sur `main`.

```
URL production : https://www.kayon.fr
```

---

## Mentions légales

- **Éditeur** : Kay Hong
- **Statut** : Régime micro-social simplifié
- **SIRET** : 844 716 464 00012
- **Adresse** : Cagnes-sur-Mer 06800, France
- **Contact** : contact@kayon.fr
- **Hébergeur** : Microsoft Azure — Microsoft Corporation, One Microsoft Way, Redmond, WA 98052, USA

---

## Remplacer les screenshots

Quand les captures d'écran sont disponibles, remplacer dans `index.html` :

```html
<!-- Avant (placeholder) -->
<div class="screenshot-placeholder ss-1">...</div>

<!-- Après (vraie image) -->
<img src="/images/screen-dashboard.png" alt="Tableau de bord" style="width:100%;display:block;">
```

Format recommandé : PNG ou JPG, ratio libre, largeur ~800px minimum.
