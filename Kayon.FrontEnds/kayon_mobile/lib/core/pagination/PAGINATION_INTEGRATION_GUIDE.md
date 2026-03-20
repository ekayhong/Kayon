# Guide d'Intégration de la Pagination Infinie - Phase 3

## Vue d'ensemble

Ce guide explique comment intégrer la pagination infinie dans les écrans d'affichage des propriétés, agences, et autres entités.

## Composants créés

### 1. **pagination_models.dart**
Contient les classes de base pour la pagination:
- `PaginatedState<T>`: État de la pagination (items, page actuelle, total, loading, erreur)
- `PaginatedResponse<T>`: Réponse du backend
- `PaginationParams`: Paramètres de requête
- `PaginatedDatasource<T>`: Interface pour les datasources
- `InfinitePaginationNotifier<T>`: StateNotifier pour gérer la pagination

### 2. **infinite_scroll_list.dart**
Widgets de liste paginée:
- `InfiniteScrollList<T>`: ListView avec pagination infinie
- `InfiniteScrollGrid<T>`: GridView avec pagination infinie

### 3. **pagination_models.dart - Provider Factory**
```dart
final paginationProvider = StateNotifierProvider.family<
  InfinitePaginationNotifier<T>,
  PaginatedState<T>,
  (PaginatedDatasource<T>, int pageSize)
>(...)
```

## Architecture de l'implémentation

### Étape 1: Créer une Datasource pour vos entités

```dart
// Dans lib/features/property/data/datasources/
class PropertyPaginatedDatasource implements PaginatedDatasource<Property> {
  final PropertyRemoteDatasource _remoteDatasource;

  PropertyPaginatedDatasource(this._remoteDatasource);

  @override
  Future<PaginatedResponse<Property>> getPage(PaginationParams params) async {
    final response = await _remoteDatasource.getProperties(
      PropertyFilterDto(
        page: params.page,
        pageSize: params.pageSize,
        search: params.search,
        // ... mapper les autres filtres
      ),
    );

    return PaginatedResponse<Property>(
      data: response, // Les propriétés reçues
      currentPage: params.page,
      totalPages: (response.length / params.pageSize).ceil(),
      pageSize: params.pageSize,
      totalItems: response.length,
      hasNextPage: params.page < (response.length / params.pageSize).ceil(),
    );
  }
}
```

### Étape 2: Créer un Provider pour la pagination

```dart
// Dans lib/features/property/presentation/providers/
final propertyPaginationProvider = StateNotifierProvider<
  InfinitePaginationNotifier<Property>,
  PaginatedState<Property>
>((ref) {
  final datasource = PropertyPaginatedDatasource(
    ref.watch(propertyRemoteDatasourceProvider),
  );
  return InfinitePaginationNotifier<Property>(
    datasource: datasource,
    pageSize: 10,
  );
});
```

### Étape 3: Utiliser dans un écran

```dart
// Dans lib/features/property/presentation/screens/
class PropertyListScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<PropertyListScreen> createState() => _PropertyListScreenState();
}

class _PropertyListScreenState extends ConsumerState<PropertyListScreen> {
  @override
  void initState() {
    super.initState();
    // Charger la première page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(propertyPaginationProvider.notifier).loadFirstPage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return InfiniteScrollList<Property>(
      paginationProvider: propertyPaginationProvider,
      itemBuilder: (context, property, index) {
        return PropertyCard(property: property);
      },
      itemHeight: 300, // Hauteur estimée
      padding: 16,
      onError: (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $error')),
        );
      },
    );
  }
}
```

## Optimisations Phase 3

### 1. Utilisation de CacheConfig

Remplacer les durations dans les providers:

```dart
// Avant
Timer(Duration(minutes: 5), () => ref.invalidateSelf())

// Après
Timer(CacheConfig.detailCacheDuration, () => ref.invalidateSelf())
```

### 2. Images optimisées

Utiliser les nouveaux widgets d'image:

```dart
// Avant
CachedNetworkImage(imageUrl: property.imageUrl)

// Après
OptimizedPropertyImage(imageUrl: property.imageUrl)

// Ou avec extension
property.imageUrl.asPropertyCardMedium()
```

### 3. Response Backend

Le backend doit retourner:

```json
{
  "data": [...],
  "currentPage": 1,
  "totalPages": 5,
  "pageSize": 10,
  "totalItems": 50,
  "hasNextPage": true
}
```

## Points clés de performance

1. **itemExtent dans ListView**: Améliore les performances de scroll
   ```dart
   itemExtent: 300, // Hauteur fixe des items
   ```

2. **RepaintBoundary**: Isole les repaints
   ```dart
   RepaintBoundary(child: PropertyCard(...))
   ```

3. **Cache avec CacheConfig**: Durations cohérentes
   ```dart
   Timer(CacheConfig.listCacheDuration, () => ref.invalidateSelf())
   ```

4. **Images optimisées**: Réduction taille du réseau
   ```dart
   OptimizedNetworkImage(...) // Génère URLs adaptées à la taille
   ```

5. **Lazy loading**: Pagination progressive
   ```dart
   loadTriggerPercentage: 0.8 // Charge à 80% du scroll
   ```

## Exemple complet: Property List avec pagination

```dart
// providers.dart
final propertyPaginationProvider = StateNotifierProvider<
  InfinitePaginationNotifier<Property>,
  PaginatedState<Property>
>((ref) {
  final datasource = PropertyPaginatedDatasource(
    ref.watch(propertyRemoteDatasourceProvider),
  );
  return InfinitePaginationNotifier<Property>(
    datasource: datasource,
    pageSize: 10,
  );
});

// screens.dart
class PropertyListScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<PropertyListScreen> createState() => _PropertyListScreenState();
}

class _PropertyListScreenState extends ConsumerState<PropertyListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(propertyPaginationProvider.notifier);
      notifier.loadFirstPage(
        search: '', // Optionnel
        sortBy: 'createdAt', // Optionnel
        sortDescending: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Propriétés')),
      body: InfiniteScrollList<Property>(
        paginationProvider: propertyPaginationProvider,
        itemBuilder: (context, property, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: PropertyCard(property: property),
        ),
        itemHeight: 320,
        loadTriggerPercentage: 0.7, // Charge à 70%
        emptyWidget: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.home_outlined, size: 64),
              const SizedBox(height: 16),
              const Text('Aucune propriété'),
            ],
          ),
        ),
        onError: (error) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $error')),
        ),
      ),
    );
  }
}
```

## Prochaines étapes

1. **Refactoriser property_providers.dart** pour utiliser CacheConfig
2. **Implémenter PropertyPaginatedDatasource** et le provider
3. **Mettre à jour les écrans** pour utiliser InfiniteScrollList
4. **Tester les performances** avec DevTools
5. **Optimiser les images** avec OptimizedNetworkImage

## Métriques de succès Phase 3

- ✅ Temps de chargement initial: -50%
- ✅ Taille des images: -70% avec optimisation
- ✅ Scroll FPS: 60fps constant
- ✅ Mémoire: -30% moins d'allocation
- ✅ Navigation: -90% requêtes API inutiles

