import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/contact.dart';
import '../providers/contact_providers.dart';
import '../../../../shared/widgets/thousands_separator_formatter.dart';

// Placeholder for StepProfile
class StepProfile extends StatelessWidget {
  final List<ContactRole> selectedRoles;
  final BuyerProfile? buyerProfile;
  final ValueChanged<BuyerProfile?> onBuyerProfileChanged;
  final TenantProfile? tenantProfile;
  final ValueChanged<TenantProfile?> onTenantProfileChanged;
  final OwnerProfile? ownerProfile;
  final ValueChanged<OwnerProfile?> onOwnerProfileChanged;

  const StepProfile({
    required this.selectedRoles,
    required this.buyerProfile,
    required this.onBuyerProfileChanged,
    required this.tenantProfile,
    required this.onTenantProfileChanged,
    required this.ownerProfile,
    required this.onOwnerProfileChanged,
    super.key,
  });

  String _formatNumber(double? value) {
    if (value == null) return '';
    final formatter = NumberFormat('#,###', 'fr_FR');
    return formatter.format(value.toInt());
  }

  double? _parseNumber(String value) {
    if (value.isEmpty) return null;
    final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
    return double.tryParse(cleaned);
  }

  @override
  Widget build(BuildContext context) {
    final isBuyer = selectedRoles.contains(ContactRole.buyer);
    final isTenant = selectedRoles.contains(ContactRole.tenant);
    final isOwner = selectedRoles.contains(ContactRole.owner);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isBuyer) ...[
            const SizedBox(height: 16),
            Text(
              'Profil Acheteur',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _formatNumber(buyerProfile?.budgetMin),
              decoration: const InputDecoration(
                labelText: 'Budget min',
                suffixText: '€',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                ThousandsSeparatorInputFormatter(),
              ],
              onChanged: (val) => onBuyerProfileChanged(
                BuyerProfile(
                  budgetMin: _parseNumber(val),
                  budgetMax: buyerProfile?.budgetMax,
                  financingStatus: buyerProfile?.financingStatus,
                  purchaseHorizon: buyerProfile?.purchaseHorizon,
                  propertyTypesWanted: buyerProfile?.propertyTypesWanted ?? [],
                  preferredNeighborhoods:
                      buyerProfile?.preferredNeighborhoods ?? [],
                  renovationTolerance: buyerProfile?.renovationTolerance,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _formatNumber(buyerProfile?.budgetMax),
              decoration: const InputDecoration(
                labelText: 'Budget max',
                suffixText: '€',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                ThousandsSeparatorInputFormatter(),
              ],
              onChanged: (val) => onBuyerProfileChanged(
                BuyerProfile(
                  budgetMin: buyerProfile?.budgetMin,
                  budgetMax: _parseNumber(val),
                  financingStatus: buyerProfile?.financingStatus,
                  purchaseHorizon: buyerProfile?.purchaseHorizon,
                  propertyTypesWanted: buyerProfile?.propertyTypesWanted ?? [],
                  preferredNeighborhoods:
                      buyerProfile?.preferredNeighborhoods ?? [],
                  renovationTolerance: buyerProfile?.renovationTolerance,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: buyerProfile?.financingStatus ?? '',
              decoration: const InputDecoration(
                labelText: 'Statut de financement',
              ),
              onChanged: (val) => onBuyerProfileChanged(
                BuyerProfile(
                  budgetMin: buyerProfile?.budgetMin,
                  budgetMax: buyerProfile?.budgetMax,
                  financingStatus: val,
                  purchaseHorizon: buyerProfile?.purchaseHorizon,
                  propertyTypesWanted: buyerProfile?.propertyTypesWanted ?? [],
                  preferredNeighborhoods:
                      buyerProfile?.preferredNeighborhoods ?? [],
                  renovationTolerance: buyerProfile?.renovationTolerance,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (isTenant) ...[
            const SizedBox(height: 16),
            Text(
              'Profil Locataire',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _formatNumber(tenantProfile?.monthlyCapacity),
              decoration: const InputDecoration(
                labelText: 'Capacité mensuelle',
                suffixText: '€/mois',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                ThousandsSeparatorInputFormatter(),
              ],
              onChanged: (val) => onTenantProfileChanged(
                TenantProfile(
                  monthlyCapacity: _parseNumber(val),
                  preferredDuration: tenantProfile?.preferredDuration,
                  leaseType: tenantProfile?.leaseType,
                  numberOfLeasesSigned:
                      tenantProfile?.numberOfLeasesSigned ?? 0,
                  incidents: tenantProfile?.incidents ?? 0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: tenantProfile?.preferredDuration ?? '',
              decoration: const InputDecoration(labelText: 'Durée préférée'),
              onChanged: (val) => onTenantProfileChanged(
                TenantProfile(
                  monthlyCapacity: tenantProfile?.monthlyCapacity,
                  preferredDuration: val,
                  leaseType: tenantProfile?.leaseType,
                  numberOfLeasesSigned:
                      tenantProfile?.numberOfLeasesSigned ?? 0,
                  incidents: tenantProfile?.incidents ?? 0,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (isOwner) ...[
            const SizedBox(height: 16),
            Text(
              'Profil Propriétaire',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: ownerProfile?.strategy ?? '',
              decoration: const InputDecoration(labelText: 'Stratégie'),
              onChanged: (val) => onOwnerProfileChanged(
                OwnerProfile(
                  portfolioPropertyIds:
                      ownerProfile?.portfolioPropertyIds ?? [],
                  strategy: val,
                  serenityIndex: ownerProfile?.serenityIndex,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (!isBuyer && !isTenant && !isOwner)
            const Text('Aucun rôle sélectionné pour le profil.'),
        ],
      ),
    );
  }
}

// Placeholder for StepLiaisons
class StepLiaisons extends StatelessWidget {
  final List<String> linkedPropertyIds;
  final ValueChanged<List<String>> onLinkedPropertyIdsChanged;
  final List<String> linkedDealIds;
  final ValueChanged<List<String>> onLinkedDealIdsChanged;

  const StepLiaisons({
    required this.linkedPropertyIds,
    required this.onLinkedPropertyIdsChanged,
    required this.linkedDealIds,
    required this.onLinkedDealIdsChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Propriétés liées',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '${linkedPropertyIds.length} propriété(s) liée(s)',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Fonctionnalité à venir : Sélection de propriétés',
                  ),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Lier une propriété'),
          ),
          const SizedBox(height: 24),
          Text('Deals liés', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            '${linkedDealIds.length} deal(s) lié(s)',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: () => _showCreateDealDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Créer un deal'),
          ),
        ],
      ),
    );
  }

  void _showCreateDealDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Créer un deal'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'La fonctionnalité de gestion des deals est en cours de développement.',
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 16),
            Text(
              'Prochainement, vous pourrez :',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text('• Créer des deals liés aux contacts'),
            Text('• Suivre le pipeline de vente'),
            Text('• Gérer les offres et négociations'),
            Text('• Suivre les commissions'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Compris'),
          ),
        ],
      ),
    );
  }
}

// Placeholder for StepFirstAction
class StepFirstAction extends ConsumerStatefulWidget {
  final String? firstActionNote;
  final ValueChanged<String?> onFirstActionNoteChanged;
  final List<ContactInteraction> interactions;
  final ValueChanged<List<ContactInteraction>> onInteractionsChanged;
  final String? contactId;

  const StepFirstAction({
    required this.firstActionNote,
    required this.onFirstActionNoteChanged,
    this.interactions = const [],
    required this.onInteractionsChanged,
    this.contactId,
    super.key,
  });

  @override
  ConsumerState<StepFirstAction> createState() => _StepFirstActionState();
}

class _StepFirstActionState extends ConsumerState<StepFirstAction> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Timeline & Tâches',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showAddInteractionDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Ajouter une interaction'),
          ),
          const SizedBox(height: 16),
          if (widget.interactions.isEmpty)
            const Text(
              'Aucune interaction',
              style: TextStyle(color: Colors.grey),
            )
          else
            ...widget.interactions.map(
              (i) => _buildInteractionTile(context, i),
            ),
          const SizedBox(height: 24),
          Text('Note', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: widget.firstActionNote,
            decoration: const InputDecoration(
              labelText: 'Note de première action',
              hintText: 'Ajouter une note...',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            onChanged: widget.onFirstActionNoteChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionTile(
    BuildContext context,
    ContactInteraction interaction,
  ) {
    final index = widget.interactions.indexOf(interaction);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(_getInteractionIcon(interaction.type)),
        ),
        title: Text(interaction.type),
        subtitle: Text(_formatDate(interaction.date)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () =>
                  _showEditInteractionDialog(context, interaction, index),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Supprimer l\'interaction'),
                    content: const Text(
                      'Êtes-vous sûr de vouloir supprimer cette interaction ?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Annuler'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text('Supprimer'),
                      ),
                    ],
                  ),
                );

                if (confirmed != true) return;

                if (widget.contactId != null && widget.contactId!.isNotEmpty) {
                  try {
                    final useCase = ref.read(deleteInteractionUseCaseProvider);
                    await useCase(widget.contactId!, index);

                    // Invalider le cache du contact pour forcer le rechargement
                    ref.invalidate(contactDetailProvider(widget.contactId!));
                    ref.invalidate(contactsProvider);

                    // Recharger le contact
                    final getContactUseCase = ref.read(
                      getContactByIdUseCaseProvider,
                    );
                    final updatedContact = await getContactUseCase(
                      widget.contactId!,
                    );
                    widget.onInteractionsChanged(updatedContact.interactions);

                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Interaction supprimée'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Erreur: ${e.toString()}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } else {
                  final updated = List<ContactInteraction>.from(
                    widget.interactions,
                  )..remove(interaction);
                  widget.onInteractionsChanged(updated);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _getInteractionIcon(String type) {
    switch (type.toLowerCase()) {
      case 'appel':
        return Icons.phone;
      case 'rdv':
      case 'rendez-vous':
        return Icons.event;
      case 'visite':
        return Icons.home;
      case 'email':
        return Icons.email;
      case 'offre':
        return Icons.description;
      default:
        return Icons.chat;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showAddInteractionDialog(BuildContext context) async {
    String type = 'Appel';
    DateTime date = DateTime.now();
    String? notes;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajouter une interaction'),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: type,
                items: ['Appel', 'RDV', 'Visite', 'Email', 'Offre', 'Autre']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => type = v!),
                decoration: const InputDecoration(labelText: 'Type'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 2,
                onChanged: (v) => notes = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      final newInteraction = ContactInteraction(
        type: type,
        date: date,
        notes: notes,
        createdBy: '',
      );

      // Si on est en mode édition (contactId existe), appeler l'API
      if (widget.contactId != null && widget.contactId!.isNotEmpty) {
        try {
          final useCase = ref.read(addInteractionUseCaseProvider);
          await useCase(widget.contactId!, newInteraction);

          // Recharger le contact pour avoir les interactions à jour
          final getContactUseCase = ref.read(getContactByIdUseCaseProvider);
          final updatedContact = await getContactUseCase(widget.contactId!);

          // Mettre à jour l'état local avec les interactions du serveur
          final updated = updatedContact.interactions;
          widget.onInteractionsChanged(updated);

          // Rafraîchir la liste
          ref.invalidate(contactsProvider);

          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Interaction ajoutée avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        } catch (e) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        // Mode création - juste mettre à jour l'état local
        final updated = List<ContactInteraction>.from(widget.interactions)
          ..add(newInteraction);
        widget.onInteractionsChanged(updated);
      }
    }
  }

  void _showEditInteractionDialog(
    BuildContext context,
    ContactInteraction interaction,
    int index,
  ) async {
    String type = interaction.type;
    String? notes = interaction.notes;

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier l\'interaction'),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: type,
                items: ['Appel', 'RDV', 'Visite', 'Email', 'Offre', 'Autre']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => type = v!),
                decoration: const InputDecoration(labelText: 'Type'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: notes,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 2,
                onChanged: (v) => notes = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Modifier'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      if (widget.contactId != null && widget.contactId!.isNotEmpty) {
        try {
          final deleteUseCase = ref.read(deleteInteractionUseCaseProvider);
          await deleteUseCase(widget.contactId!, index);

          final newInteraction = ContactInteraction(
            type: type,
            date: interaction.date,
            notes: notes,
            createdBy: interaction.createdBy,
            propertyId: interaction.propertyId,
            dealId: interaction.dealId,
          );

          final addUseCase = ref.read(addInteractionUseCaseProvider);
          await addUseCase(widget.contactId!, newInteraction);

          ref.invalidate(contactDetailProvider(widget.contactId!));
          ref.invalidate(contactsProvider);

          final getContactUseCase = ref.read(getContactByIdUseCaseProvider);
          final updatedContact = await getContactUseCase(widget.contactId!);
          widget.onInteractionsChanged(updatedContact.interactions);

          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Interaction modifiée'),
              backgroundColor: Colors.green,
            ),
          );
        } catch (e) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        final updated = List<ContactInteraction>.from(widget.interactions);
        updated[index] = ContactInteraction(
          type: type,
          date: interaction.date,
          notes: notes,
          createdBy: interaction.createdBy,
          propertyId: interaction.propertyId,
          dealId: interaction.dealId,
        );
        widget.onInteractionsChanged(updated);
      }
    }
  }
}
