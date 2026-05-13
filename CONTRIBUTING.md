# Guide de contribution - Kayon

Merci d'être intéressé par la contribution à Kayon! Ce guide t'explique comment contribuer efficacement.

## Table des matières

1. [Code de conduite](#code-de-conduite)
2. [Avant de commencer](#avant-de-commencer)
3. [Setup de développement](#setup-de-développement)
4. [Workflow de contribution](#workflow-de-contribution)
5. [Standards de code](#standards-de-code)
6. [Commits & Pull Requests](#commits--pull-requests)
7. [Testing](#testing)

---

## Code de conduite

- 🤝 Sois respectueux et inclusif
- 🎯 Reste focalisé sur l'objectif
- ❌ Pas de spam, harassment, ou discrimination
- 📚 Aide les autres à apprendre

---

## Avant de commencer

### Vérifier si ton idée est alignée

1. **Check les issues existantes** pour éviter les doublons
2. **Ouvre une discussion** pour les features majeures
3. **Demande l'accord** avant de commencer du travail significatif

### Types de contributions acceptées

✅ **Acceptés**:
- Bug fixes
- Optimisations de performance
- Corrections de documentation
- Améliorations de tests
- Nouvelles features (avec discussion)

❌ **Non acceptés**:
- Changements de architecture sans discussion
- Dépendances majeures non approuvées
- Code avec dépendances propriétaires

---

## Setup de développement

### Prérequis

```bash
# Cloner le repo
git clone https://github.com/ekayhong/Kayon.git
cd Kayon

# Backend (.NET 9)
dotnet --version  # 9.0+

# Mobile (Flutter)
flutter --version  # latest

# Web (Node.js)
node --version    # 20+
npm --version     # 10+

# Autres
docker --version
git --version     # 2.40+
```

### Installation locale

```bash
# Voir DEPLOYMENT.md pour le setup complet
# Résumé:
cd Kayon.Backend
cp .env.example .env.local
# Éditer .env.local avec tes valeurs

docker-compose up -d mongodb
dotnet restore
dotnet run
```

---

## Workflow de contribution

### Règle de base: `main` doit rester protégée

Le dépôt doit passer par une Pull Request pour chaque changement. En pratique:

- pas de push direct sur `main`
- reviews obligatoires avant merge
- merge uniquement après validation des checks CI

Cette règle se configure dans les settings GitHub du dépôt via une protection de branche ou un ruleset. Le fichier [`.github/CODEOWNERS`](.github/CODEOWNERS) complète cette protection en forçant une revue du propriétaire du dépôt.

### Configuration GitHub recommandée

Dans GitHub, va dans `Settings` -> `Branches` puis configure `main` avec:

- `Require a pull request before merging`
- `Require approvals` = 1 minimum
- `Require review from Code Owners`
- `Dismiss stale pull request approvals when new commits are pushed`
- `Require status checks to pass before merging`
- `Require branches to be up to date before merging`
- `Block force pushes`
- `Block deletions`
- `Restrict who can push to matching branches` si tu veux une liste blanche stricte

Si tu utilises les rulesets GitHub, applique les mêmes règles au branch cible `main`.

Résultat attendu : impossible de merger ou pousser directement sur `main` sans PR, review et checks verts.

### 1. Crée une branche

```bash
# À partir de main
git checkout main
git pull origin main

# Crée ta branche (format: type/short-description)
git checkout -b fix/hero-search-navigation
# ou
git checkout -b feat/contact-export-csv
# ou
git checkout -b docs/deployment-guide
```

**Types de branche acceptés**:
- `fix/` - bug fixes
- `feat/` - new features
- `perf/` - performance improvements
- `refactor/` - code refactoring
- `docs/` - documentation
- `test/` - test improvements
- `ci/` - CI/CD updates

### 2. Code ta solution

```bash
# Développe localement
# Teste régulièrement
flutter test
dotnet test
npm test

# Commit régulièrement
git add .
git commit -m "fix: resolve tab controller lifecycle issue"
```

### 3. Ouvre une Pull Request

```bash
# Push ta branche
git push origin fix/hero-search-navigation

# Ouvre PR sur GitHub avec:
# - Titre descriptif
# - Description du problème + solution
# - Screenshots/videos si UI changes
# - Tests ajoutés
```

### 4. Code Review

- Réponds aux commentaires
- Explique tes choix de design
- Accepte les suggestions constructives
- Sois patient ⏳

### 5. Merge

Once approuvé:
```bash
# Ensure ta branche est à jour
git pull origin main

# Rebase si nécessaire
git rebase main

# Force push de ta branche
git push origin fix/hero-search-navigation --force-with-lease

# Merge via UI GitHub uniquement (Squash + Merge recommandé)
```

Si `main` est protégée correctement, un merge direct ou un push direct sera bloqué par GitHub.

---

## Standards de code

### Backend (.NET/C#)

**Conventions**:
```csharp
// ✅ Bon
public class PropertyService
{
    public async Task<PropertyDto> GetPropertyAsync(string propertyId)
    {
        var property = await _repository.GetAsync(propertyId);
        return _mapper.Map<PropertyDto>(property);
    }
}

// ❌ Mauvais
public PropertyDto getProperty(string id) {
  var p = repo.get(id);
  return mapper.map(p);
}
```

**Règles**:
- PascalCase pour classes et méthodes publiques
- camelCase pour variables locales
- `_camelCase` pour fields privés
- Async/await toujours
- null-safety checks
- Logguer les erreurs

### Frontend Mobile (Dart/Flutter)

**Conventions**:
```dart
// ✅ Bon
class HeroSearchBar extends ConsumerStatefulWidget {
  const HeroSearchBar({super.key});

  @override
  ConsumerState<HeroSearchBar> createState() => _HeroSearchBarState();
}

// ❌ Mauvais
class herosearchbar extends StatefulWidget {
  @override
  State createState() => _state();
}
```

**Règles**:
- `PascalCase` pour classes
- `camelCase` pour variables/méthodes
- Utilise Riverpod pour state management
- Ajoute des `const` constructors
- Format avec `dart format`
- Linter: run `flutter analyze`

### Frontend Web (Vue/TypeScript)

**Conventions**:
```vue
<!-- ✅ Bon -->
<script setup lang="ts">
import { ref } from 'vue';

interface Property {
  id: string;
  title: string;
}

const properties = ref<Property[]>([]);
</script>

<!-- ❌ Mauvais -->
<script>
import { ref } from 'vue';
const props = ref([]);
</script>
```

**Règles**:
- `<script setup>` pour composants
- Utilise TypeScript strictement
- JSDoc pour props/emits complexes
- BEM pour CSS classes
- Format avec Prettier
- Linter: run `npm run lint`

### Documentation

**Règles**:
- English ou French acceptés (sois consistant)
- Markdown format
- Code examples avec syntaxe highlighting
- Liens internes relatifs
- Explique le "pourquoi", pas juste le "quoi"

---

## Commits & Pull Requests

### Message de commit (Conventional Commits)

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Format**:
```bash
# ✅ Bon
git commit -m "fix(mobile): resolve hero search navigation to properties tab"
git commit -m "feat(api): add bulk property import endpoint"
git commit -m "docs(deployment): add multi-region setup guide"

# ❌ Mauvais
git commit -m "fix stuff"
git commit -m "WIP"
git commit -m "Update"
```

**Types acceptés**:
- `feat` - nouvelle feature
- `fix` - bug fix
- `docs` - documentation
- `style` - formatage/style (pas de logic change)
- `refactor` - code refactoring
- `perf` - optimization
- `test` - test ajout/modification
- `ci` - CI/CD changes
- `chore` - dépendances, config, etc.

### Pull Request

**Titre**:
```
fix: resolve tab controller lifecycle issue in property form
```

**Description**:
```markdown
## Problem
The PropertyFormScreen throws "setState() called during build" when advancing steps.

## Root Cause
TabController.animateTo() was called during didUpdateWidget phase, triggering setState() during frame build.

## Solution
Deferred the animation to postFrameCallback using WidgetsBinding.instance.addPostFrameCallback().

## Testing
- ✅ PropertyFormScreen.advances_to_next_step_in_edit_mode passes
- ✅ All 28 tests pass locally
- ✅ Tested on device (Android emulator)

## Screenshots
[Before] - Error in console
[After] - Smooth navigation between steps
```

**Checklist à inclure**:
- [ ] Tous les tests passent
- [ ] Documentation mise à jour si nécessaire
- [ ] Pas de breaking changes (ou justifié)
- [ ] Code reviewed par au moins 1 personne
- [ ] Commits squashed et nettoyés

---

## Testing

### Backend (.NET)

```bash
# Run tous les tests
dotnet test

# Run tests d'un projet spécifique
dotnet test Kayon.Backend/Kayon.Api.Tests/Kayon.Api.Tests.csproj

# Run avec coverage
dotnet test /p:CollectCoverage=true
```

**Guidelines**:
- Test coverage minimum: 70%
- Nommage: `MethodName_Scenario_ExpectedResult`
- Arrange-Act-Assert pattern
- Mock les dépendances externes

### Mobile (Flutter)

```bash
# Run tous les tests
flutter test

# Run tests d'un fichier
flutter test test/features/dashboard/widgets/hero_search_bar_test.dart

# Avec coverage
flutter test --coverage
```

**Guidelines**:
- Test coverage minimum: 80% pour UI critiques
- Utilise `ProviderScope` pour Riverpod
- Mock les APIs avec `mockito`

### Web (Vue)

```bash
# Run tous les tests
npm test

# Watch mode
npm run test:watch

# Avec coverage
npm run test:coverage
```

**Guidelines**:
- Test coverage minimum: 70%
- Utilise Vitest
- Mock les APIs avec `vitest.mock()`

---

## FAQ

**Q: Combien de temps avant retour sur ma PR?**
A: Généralement 2-7 jours, dépend des reviewers

**Q: Mes commits sont mélangés, comment faire?**
A: ```bash
git rebase -i HEAD~5
# Puis squash les commits

git push origin ma-branche --force-with-lease
```

**Q: Je dois changer la base de données?**
A: Crée une issue d'abord, on discute l'impact architecture

**Q: Je peux utiliser une nouvelle dépendance?**
A: Ouvre une issue avant! Les dépendances doivent être:
   - Actively maintained
   - Bien documentées
   - Légalement compatibles (MIT, Apache, etc.)

**Q: J'ai broken la main branche en accidentément?**
A: Contact un maintainer immédiatement, on peut revert

---

## Ressources

- [ARCHITECTURE.md](ARCHITECTURE.md) - Vue d'ensemble architecture
- [DEPLOYMENT.md](DEPLOYMENT.md) - Guide de déploiement
- [.github/workflows/](https://github.com/ekayhong/Kayon/tree/main/.github/workflows) - CI/CD pipelines
- [Issues](https://github.com/ekayhong/Kayon/issues) - Bug reports & feature requests

---

Merci de contribuer à Kayon! 🙏
