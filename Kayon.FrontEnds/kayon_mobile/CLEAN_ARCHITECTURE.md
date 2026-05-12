# Clean Architecture - Guide du projet Kayon

## Principes fondamentaux

Ce projet suit les principes de **Clean Architecture** pour garantir :
- ✅ Maintenabilité à long terme
- ✅ Testabilité maximale
- ✅ Indépendance des frameworks
- ✅ Séparation des responsabilités
- ✅ Évolutivité

## Structure des features

Chaque feature suit cette structure :

```
feature_name/
├── data/
│   ├── datasources/      # Communication avec APIs, DB, etc.
│   ├── models/           # Data models avec serialization
│   └── repositories/     # Implémentation des repositories
│
├── domain/
│   ├── entities/         # Business objects (optionnel si models suffisent)
│   ├── repositories/     # Interfaces des repositories (optionnel)
│   └── usecases/         # Business logic
│
└── presentation/
    ├── providers/        # State management (Riverpod)
    ├── screens/          # Pages complètes
    └── widgets/          # Composants réutilisables
```

## Flux de données

```
┌─────────────┐
│   Widget    │ ← User interaction
└──────┬──────┘
       │
       ↓ ref.read()
┌─────────────┐
│  Provider   │ ← State management
│  (Notifier) │
└──────┬──────┘
       │
       ↓ call()
┌─────────────┐
│  Use Case   │ ← Business logic
└──────┬──────┘
       │
       ↓ method()
┌─────────────┐
│ Repository  │ ← Data abstraction
└──────┬──────┘
       │
       ↓ fetch()
┌─────────────┐
│ DataSource  │ ← API/DB calls
└─────────────┘
```

## Dependency Injection avec Riverpod

### Hiérarchie des providers

```dart
// 1. DataSource (singleton via GetIt)
final dataSourceProvider = Provider((ref) => getIt<DataSource>());

// 2. Repository (dépend du datasource)
final repositoryProvider = Provider((ref) {
  final dataSource = ref.watch(dataSourceProvider);
  return RepositoryImpl(dataSource);
});

// 3. Use Case (dépend du repository)
final useCaseProvider = Provider((ref) {
  final repository = ref.watch(repositoryProvider);
  return UseCase(repository);
});

// 4. State Notifier (dépend du use case)
final stateProvider = NotifierProvider<MyNotifier, MyState>(() {
  return MyNotifier();
});
```

### Utilisation dans les widgets

```dart
// ConsumerWidget pour widgets simples
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(stateProvider);
    return Text(state.value);
  }
}

// ConsumerStatefulWidget pour widgets avec état local
class MyScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<MyScreen> createState() => _MyScreenState();
}

class _MyScreenState extends ConsumerState<MyScreen> {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(stateProvider);
    
    return ElevatedButton(
      onPressed: () {
        // Read pour actions one-time
        ref.read(stateProvider.notifier).doSomething();
      },
      child: Text(state.value),
    );
  }
}
```

## Use Cases - Best Practices

### Structure d'un use case

```dart
class MyUseCase {
  final MyRepository repository;
  
  MyUseCase(this.repository);
  
  Future<Result> call({required String param}) async {
    try {
      // Validation
      if (param.isEmpty) {
        throw ValidationException('Param is required');
      }
      
      // Business logic
      final data = await repository.getData(param);
      
      // Transformation si nécessaire
      return Result.success(data);
    } catch (e) {
      return Result.failure(e);
    }
  }
}
```

### Règles pour les use cases

1. **Un use case = une action métier**
2. **Pas de dépendance sur Flutter**
3. **Facilement testable**
4. **Gestion des erreurs explicite**
5. **Validation des inputs**

## State Management avec Riverpod 3.x

### Notifier pattern

```dart
// 1. Définir l'état (immutable)
class MyState {
  final String value;
  final bool isLoading;
  final String? error;
  
  MyState({
    required this.value,
    this.isLoading = false,
    this.error,
  });
  
  MyState copyWith({
    String? value,
    bool? isLoading,
    String? error,
  }) {
    return MyState(
      value: value ?? this.value,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// 2. Créer le notifier
class MyNotifier extends Notifier<MyState> {
  late final MyUseCase _useCase;
  
  @override
  MyState build() {
    _useCase = ref.watch(useCaseProvider);
    return MyState(value: '');
  }
  
  Future<void> doSomething() async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final result = await _useCase.call(param: state.value);
      state = state.copyWith(
        isLoading: false,
        value: result.data,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

// 3. Créer le provider
final myStateProvider = NotifierProvider<MyNotifier, MyState>(
  MyNotifier.new,
);
```

## Error Handling

### Stratégie globale

