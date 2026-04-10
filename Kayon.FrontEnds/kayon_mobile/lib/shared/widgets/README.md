# Widgets Partagés

Ce dossier contient les widgets réutilisables à travers toute l'application.

## Widgets disponibles

### AgencyWarningWidget
Widget d'avertissement affiché lorsqu'aucune agence n'est sélectionnée.

**Utilisation :**
```dart
AgencyWarningWidget(
  message: 'Veuillez sélectionner une agence avant de continuer',
)
```

**Utilisé dans :**
- `PropertyCreatePage`
- `ContactCreatePage`

---

### StepControlsWidget
Widget de contrôles pour les steppers (boutons Précédent/Suivant/Créer).

**Utilisation :**
```dart
StepControlsWidget(
  currentStep: 0,
  totalSteps: 3,
  isSaving: false,
  isDisabled: false,
  onStepCancel: () => _prevStep(),
  onStepContinue: () => _nextStep(),
  finalButtonLabel: 'Créer',
  savingLabel: 'Enregistrement...',
)
```

**Utilisé dans :**
- `PropertyStepperWidget`
- `ContactCreatePage`

---

### ThousandsSeparatorInputFormatter
Formateur de texte pour ajouter des séparateurs de milliers aux nombres.

**Utilisation :**
```dart
TextFormField(
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly,
    ThousandsSeparatorInputFormatter(),
  ],
)
```

**Utilisé dans :**
- `StepGeneralInfo` (Property)
- `StepProfile` (Contact)

---

## Bonnes pratiques

1. **Réutilisabilité** : Avant de créer un nouveau widget, vérifiez si un widget similaire existe déjà ici
2. **Documentation** : Documentez chaque nouveau widget ajouté avec des exemples d'utilisation
3. **Paramètres** : Rendez les widgets configurables via des paramètres plutôt que de dupliquer le code
4. **Tests** : Ajoutez des tests unitaires pour les widgets partagés critiques
