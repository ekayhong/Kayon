# Contexte d'Agence - Documentation

## Vue d'ensemble

Le système de contexte d'agence permet à l'utilisateur de sélectionner une agence spécifique ou "Toutes les agences". Une barre sous l'AppBar affiche l'agence courante avec ses statistiques.

## Architecture

### Composants

1. **AgencyContextBar** - Barre sous l'AppBar (52px de hauteur)
2. **AgencyListBottomSheet** - Modal de sélection d'agence
3. **AgencyContextProvider** - Gestion de l'état
4. **AgencyStatsProvider** - Statistiques en temps réel

### Structure visuelle

```
┌─────────────────────────────────────┐
│ AppBar (Titre, Notifications, etc) │
├─────────────────────────────────────┤
│ 🏢 Agence A                      ▼ │ ← AgencyContextBar
│ 12 biens • 3 transactions          │
└─────────────────────────────────────┘
```

## Intégration

### Automatique dans AppTopBar

La barre est automatiquement ajoutée dans `AppTopBar`:

```dart
AppTopBar(
  title: 'Dashboard',
  showAgencyBar: true, // Par défaut
  ...
)
```

### Désactiver sur un écran

```dart
AppTopBar(
  title: 'Settings',
  showAgencyBar: false, // Désactive la barre
  ...
)
```

## Fonctionnalités

### Affichage

- **Icône 🏢** avec couleur de l'agence
- **Nom de l'agence** ou "Toutes les agences"
- **Stats**: "12 biens • 3 transactions • 45 contacts" (desktop)
- **Stats**: "12 biens • 3 deals" (mobile/tablette)
- **Gradient** de couleur basé sur l'agence

### Interaction

**Tap sur la barre** → Ouvre un BottomSheet avec:
- Handle de drag
- Header avec icône
- Liste des agences avec:
  - Pastille de couleur
  - Nom + ville
  - Checkmark si sélectionné

### Responsive

- **Desktop (>1200px)**: Stats complètes
- **Tablette/Mobile**: Stats réduites

## Providers

### currentAgencyProvider

Gère l'agence sélectionnée:

```dart
// Lire l'agence courante
final currentAgencyId = ref.watch(currentAgencyProvider);
// null = "Toutes les agences"
// String = ID de l'agence

// Changer d'agence
ref.read(currentAgencyProvider.notifier).selectAgency(agencyId);

// Sélectionner "Tous"
ref.read(currentAgencyProvider.notifier).selectAll();
```

### agencyStatsProvider

Stats d'une agence spécifique:

```dart
final stats = ref.watch(agencyStatsProvider(agencyId));
// Retourne AgencyStats(propertyCount, transactionCount, contactCount)
```

### allAgenciesStatsProvider

Stats agrégées de toutes les agences:

```dart
final stats = ref.watch(allAgenciesStatsProvider);
```

### canCreateProvider

Indique si les créations sont autorisées:

```dart
final canCreate = ref.watch(canCreateProvider);
// false si "Toutes les agences" est sélectionné
// true si une agence spécifique est sélectionnée
```

## Utilisation dans les écrans

### Filtrer les données par agence

```dart
class ContactListPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentAgencyId = ref.watch(currentAgencyProvider);
    final contactsAsync = ref.watch(contactsProvider(currentAgencyId));
    
    return contactsAsync.when(
      data: (contacts) => ListView.builder(...),
      loading: () => CircularProgressIndicator(),
      error: (e, s) => Text('Erreur: $e'),
    );
  }
}
```

### Provider avec filtrage

```dart
final contactsProvider = FutureProvider.family<List<Contact>, String?>(
  (ref, agencyId) async {
    final repository = ref.watch(contactRepositoryProvider);
    
    if (agencyId == null) {
      // "Toutes les agences"
      return repository.getAllContacts();
    } else {
      // Agence spécifique
      return repository.getContactsByAgency(agencyId);
    }
  },
);
```

### Écouter les changements

```dart
class DashboardScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    // Écouter les changements d'agence
    ref.listen<String?>(currentAgencyProvider, (previous, next) {
      // Rafraîchir les données
      ref.invalidate(dashboardDataProvider);
    });
    
    return ListView(...);
  }
}
```

## Boutons de création

### Utiliser les widgets fournis

```dart
import 'package:kayon_mobile/features/agency/presentation/widgets/create_button_with_agency_check.dart';

// Bouton
CreateButtonWithAgencyCheck(
  onPressed: () => _createContact(),
  label: 'Nouveau contact',
  icon: Icons.person_add,
  tooltip: 'Sélectionnez une agence pour créer un contact',
)

// FAB
CreateFabWithAgencyCheck(
  onPressed: () => _createContact(),
  tooltip: 'Sélectionnez une agence pour créer',
)
```

### Vérification manuelle

```dart
Consumer(
  builder: (context, ref, child) {
    final canCreate = ref.watch(canCreateProvider);
    
    return ElevatedButton(
      onPressed: canCreate ? () => _create() : null,
      child: const Text('Créer'),
    );
  },
)
```

## Personnalisation

### Couleurs d'agence

Chaque agence a une propriété `brandColor`:

```dart
Agency(
  id: '1',
  legalName: 'Agence A',
  brandColor: '#3B82F6', // Bleu
  ...
)
```

La couleur est utilisée pour:
- L'icône 🏢 dans la barre
- Le gradient de fond
- La pastille dans le BottomSheet

### Hauteur de la barre

Modifiable dans `AgencyContextBar`:

```dart
@override
Size get preferredSize => const Size.fromHeight(52); // Changer ici
```

### Stats affichées

Modifiable dans le widget:

```dart
// Desktop
'${stats.propertyCount} biens • ${stats.transactionCount} transactions • ${stats.contactCount} contacts'

// Mobile/Tablette
'${stats.propertyCount} biens • ${stats.transactionCount} deals'
```

## TODO / Implémentation API

### Stats Provider

Actuellement mockées. Pour implémenter l'API:

```dart
final agencyStatsProvider = FutureProvider.family<AgencyStats, String>(
  (ref, agencyId) async {
    final dio = ref.watch(dioServiceProvider);
    final response = await dio.get('/api/agencies/$agencyId/stats');
    
    return AgencyStats(
      propertyCount: response.data['propertyCount'],
      transactionCount: response.data['transactionCount'],
      contactCount: response.data['contactCount'],
    );
  },
);
```

### Endpoints suggérés

- `GET /api/agencies/{id}/stats` - Stats d'une agence
- `GET /api/agencies/stats/all` - Stats agrégées

### Format de réponse

```json
{
  "propertyCount": 12,
  "transactionCount": 3,
  "contactCount": 45
}
```

## Avantages

✅ Design moderne et épuré
✅ Stats en temps réel
✅ BottomSheet fluide avec handle
✅ Identification visuelle par couleur
✅ Gradient subtil
✅ Responsive automatique
✅ Intégration simple
✅ Performance optimisée

## Exemples complets

Voir `INTEGRATION_EXAMPLE.dart` pour des exemples détaillés d'utilisation.