```dart
// 1. Use Case level
class MyUseCase {
  Future<Result<T>> call() async {
    try {
      final data = await repository.getData();
      return Result.success(data);
    } on NetworkException catch (e) {
      return Result.failure(NetworkError(e.message));
    } on ValidationException catch (e) {
      return Result.failure(ValidationError(e.message));
    } catch (e) {
      return Result.failure(UnknownError());
    }
  }
}

// 2. Notifier level
class MyNotifier extends Notifier<MyState> {
  Future<void> action() async {
    try {
      final result = await _useCase.call();
      result.when(
        success: (data) => state = state.copyWith(data: data),
        failure: (error) => state = state.copyWith(error: error.message),
      );
    } catch (e) {
      state = state.copyWith(error: 'Erreur inattendue');
    }
  }
}

// 3. UI level
Widget build(BuildContext context, WidgetRef ref) {
  final state = ref.watch(myStateProvider);
  
  if (state.error != null) {
    return ErrorWidget(message: state.error!);
  }
  
  return SuccessWidget(data: state.data);
}
```

## Testing Strategy

### 1. Unit Tests - Use Cases

```dart
test('should return success when data is valid', () async {
  // Arrange
  final mockRepository = MockRepository();
  final useCase = MyUseCase(mockRepository);
  
  when(mockRepository.getData()).thenAnswer((_) async => mockData);
  
  // Act
  final result = await useCase.call();
  
  // Assert
  expect(result.isSuccess, true);
  verify(mockRepository.getData()).called(1);
});
```

### 2. Widget Tests - Presentation

```dart
testWidgets('should display data when loaded', (tester) async {
  // Arrange
  final container = ProviderContainer(
    overrides: [
      myStateProvider.overrideWith(() => MockNotifier()),
    ],
  );
  
  // Act
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MyWidget(),
    ),
  );
  
  // Assert
  expect(find.text('Expected Data'), findsOneWidget);
});
```

### 3. Integration Tests

```dart
testWidgets('full user flow', (tester) async {
  await tester.pumpWidget(MyApp());
  
  // Navigate
  await tester.tap(find.byIcon(Icons.settings));
  await tester.pumpAndSettle();
  
  // Edit
  await tester.enterText(find.byType(TextField), 'New Value');
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
  
  // Verify
  expect(find.text('Success'), findsOneWidget);
});
```

## Code Style & Conventions

### Naming

```dart
// Classes: PascalCase
class UserRepository {}

// Variables/Functions: camelCase
final userName = 'John';
void getUserData() {}

// Constants: camelCase avec const
const maxRetries = 3;

// Private: prefix avec _
final _privateField = '';
void _privateMethod() {}

// Providers: descriptive suffix
final userRepositoryProvider = Provider(...);
final updateProfileUseCaseProvider = Provider(...);
final profileFormStateProvider = NotifierProvider(...);
```

### File Organization

```dart
// 1. Imports (groupés et triés)
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/usecases/my_usecase.dart';
import '../providers/my_provider.dart';

// 2. Constants
const kDefaultPadding = 16.0;

// 3. Providers
final myProvider = Provider(...);

// 4. Classes
class MyWidget extends ConsumerWidget {
  // 4.1 Fields
  final String title;
  
  // 4.2 Constructor
  const MyWidget({required this.title});
  
  // 4.3 Lifecycle methods
  @override
  Widget build(BuildContext context, WidgetRef ref) {}
  
  // 4.4 Public methods
  void publicMethod() {}
  
  // 4.5 Private methods
  void _privateMethod() {}
}
```

## Performance Best Practices

### 1. Provider optimization

```dart
// ❌ Bad: Recalcule tout à chaque changement
final userProvider = Provider((ref) {
  final users = ref.watch(usersProvider);
  return users.where((u) => u.isActive).toList();
});

// ✅ Good: Utilise select pour écouter seulement ce qui change
final activeUsersProvider = Provider((ref) {
  return ref.watch(
    usersProvider.select((users) => 
      users.where((u) => u.isActive).toList()
    ),
  );
});
```

### 2. Widget rebuilds

```dart
// ❌ Bad: Tout le widget rebuild
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myStateProvider);
    
    return Column(
      children: [
        Text(state.title),
        ExpensiveWidget(data: state.data),
      ],
    );
  }
}

// ✅ Good: Seulement ce qui change rebuild
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Consumer(
          builder: (context, ref, _) {
            final title = ref.watch(
              myStateProvider.select((s) => s.title)
            );
            return Text(title);
          },
        ),
        ExpensiveWidget(data: ref.watch(
          myStateProvider.select((s) => s.data)
        )),
      ],
    );
  }
}
```

## Checklist pour nouvelle feature

- [ ] Structure des dossiers (data/domain/presentation)
- [ ] Models avec fromJson/toJson
- [ ] DataSource avec gestion d'erreurs
- [ ] Repository implementation
- [ ] Use cases avec validation
- [ ] Providers Riverpod
- [ ] State management avec Notifier
- [ ] UI avec ConsumerWidget/ConsumerStatefulWidget
- [ ] Error handling à tous les niveaux
- [ ] Tests unitaires (use cases)
- [ ] Tests widgets (presentation)
- [ ] Documentation (README.md)

## Ressources

- [Clean Architecture (Uncle Bob)](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Riverpod Documentation](https://riverpod.dev/)
- [Flutter Best Practices](https://flutter.dev/docs/development/best-practices)
- [Effective Dart](https://dart.dev/guides/language/effective-dart)
