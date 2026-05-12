# User Feature - Architecture

## Vue d'ensemble

Le module User suit les principes de **Clean Architecture** avec une séparation stricte en 3 couches :

```
┌─────────────────────────────────────────────────────────────┐
│                     PRESENTATION LAYER                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Screens    │  │   Widgets    │  │   Providers  │      │
│  │              │  │              │  │  (Riverpod)  │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                            ↓ ↑
┌─────────────────────────────────────────────────────────────┐
│                       DOMAIN LAYER                           │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │  Use Cases   │  │   Entities   │  │ Repositories │      │
│  │              │  │              │  │ (Interfaces) │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                            ↓ ↑
┌─────────────────────────────────────────────────────────────┐
│                        DATA LAYER                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ Repositories │  │ Data Sources │  │    Models    │      │
│  │     Impl     │  │  (Remote)    │  │              │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
```

## Structure des dossiers

```
user/
├── data/
│   ├── datasources/
│   │   └── user_remote_datasource.dart    # API calls
│   ├── models/
│   │   └── user_model.dart                # Data models avec JSON serialization
│   └── repositories/
│       └── user_repository.dart           # Repository implementation
│
├── domain/
│   └── usecases/
│       ├── create_user_in_agency_usecase.dart
│       ├── get_agency_users_usecase.dart
│       └── update_profile_usecase.dart    # Business logic
│
└── presentation/
    ├── providers/
    │   └── profile_providers.dart         # Riverpod providers & state
    └── screens/
        └── (empty - screens are in other features)
```

## Flux de données - Update Profile

```
┌──────────────┐
│SettingsScreen│ (presentation/setting)
└──────┬───────┘
       │ User clicks "Save"
       ↓
┌──────────────────────┐
│ProfileFormNotifier   │ (presentation/providers)
│  - updateField()     │
│  - submitUpdate()    │
└──────┬───────────────┘
       │ Calls use case
       ↓
┌──────────────────────┐
│UpdateProfileUseCase  │ (domain/usecases)
│  - call()            │
└──────┬───────────────┘
       │ Calls repository
       ↓
┌──────────────────────┐
│UserRepository        │ (data/repositories)
│  - updateProfile()   │
└──────┬───────────────┘
       │ Calls datasource
       ↓
┌──────────────────────┐
│UserRemoteDataSource  │ (data/datasources)
│  - HTTP PUT /users   │
└──────┬───────────────┘
       │ API Response
       ↓
┌──────────────────────┐
│User Model            │ (data/models)
│  - fromJson()        │
└──────┬───────────────┘
       │ Returns entity
       ↓
    [Success]
       │
       ↓
┌──────────────────────┐
│State Update          │
│  - UI reflects       │
│    new data          │
└──────────────────────┘
```

## Dependency Injection avec Riverpod

### Providers hiérarchiques

```dart
// 1. Repository Provider (singleton)
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return getIt<UserRepository>();
});

// 2. Use Case Provider (dépend du repository)
final updateProfileUseCaseProvider = Provider<UpdateProfileUseCase>((ref) {
  final repository = ref.watch(userRepositoryProvider);
  return UpdateProfileUseCase(repository);
});

// 3. State Provider (dépend du use case)
final profileFormStateProvider = 
    NotifierProvider<ProfileFormNotifier, ProfileFormState>(
      ProfileFormNotifier.new,
    );
```

### Utilisation dans les widgets

```dart
class SettingsScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    // Watch state changes
    final profileState = ref.watch(profileFormStateProvider);
    
    // Read for one-time actions
    final success = await ref.read(profileFormStateProvider.notifier)
        .submitUpdate();
  }
}
```

## Use Cases - Principes

### Single Responsibility
Chaque use case a une seule responsabilité :
- `UpdateProfileUseCase` : Met à jour le profil utilisateur
- `GetAgencyUsersUseCase` : Récupère les utilisateurs d'une agence
- `CreateUserInAgencyUseCase` : Crée un utilisateur dans une agence

### Testabilité
Les use cases sont facilement testables car ils :
- N'ont pas de dépendances sur Flutter
- Acceptent des interfaces (repositories)
- Retournent des résultats prévisibles

### Exemple de test

```dart
test('UpdateProfileUseCase should update user profile', () async {
  // Arrange
  final mockRepository = MockUserRepository();
  final useCase = UpdateProfileUseCase(mockRepository);
  
  when(mockRepository.updateProfile(
    firstName: 'John',
    lastName: 'Doe',
  )).thenAnswer((_) async => mockUser);
  
  // Act
  final result = await useCase.call(
    firstName: 'John',
    lastName: 'Doe',
  );
  
  // Assert
  expect(result.firstName, 'John');
  verify(mockRepository.updateProfile(
    firstName: 'John',
    lastName: 'Doe',
  )).called(1);
});
```

## State Management - ProfileFormNotifier

### État immutable

```dart
class ProfileFormState {
  final String firstName;
  final String lastName;
  final bool isLoading;
  final String? errorMessage;
  
  ProfileFormState copyWith({...}) { ... }
}
```

### Notifier pattern

```dart
class ProfileFormNotifier extends Notifier<ProfileFormState> {
  @override
  ProfileFormState build() {
    // Initialize state
  }
  
  void updateField({...}) {
    state = state.copyWith(...);
  }
  
  Future<bool> submitUpdate() async {
    state = state.copyWith(isLoading: true);
    try {
      final result = await _updateProfileUseCase.call(...);
      state = state.copyWith(isLoading: false, successMessage: '...');
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: '...');
      return false;
    }
  }
}
```

## Bonnes pratiques appliquées

### ✅ SOLID Principles
- **S**ingle Responsibility : Chaque classe a une seule raison de changer
- **O**pen/Closed : Ouvert à l'extension, fermé à la modification
- **L**iskov Substitution : Les interfaces sont respectées
- **I**nterface Segregation : Interfaces spécifiques et ciblées
- **D**ependency Inversion : Dépendance sur des abstractions

### ✅ Clean Code
- Noms explicites et descriptifs
- Fonctions courtes et focalisées
- Commentaires uniquement quand nécessaire
- Pas de code mort

### ✅ Error Handling
- Try-catch dans les use cases
- Messages d'erreur utilisateur-friendly
- Logging des erreurs techniques

### ✅ Immutability
- État immutable avec `copyWith`
- Pas de mutation directe
- Prévisibilité du state

## Intégration avec d'autres features

Le module User est utilisé par :
- **Setting** : Édition du profil
- **Login** : Authentification et récupération du user
- **Agency** : Gestion des utilisateurs d'agence
- **Profile** : Affichage du profil

## Tests recommandés

```bash
# Tests unitaires des use cases
flutter test test/features/user/domain/usecases/

# Tests unitaires des providers
flutter test test/features/user/presentation/providers/

# Tests d'intégration
flutter test test/features/user/integration/
```

## Améliorations futures

- [ ] Cache local avec Hive/SharedPreferences
- [ ] Offline-first avec sync
- [ ] Optimistic updates
- [ ] Undo/Redo pour les modifications
- [ ] Validation côté serveur en temps réel
