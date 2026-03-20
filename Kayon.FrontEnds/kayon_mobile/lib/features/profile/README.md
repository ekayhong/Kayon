# Profile Feature

## Vue d'ensemble

Le module Profile gère l'affichage et l'édition du profil utilisateur. Il est accessible via le menu utilisateur dans la topbar.

## Architecture

```
profile/
├── data/           # (Utilise le module user)
├── domain/         # (Utilise le module user)
└── presentation/
    └── profile_screen.dart    # Écran d'édition du profil
```

## Fonctionnalités

### ProfileScreen
- Affichage de l'avatar avec initiales
- Formulaire d'édition avec 4 champs :
  - Prénom
  - Nom
  - Email (avec validation)
  - Téléphone
- Validation des champs
- Gestion des erreurs
- Loading state pendant la sauvegarde
- Retour automatique après succès

## Dépendances

### Use Cases (depuis user feature)
- `UpdateProfileUseCase` : Mise à jour du profil

### Providers (depuis user feature)
- `profileFormStateProvider` : State management du formulaire
- `ProfileFormNotifier` : Logique de gestion du state

### Models (depuis user feature)
- `User` : Modèle utilisateur
- `ProfileFormState` : État du formulaire

## Flux de données

```
ProfileScreen (UI)
    ↓ ref.watch
ProfileFormNotifier (State)
    ↓ call
UpdateProfileUseCase (Business Logic)
    ↓ call
UserRepository (Data)
    ↓ HTTP
API Backend
```

## Utilisation

### Navigation vers ProfileScreen

```dart
// Depuis n'importe où dans l'app
Navigator.of(context).push(
  MaterialPageRoute(builder: (_) => const ProfileScreen()),
);

// Depuis AppShell (menu utilisateur)
void _openProfile() {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const ProfileScreen()),
  );
}
```

### Intégration avec Riverpod

```dart
class ProfileScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    // Watch state changes
    final profileState = ref.watch(profileFormStateProvider);
    
    // Read for actions
    final success = await ref.read(profileFormStateProvider.notifier)
        .submitUpdate();
  }
}
```

## Validation

### Règles de validation
- **Prénom** : Requis, non vide
- **Nom** : Requis, non vide
- **Email** : Requis, format email valide
- **Téléphone** : Requis, non vide

### Regex Email
```dart
final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
```

## Gestion des erreurs

### Affichage des erreurs
```dart
if (profileState.errorMessage != null) {
  // Afficher un container rouge avec le message
  Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.red.shade50,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.red.shade200),
    ),
    child: Text(profileState.errorMessage!),
  );
}
```

### Types d'erreurs gérées
- Validation côté client (champs vides, format invalide)
- Erreurs réseau (timeout, pas de connexion)
- Erreurs serveur (409 conflit, 500 erreur serveur)
- Erreurs d'authentification (401 non autorisé)

## UX

### Loading State
Pendant la sauvegarde :
- Boutons désactivés
- CircularProgressIndicator dans le bouton "Enregistrer"
- Empêche les double-clics

### Success State
Après succès :
- SnackBar verte avec message de confirmation
- Retour automatique à l'écran précédent
- State mis à jour avec les nouvelles données

### Error State
En cas d'erreur :
- Message d'erreur affiché en rouge
- Formulaire reste éditable
- Utilisateur peut corriger et réessayer

## Bonnes pratiques appliquées

### ✅ Clean Architecture
- Séparation présentation / logique métier
- Dépendance sur le module user pour la logique
- UI pure sans logique métier

### ✅ State Management
- Riverpod pour la gestion d'état
- État immutable
- Notifier pattern

### ✅ Validation
- Validation côté client
- Messages d'erreur clairs
- Feedback immédiat

### ✅ UX
- Loading states
- Error handling
- Success feedback
- Navigation intuitive

## Tests recommandés

### Widget Tests
```dart
testWidgets('ProfileScreen should display form', (tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(home: ProfileScreen()),
    ),
  );
  
  expect(find.byType(TextFormField), findsNWidgets(4));
  expect(find.text('Enregistrer'), findsOneWidget);
});
```

### Integration Tests
```dart
testWidgets('should update profile successfully', (tester) async {
  // Setup
  await tester.pumpWidget(MyApp());
  
  // Navigate to profile
  await tester.tap(find.byIcon(Icons.person_outline));
  await tester.pumpAndSettle();
  
  // Edit fields
  await tester.enterText(find.byType(TextFormField).first, 'John');
  
  // Submit
  await tester.tap(find.text('Enregistrer'));
  await tester.pumpAndSettle();
  
  // Verify
  expect(find.text('Profil mis à jour avec succès'), findsOneWidget);
});
```

## Améliorations futures

- [ ] Upload d'avatar
- [ ] Prévisualisation de l'avatar
- [ ] Validation temps réel
- [ ] Confirmation avant annulation si modifications
- [ ] Historique des modifications
- [ ] Mode offline avec sync

## Relation avec Settings

Le module Profile est **complémentaire** au module Settings :

- **ProfileScreen** : Édition rapide du profil (accessible depuis menu topbar)
- **SettingsScreen** : Édition du profil + paramètres de l'app (accessible depuis sidebar)

Les deux utilisent le même state management (`profileFormStateProvider`) pour garantir la cohérence.

## Liens

- [User Feature Architecture](../user/ARCHITECTURE.md)
- [Clean Architecture Guide](../../../CLEAN_ARCHITECTURE.md)
- [Riverpod Documentation](https://riverpod.dev/)
