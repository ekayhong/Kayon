# Guide Complet : Gestion d'État des Notifications (Riverpod 3.2.1)

## 📋 Table des Matières

1. [Architecture Générale](#architecture-générale)
2. [Les 3 Composants Clés](#les-3-composants-clés)
3. [Flux de Données](#flux-de-données)
4. [Cycle de Vie](#cycle-de-vie)
5. [Comment ça Fonctionne Ensemble](#comment-ça-fonctionne-ensemble)
6. [Utilisation dans les Widgets](#utilisation-dans-les-widgets)
7. [Pourquoi C'est Mieux que ChangeNotifier](#pourquoi-cest-mieux-que-changenotifier)
8. [Debugging et Monitoring](#debugging-et-monitoring)

---

## Architecture Générale

Votre système utilise **Riverpod 3.2.1** avec une architecture en 3 couches immuables :

```
┌─────────────────────────────────────────────────────┐
│  WIDGET (Consumer)                                  │
│  └─ ref.watch(notificationNotifierProvider)         │
└─────────────────────────────────────────────────────┘
              ↓ (reactive subscription)
┌─────────────────────────────────────────────────────┐
│  NOTIFIER (NotificationRiverpodNotifier)            │
│  └─ Gère la logique métier                          │
│  └─ Modifie l'état via state = state.copyWith()    │
└─────────────────────────────────────────────────────┘
              ↓ (produit immutable)
┌─────────────────────────────────────────────────────┐
│  STATE (NotificationState)                          │
│  └─ Immutable (Freezed)                             │
│  └─ notifications[], unreadCount, isLoading, error  │
└─────────────────────────────────────────────────────┘
```

---

## Les 3 Composants Clés

### 1️⃣ **NotificationState** - L'État Immutable

**Fichier:** `lib/features/notification/presentation/models/notification_state.dart`

```dart
@freezed
class NotificationState with _$NotificationState {
  const factory NotificationState({
    required List<AppNotification> notifications,
    required int unreadCount,
    required bool isLoading,
    required String? error,
    required bool hasMore,
    required int currentPage,
    required NotificationNetworkStatus networkStatus,
  }) = _NotificationState;

  factory NotificationState.empty() => const NotificationState(
    notifications: [],
    unreadCount: 0,
    isLoading: false,
    error: null,
    hasMore: true,
    currentPage: 1,
    networkStatus: NotificationNetworkStatus.idle,
  );
}

enum NotificationNetworkStatus { 
  idle,       // État normal
  loading,    // Chargement en cours
  success,    // Succès
  error       // Erreur réseau
}
```

**Caractéristiques clés:**
- ✅ **Immutable** : Aucun champ ne peut changer après création
- ✅ **Freezed** : Code généré automatiquement `.freezed.dart`
- ✅ **copyWith()** : Crée une nouvelle instance avec certains champs modifiés
- ✅ **empty()** : Factory pour l'état initial

**Exemple d'utilisation de copyWith():**
```dart
// Au lieu de modifier directement (impossible)
// state.notifications = [...];  // ❌ INTERDIT

// On crée un nouvel état
state = state.copyWith(
  isLoading: false,
  notifications: [...newNotifications],
  error: null,
);
```

---

### 2️⃣ **NotificationRiverpodNotifier** - La Logique

**Fichier:** `lib/features/notification/presentation/providers/notification_riverpod_notifier.dart`

```dart
class NotificationRiverpodNotifier extends Notifier<NotificationState> {
  late final NotificationRepository _repository;
  late final NotificationRealtimeService _realtimeService;
  
  StreamSubscription<AppNotification>? _realtimeSubscription;
  Timer? _restoredStatusTimer;

  @override
  NotificationState build() {
    // Initialise les dépendances
    _repository = ref.watch(notificationRepositoryProvider);
    _realtimeService = ref.watch(notificationRealtimeServiceProvider);

    // Enregistre un callback au moment du cleanup
    ref.onDispose(() => _cleanup());

    // Lance l'initialisation
    _init();

    // Retourne l'état initial
    return NotificationState.empty();
  }

  // ... méthodes publiques ...
}
```

**Responsabilités du Notifier:**

| Responsabilité | Exemple |
|---|---|
| **Gérer l'état** | `state = state.copyWith(...)` |
| **Appeler le repository** | `await _repository.getNotifications(...)` |
| **S'abonner aux streams** | `_realtimeSubscription = stream.listen(...)` |
| **Nettoyer les ressources** | `ref.onDispose(() => _cleanup())` |
| **Notifier les changements** | Automatique avec Riverpod |

**Méthodes principales:**

```dart
// ✅ Charger les notifications (pagination)
Future<void> loadNotifications({bool refresh = false})

// ✅ Charger plus (pagination)
Future<void> loadMore()

// ✅ Charger le nombre de non lus
Future<void> loadUnreadCount()

// ✅ Marquer comme lu
Future<void> markAsRead(String id)

// ✅ Marquer tous comme lus
Future<void> markAllAsRead()

// ✅ Se connecter aux notifications temps réel
Future<void> connectRealtime()

// ✅ Se déconnecter
Future<void> disconnectRealtime()

// ✅ Rafraîchir le count non lus
Future<void> refreshUnreadCount()
```

---

### 3️⃣ **notificationNotifierProvider** - Le Provider Riverpod

**Fichier:** Fin de `notification_riverpod_notifier.dart`

```dart
final notificationNotifierProvider =
    NotifierProvider<NotificationRiverpodNotifier, NotificationState>(
      () => NotificationRiverpodNotifier(),
    );
```

**Ce que ça fait:**
- 🔧 Crée et gère une instance unique de `NotificationRiverpodNotifier`
- 📡 Expose l'état `NotificationState`
- ♻️ Réutilise la même instance (singleton) dans toute l'app
- 🧹 Nettoie les ressources quand plus personne ne l'écoute

---

## Flux de Données

### Scenario : L'utilisateur ouvre l'app

```
1. build() du Notifier s'exécute
   ├─ Initialise _repository et _realtimeService
   ├─ Appelle _init()
   └─ Retourne NotificationState.empty()

2. _init() lance 2 choses en parallèle:
   ├─ S'abonne au stream temps réel: 
   │  _realtimeSubscription = _realtimeService.notificationStream.listen()
   └─ Lance _bootstrapInitialLoad():
      ├─ loadNotifications(refresh: true)
      │  ├─ API GET /notifications?page=1
      │  └─ state = state.copyWith(notifications: [...], isLoading: false)
      └─ loadUnreadCount()
         ├─ API GET /unreadCount
         └─ state = state.copyWith(unreadCount: 5)

3. Widget Consumer reçoit les changements d'état
   ├─ Premier: state = empty()
   ├─ Puis: state = state.copyWith(isLoading: true)  // ← affiche spinner
   ├─ Puis: state = state.copyWith(notifications: [...], isLoading: false)
   └─ Puis: state = state.copyWith(unreadCount: 5)

4. Une notification temps réel arrive
   ├─ Stream émet: AppNotification(...)
   ├─ _handleRealtimeNotification() s'exécute
   └─ state = state.copyWith(
        notifications: [newNotif, ...existing],
        unreadCount: +1
      )

5. Widget se rerend automatiquement ✨
```

---

## Cycle de Vie

### État Complet du Cycle

```
CRÉATION
  ↓
build() → initialise dépendances → _init() → state = empty()
  ↓
ÉCOUTE ACTIVE (ref.watch)
  ├─ Widget rebuilds à chaque changement d'état
  ├─ Les subscriptions aux streams sont actives
  └─ Notifier peut appeler ses méthodes (loadMore(), markAsRead(), etc.)
  ↓
NETTOYAGE (quand plus d'écoute)
  ├─ ref.onDispose() s'exécute
  ├─ _cleanup() cancel les timers et subscriptions
  └─ Ressources libérées
```

### Exemple Concret : Navigation

```dart
// 1. Utilisateur ouvre NotificationsCenterScreen
//    → Consumer détecte et crée une souscription à notificationNotifierProvider
//    → build() du Notifier s'exécute

// 2. Utilisateur regarde les notifications
//    → Les changements d'état mettent à jour la UI

// 3. Utilisateur quitte l'écran
//    → ref.watch() n'est plus actif
//    → Riverpod attend 1 minute avant ref.onDispose()
//    → Les streams et timers sont nettoyés
```

---

## Comment ça Fonctionne Ensemble

### La Recette Magique de Riverpod

```
RÈGLE 1: L'État Décrit TOUT
  └─ Si isLoading = true → affiche spinner
  └─ Si error != null → affiche erreur
  └─ Si notifications.isEmpty → affiche "Aucune notification"

RÈGLE 2: Les Changements d'État Sont Immuables
  └─ state = state.copyWith(...)  // Crée un nouvel objet
  └─ Jamais state.notifications.add(...)  // ❌ Interdit

RÈGLE 3: Les Widgets S'Abonnent et Reçoivent
  └─ Consumer(builder: (context, ref, _) { ... })
  └─ final state = ref.watch(notificationNotifierProvider)
  └─ Le widget rebuild AUTOMATIQUEMENT quand state change

RÈGLE 4: Les Actions Passent par le Notifier
  └─ ref.read(notificationNotifierProvider.notifier).markAsRead(id)
  └─ Le Notifier met à jour l'état
  └─ Tous les Consumers recevant cette prov se rerendent
```

### Diagramme de Synchronisation

```
┌─────────────────────────────────────────────────────────┐
│ APPEL ACTION (ex: markAsRead)                           │
└─────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────┐
│ ref.read(notificationNotifierProvider.notifier).        │
│   markAsRead(id)                                        │
└─────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────┐
│ NotificationRiverpodNotifier.markAsRead(id)             │
│ ├─ appel API                                            │
│ └─ state = state.copyWith(...)  [ATOMIQUE]              │
└─────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────┐
│ Riverpod détecte: state != ancien state                 │
│ → Notifie TOUS les Consumers                            │
└─────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────┐
│ Consumer(builder:) s'exécute (rebuild)                  │
│ ├─ final state = ref.watch(...) [NOUVELLE VALUE]       │
│ └─ Widget affiche la nouvelle UI                        │
└─────────────────────────────────────────────────────────┘
```

---

## Utilisation dans les Widgets

### Pattern 1: Afficher l'État (Lecture Seule)

```dart
Consumer(
  builder: (context, ref, _) {
    final state = ref.watch(notificationNotifierProvider);

    if (state.isLoading && state.notifications.isEmpty) {
      return const CircularProgressIndicator();
    }

    if (state.error != null) {
      return Text('Erreur: ${state.error}');
    }

    return ListView.builder(
      itemCount: state.notifications.length,
      itemBuilder: (context, index) {
        final notif = state.notifications[index];
        return NotificationTile(notification: notif);
      },
    );
  },
)
```

**Clés:**
- ✅ `ref.watch()` = Réactivité (rebuild si change)
- ✅ Lisez directement depuis `state.notifications`, `state.unreadCount`, etc.
- ✅ Ne modifiez jamais le state directement

### Pattern 2: Déclencher une Action

```dart
ElevatedButton(
  onPressed: () async {
    final notifier = ref.read(
      notificationNotifierProvider.notifier
    );
    await notifier.markAsRead(notificationId);
  },
  child: const Text('Marquer comme lu'),
)
```

**Clés:**
- ✅ `ref.read()` = Une seule lecture (pas réactif)
- ✅ `.notifier` = Accès au Notifier pour appeler les méthodes
- ✅ Les changements d'état triggent automatiquement les rebuilt

### Pattern 3: Écouter et Agir (SideEffect)

```dart
ref.listen(notificationNotifierProvider, (previous, next) {
  // previous = ancien état
  // next = nouvel état
  
  if (next.unreadCount != previous?.unreadCount) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${next.unreadCount} non lues')),
    );
  }
});
```

**Cas d'usage:**
- Afficher une notification/toast quand quelque chose change
- Logger les changements
- Déclencher des actions côté effets

### Pattern 4: Convenience Providers (Simplifié)

**Fichier:** `notification_convenience_providers.dart`

```dart
final notificationCountProvider = Provider<int>((ref) {
  final state = ref.watch(notificationNotifierProvider);
  return state.unreadCount;
});
```

**Utilisation simplifiée:**
```dart
// Au lieu de:
final count = ref.watch(notificationNotifierProvider).unreadCount;

// Vous pouvez faire:
final count = ref.watch(notificationCountProvider);
```

---

## Pourquoi C'est Mieux que ChangeNotifier

### Comparaison ChangeNotifier vs Riverpod

| Aspect | ChangeNotifier | Riverpod NotifierProvider |
|--------|---|---|
| **État Immutable** | ❌ Mutable | ✅ Freezed (immuable) |
| **Dépendances** | ❌ GetIt service locator | ✅ Provider graph |
| **Testabilité** | ❌ Difficile (besoin d'override) | ✅ Override providers facilement |
| **État Initial** | ❌ À gérer manuellement | ✅ Dans build() |
| **Cleanup** | ❌ dispose() manuel | ✅ ref.onDispose() |
| **Notifications** | ❌ notifyListeners() manuel | ✅ Automatique |
| **Type-safe** | ❌ Accès de service locator | ✅ Compilé |

### Exemple Concret

#### ❌ Ancien Système (ChangeNotifier + GetIt)

```dart
// Dans service_locator.dart
getIt.registerLazySingleton<NotificationNotifier>(() => ...);

// Dans auth_notifier.dart
final notifier = GetIt.instance<NotificationNotifier>();  // ❌ Runtime risk
await notifier.connectRealtime();

// Dans widget
ListenableBuilder(
  listenable: _notifier,  // ❌ Couplage fort
  builder: (context, child) {
    return Text('${_notifier.unreadCount}');  // ❌ État mutable
  },
)
```

**Problèmes:**
- 🔴 Si GetIt n'a pas enregistré `NotificationNotifier`, crash à runtime
- 🔴 L'état peut changer n'importe où
- 🔴 Difficile à tester (besoin de mocker GetIt)

#### ✅ Nouveau Système (Riverpod)

```dart
// Dans notification_riverpod_notifier.dart
final notificationNotifierProvider = NotifierProvider<...>(...);

// Dans auth_notifier.dart
await ref.read(notificationNotifierProvider.notifier).connectRealtime();

// Dans widget
Consumer(
  builder: (context, ref, _) {
    final count = ref.watch(notificationNotifierProvider).unreadCount;
    return Text('$count');  // ✅ État immuable
  },
)
```

**Avantages:**
- 🟢 Type-safe, compilé
- 🟢 État immuable, prévisible
- 🟢 Testable (override le provider)
- 🟢 Pas de risque d'oubli de registration

---

## Debugging et Monitoring

### 1. Logs de Debug

Le Notifier loggue toutes les actions importantes:

```dart
// Dans loadNotifications()
debugPrint('[NotificationRiverpodNotifier] Loaded ${page.items.length} notifications');

// Dans markAsRead()
debugPrint('[NotificationRiverpodNotifier] Marked notification $id as read');

// Dans connectRealtime()
debugPrint('[NotificationRiverpodNotifier] Connected to real-time service');
```

**Vérifier les logs:**
```bash
# Flutter console affiche les logs [NotificationRiverpodNotifier]
flutter run

# Filtrer dans l'IDE
Logcat: [NotificationRiverpodNotifier]
```

### 2. Inspecter l'État

```dart
// Dans un Consumer
Consumer(
  builder: (context, ref, _) {
    final state = ref.watch(notificationNotifierProvider);
    
    // Afficher l'état complet dans console
    print(state);
    // Output: NotificationState(
    //   notifications: [...],
    //   unreadCount: 5,
    //   isLoading: false,
    //   error: null,
    //   hasMore: true,
    //   currentPage: 1,
    //   networkStatus: idle,
    // )
    
    return const SizedBox();
  },
)
```

### 3. Tracer les Changements

```dart
// Ajouter dans build() d'un Consumer
ref.listen(notificationNotifierProvider, (previous, next) {
  debugPrint('État précédent: $previous');
  debugPrint('Nouvel état: $next');
});
```

### 4. Test Unitaire

```dart
test('markAsRead updates unread count', () async {
  final container = ProviderContainer(
    overrides: [
      notificationRepositoryProvider.overrideWithValue(mockRepository),
    ],
  );

  final notifier = container.read(
    notificationNotifierProvider.notifier
  );
  
  await notifier.markAsRead('123');
  
  final state = container.read(notificationNotifierProvider);
  expect(state.unreadCount, 4);
});
```

---

## Résumé Visuel

```
WIDGET
  │
  ├─ Consumer
  │   └─ ref.watch(notificationNotifierProvider)
  │       → Reçoit NotificationState
  │       → Rebuild quand state change
  │
  └─ Actions
      └─ ref.read(...notifier).markAsRead(id)
          → Appelle la méthode du Notifier
          → Notifier met à jour state
          → Tous les Consumers se rerendent ✨

NOTIFIER (NotificationRiverpodNotifier)
  │
  ├─ build() → initialise + _init()
  ├─ loadNotifications() → API + state.copyWith()
  ├─ loadUnreadCount() → API + state.copyWith()
  ├─ markAsRead(id) → API + state.copyWith()
  └─ connectRealtime() → Stream + state.copyWith()

STATE (NotificationState)
  │
  ├─ notifications: List<AppNotification>
  ├─ unreadCount: int
  ├─ isLoading: bool
  ├─ error: String?
  ├─ hasMore: bool
  ├─ currentPage: int
  └─ networkStatus: enum {idle, loading, success, error}
```

---

## Quick Reference

### Accéder à l'État
```dart
final state = ref.watch(notificationNotifierProvider);
```

### Appeler une Méthode
```dart
ref.read(notificationNotifierProvider.notifier).loadMore();
```

### Écouter les Changements
```dart
ref.listen(notificationNotifierProvider, (previous, next) {
  // do something
});
```

### Convenience Providers
```dart
final count = ref.watch(notificationCountProvider);
final list = ref.watch(notificationListProvider);
```

---

**Dernière mise à jour:** Avril 2026  
**Riverpod Version:** 3.2.1  
**Freezed Version:** 3.1.0
