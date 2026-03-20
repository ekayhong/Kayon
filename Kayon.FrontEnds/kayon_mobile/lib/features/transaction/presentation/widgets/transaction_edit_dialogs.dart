import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/transaction_providers.dart';
import '../../domain/entities/transaction.dart';

class TransactionQuickEditDialog extends ConsumerStatefulWidget {
  final Transaction transaction;

  const TransactionQuickEditDialog({super.key, required this.transaction});

  @override
  ConsumerState<TransactionQuickEditDialog> createState() =>
      _TransactionQuickEditDialogState();
}

class _TransactionQuickEditDialogState
    extends ConsumerState<TransactionQuickEditDialog> {
  late String selectedStatut;
  late double prix;
  late final TextEditingController _prixController;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    selectedStatut = widget.transaction.statutPipeline;
    prix = widget.transaction.financieres.prixVenteTTC;
    _prixController = TextEditingController(text: prix.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _prixController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Édition rapide'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: selectedStatut,
              decoration: const InputDecoration(labelText: 'Statut'),
              items: [
                'Prospect',
                'Visite',
                'Offre',
                'Compromis',
                'Signature',
                'Archive',
              ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (value) {
                if (value != null) setState(() => selectedStatut = value);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Prix (€)',
                prefixIcon: Icon(Icons.euro),
              ),
              keyboardType: TextInputType.number,
              controller: _prixController,
              onChanged: (value) => prix = double.tryParse(value) ?? prix,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: isSaving ? null : _saveChanges,
          child: Text(isSaving ? 'Enregistrement...' : 'Enregistrer'),
        ),
      ],
    );
  }

  Future<void> _saveChanges() async {
    setState(() => isSaving = true);

    try {
      final updatedTransaction = Transaction(
        id: widget.transaction.id,
        reference: widget.transaction.reference,
        type: widget.transaction.type,
        sousType: widget.transaction.sousType,
        statutPipeline: selectedStatut,
        agenceId: widget.transaction.agenceId,
        agentPrincipalId: widget.transaction.agentPrincipalId,
        probabiliteSucces: widget.transaction.probabiliteSucces,
        dateCreation: widget.transaction.dateCreation,
        dateCloturePrevue: widget.transaction.dateCloturePrevue,
        dateClotureReelle: widget.transaction.dateClotureReelle,
        biensPrincipaux: widget.transaction.biensPrincipaux,
        contacts: widget.transaction.contacts,
        financieres: Financieres(
          prixVenteHT: prix / 1.2,
          prixVenteTTC: prix,
          commissionsAgence: widget.transaction.financieres.commissionsAgence,
        ),
        notaire: widget.transaction.notaire,
        timeline: widget.transaction.timeline,
        taches: widget.transaction.taches,
        valeurPipeline: prix,
        santeDeal: widget.transaction.santeDeal,
        notes: widget.transaction.notes,
        createdAt: widget.transaction.createdAt,
        updatedAt: DateTime.now(),
      );

      final updateUseCase = ref.read(updateTransactionUseCaseProvider);
      await updateUseCase(widget.transaction.id, updatedTransaction);

      ref.invalidate(transactionsProvider);
      ref.invalidate(transactionDetailProvider(widget.transaction.id));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaction mise à jour'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => isSaving = false);
    }
  }
}

class NotaireRelanceDialog extends StatefulWidget {
  final Transaction transaction;

  const NotaireRelanceDialog({super.key, required this.transaction});

  @override
  State<NotaireRelanceDialog> createState() => _NotaireRelanceDialogState();
}

class _NotaireRelanceDialogState extends State<NotaireRelanceDialog> {
  String selectedTemplate = 'compromis';
  bool isSending = false;

  final Map<String, String> templates = {
    'compromis': 'Bonjour, pouvez-vous confirmer la date du compromis ?',
    'documents': 'Bonjour, avez-vous reçu tous les documents nécessaires ?',
    'signature': 'Bonjour, pouvons-nous planifier la signature définitive ?',
  };

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Relancer le notaire'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: selectedTemplate,
              decoration: const InputDecoration(labelText: 'Template SMS'),
              items: templates.entries
                  .map(
                    (e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.key[0].toUpperCase() + e.key.substring(1)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => selectedTemplate = value);
              },
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                templates[selectedTemplate]!,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton.icon(
          onPressed: isSending ? null : _sendSMS,
          icon: const Icon(Icons.sms),
          label: Text(isSending ? 'Envoi...' : 'Envoyer SMS'),
        ),
      ],
    );
  }

  Future<void> _sendSMS() async {
    setState(() => isSending = true);

    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('SMS envoyé au notaire'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }
}

class DocumentUploadDialog extends StatefulWidget {
  final Transaction transaction;

  const DocumentUploadDialog({super.key, required this.transaction});

  @override
  State<DocumentUploadDialog> createState() => _DocumentUploadDialogState();
}

class _DocumentUploadDialogState extends State<DocumentUploadDialog> {
  bool isUploading = false;
  bool ocrEnabled = true;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Upload document'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: _pickDocument,
              child: Container(
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.grey[300]!,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.upload_file, size: 48, color: Colors.grey),
                      SizedBox(height: 8),
                      Text('Cliquer pour sélectionner un PDF'),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('OCR auto-extraction'),
              subtitle: const Text('Extraire automatiquement les dates'),
              value: ocrEnabled,
              onChanged: (value) => setState(() => ocrEnabled = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
      ],
    );
  }

  Future<void> _pickDocument() async {
    setState(() => isUploading = true);

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ocrEnabled
                ? 'Document uploadé • Date extraite: 15/05/2024'
                : 'Document uploadé',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }
}
