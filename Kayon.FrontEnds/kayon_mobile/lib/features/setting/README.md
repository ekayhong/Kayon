# Settings Feature

## Architecture

Ce module suit les principes de **Clean Architecture** avec une séparation claire des responsabilités :

```
setting/
├── data/           # Couche de données (repositories, datasources, models)
├── domain/         # Couche métier (use cases, entities)
└── presentation/   # Couche présentation (screens, widgets, providers)
```

## Bonnes Pratiques Appliquées

### 1. Dependency Injection (DI)
- Utilisation de **Riverpod** pour l'injection de dépendances
- Les providers sont définis dans `presentation/providers/`
- Les use cases et repositories sont injectés via providers

### 2. State Management
- **Riverpod 3.x** avec `Notifier` et `NotifierProvider`
- État immutable avec `copyWith` pattern
- Séparation claire entre état UI et logique métier

### 3. Use Cases
- Chaque action métier est encapsulée dans un use case
- Les use cases sont réutilisables et testables
- Exemple : `UpdateProfileUseCase` dans `features/user/domain/usecases/`

### 4. Separation of Concerns
- **Presentation** : Gère uniquement l'affichage et les interactions utilisateur
- **Domain** : Contient la logique métier pure
- **Data** : Gère la communication avec les APIs et la persistance

## Settings Screen

### Fonctionnalités
1. **Édition du profil** : Intégrée directement dans l'écran Settings
   - Mode lecture/édition avec toggle
   - Validation des champs
   - Gestion des erreurs
   - Feedback utilisateur (success/error)

2. **Préférences de navigation** : Configuration de la sidebar

3. **Sécurité** : Accès aux paramètres de récupération de compte

### Flux de données

```
User Action → Widget → Provider (Notifier) → Use Case → Repository → API
                ↓                                                      ↓
            UI Update ← State Update ← Result ← Response ← HTTP
```

### Exemple d'utilisation du provider

```dart
// Lecture de l'état
final profileState = ref.watch(profileFormStateProvider);

// Modification de l'état
ref.read(profileFormStateProvider.notifier).updateField(
  firstName: 'John',
  lastName: 'Doe',
);

// Action métier
final success = await ref.read(profileFormStateProvider.notifier).submitUpdate();
```

## Tests

Pour tester ce module :

```bash
flutter test test/features/setting/
```

## Dépendances

- `flutter_riverpod`: State management et DI
- `features/user`: Use cases et models pour le profil utilisateur
- `core/theme`: Thème et couleurs de l'application
- `l10n`: Internationalisation

## Améliorations futures

- [ ] Ajout de tests unitaires pour le notifier
- [ ] Ajout de tests d'intégration pour le formulaire
- [ ] Upload d'avatar utilisateur
- [ ] Validation côté serveur en temps réel
- [ ] Historique des modifications du profil
