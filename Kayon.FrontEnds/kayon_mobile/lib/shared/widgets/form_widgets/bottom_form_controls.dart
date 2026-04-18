import 'package:flutter/material.dart';

/// Contrôles de formulaire fixés en bas de l'écran
/// Utilisé dans Contact et Property creation/edit
class BottomFormControls extends StatelessWidget {
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final int currentStep;
  final int totalSteps;
  final bool isSaving;
  final bool isDisabled;
  final String? previousLabel;
  final String? nextLabel;
  final String? finalLabel;
  final String? savingLabel;

  const BottomFormControls({
    this.onPrevious,
    this.onNext,
    required this.currentStep,
    required this.totalSteps,
    this.isSaving = false,
    this.isDisabled = false,
    this.previousLabel,
    this.nextLabel,
    this.finalLabel,
    this.savingLabel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isFirst = currentStep == 0;
    final isLast = currentStep == totalSteps - 1;
    final theme = Theme.of(context);

    final effectivePreviousLabel = previousLabel ?? 'Précédent';
    final effectiveNextLabel = nextLabel ?? 'Suivant';
    final effectiveFinalLabel = finalLabel ?? 'Créer';
    final effectiveSavingLabel = savingLabel ?? 'Enregistrement...';

    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          border: Border(top: BorderSide(color: theme.dividerColor, width: 1)),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Previous button
            if (!isFirst)
              OutlinedButton.icon(
                onPressed: isDisabled ? null : onPrevious,
                icon: const Icon(Icons.arrow_back),
                label: Text(effectivePreviousLabel),
              )
            else
              const SizedBox(width: 100), // Spacer pour l'alignement
            // Step indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${currentStep + 1}/$totalSteps',
                style: theme.textTheme.labelMedium,
              ),
            ),

            // Next/Save button
            ElevatedButton.icon(
              onPressed: isDisabled || isSaving ? null : onNext,
              icon: Icon(isLast ? Icons.check : Icons.arrow_forward),
              label: Text(
                isSaving
                    ? effectiveSavingLabel
                    : (isLast ? effectiveFinalLabel : effectiveNextLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
