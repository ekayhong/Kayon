import 'package:flutter/material.dart';

/// Widget de contrôles pour les steppers (boutons Précédent/Suivant/Créer).
/// Utilisé dans les pages de création avec stepper (contacts, propriétés, etc.).
class StepControlsWidget extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final bool isSaving;
  final bool isDisabled;
  final VoidCallback? onStepCancel;
  final VoidCallback? onStepContinue;
  final String? finalButtonLabel;
  final String? savingLabel;

  const StepControlsWidget({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.isSaving,
    required this.isDisabled,
    this.onStepCancel,
    this.onStepContinue,
    this.finalButtonLabel,
    this.savingLabel,
  });

  @override
  Widget build(BuildContext context) {
    final isLastStep = currentStep == totalSteps - 1;
    
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          if (currentStep > 0) ...[
            TextButton(
              onPressed: onStepCancel,
              child: const Text('Précédent'),
            ),
            const SizedBox(width: 8),
          ],
          ElevatedButton(
            onPressed: isDisabled ? null : onStepContinue,
            child: Text(
              isLastStep
                  ? (isSaving 
                      ? (savingLabel ?? 'Enregistrement...') 
                      : (finalButtonLabel ?? 'Créer'))
                  : 'Suivant',
            ),
          ),
        ],
      ),
    );
  }
}
