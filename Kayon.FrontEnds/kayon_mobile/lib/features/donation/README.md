# Donation Feature (Billing)

## Overview
Cette feature gère l'intégration avec le Billing API pour les dons, abonnements et paiements.

## Structure
```
donation/
├── domain/
│   ├── entities/
│   │   ├── plan.dart              # Entité Plan
│   │   └── subscription.dart      # Entité Subscription
│   └── repositories/
│       └── billing_repository.dart # Interface du repository
├── data/
│   ├── models/
│   │   ├── plan_model.dart        # Modèle Plan avec JSON
│   │   └── subscription_model.dart # Modèle Subscription avec JSON
│   └── repositories/
│       └── billing_repository_impl.dart # Implémentation du repository
└── presentation/
    ├── providers/
    │   └── billing_provider.dart   # Providers Riverpod
    ├── screens/
    │   ├── donations_screen.dart   # Écran de selection des dons
    │   └── my_donation_screen.dart # Écran Mon don
    └── widgets/
        └── plan_card.dart          # Widget carte de plan
```

## Configuration

### 1. API Configuration
Dans `lib/core/constants/api_constants.dart`:
```dart
static const String billingBaseUrl = 'http://10.0.0.222:8081';
```

### 2. Service Locator
Le `BillingRepository` est enregistré dans `service_locator.dart`:
```dart
getIt.registerLazySingleton<BillingRepository>(
  () => BillingRepositoryImpl(
    dio: getIt<DioService>().client,
    baseUrl: ApiConstants.billingBaseUrl,
  ),
);
```

Endpoints utilisés côté mobile (baseUrl + chemin):
- /donation/plans
- /donation/subscriptions
- /donation/subscriptions/by-customer/{customerId}
- /donation/donations/intent
- /donation/donations/subscription-intent
- /donation/donations/checkout

### 3. Routes
Routes disponibles:
- `/donations` - Liste des dons
- `/my-donation` - Mon don actuel

## Usage

### Afficher les plans
```dart
context.push('/donations');
```

### Afficher l'abonnement actuel
```dart
context.push('/my-donation');
```

### Souscrire à un plan
```dart
final user = ref.read(authProvider).value;
await ref.read(billingNotifierProvider.notifier).subscribe(user.id, planId);
```

### Annuler un abonnement
```dart
await ref.read(billingNotifierProvider.notifier).cancelSubscription(subscriptionId);
```

## Providers

### plansProvider
Récupère la liste de tous les plans actifs:
```dart
final plansAsync = ref.watch(plansProvider);
```

### currentSubscriptionProvider
Récupère l'abonnement actuel d'un utilisateur:
```dart
final subscriptionAsync = ref.watch(currentSubscriptionProvider(userId));
```

### billingNotifierProvider
Gère les actions de souscription et d'annulation:
```dart
ref.read(billingNotifierProvider.notifier).subscribe(customerId, planId);
ref.read(billingNotifierProvider.notifier).cancelSubscription(subscriptionId);
```

## TODO
- [x] Intégrer Stripe Payment (PaymentSheet mobile + Checkout web)
- [ ] Ajouter l'historique des paiements
- [ ] Implémenter les restrictions par plan
- [ ] Ajouter les messages "Upgrade required"
- [ ] Gérer l'upgrade/downgrade de plan
