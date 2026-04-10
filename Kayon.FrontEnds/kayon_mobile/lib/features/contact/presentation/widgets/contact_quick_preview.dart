import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/contact_reference_badge.dart';
import '../../domain/entities/contact.dart';
import '../pages/contact_edit_page.dart';
import '../providers/contact_providers.dart';

class ContactQuickPreview extends ConsumerWidget {
  final String contactId;
  final VoidCallback onClose;

  const ContactQuickPreview({
    super.key,
    required this.contactId,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactAsync = ref.watch(contactDetailProvider(contactId));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 400,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          left: BorderSide(
            color: isDark ? scheme.outlineVariant : Colors.grey[300]!,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(-2, 0),
          ),
        ],
      ),
      child: contactAsync.when(
        data: (contact) => _buildContent(context, ref, contact),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Erreur: $err')),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, Contact contact) {
    return Column(
      children: [
        _buildHeader(context, contact),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildInfoSection(context, contact),
              const SizedBox(height: 24),
              _buildScoresSection(context, contact),
              const SizedBox(height: 24),
              _buildTimelineSection(context, contact),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, Contact contact) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainer : Colors.grey[50],
        border: Border(
          bottom: BorderSide(
            color: isDark ? scheme.outlineVariant : Colors.grey[300]!,
          ),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Theme.of(context).colorScheme.primary,
            child: Text(
              contact.fullName.isNotEmpty
                  ? contact.fullName[0].toUpperCase()
                  : '?',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.fullName,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                if (contact.contactCode != null &&
                    contact.contactCode!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ContactReferenceBadge(
                    reference: contact.contactCode!,
                    compact: true,
                  ),
                ],
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  children: contact.roles
                      .map(
                        (role) => Chip(
                          label: Text(
                            _getRoleLabel(role),
                            style: const TextStyle(fontSize: 10),
                          ),
                          padding: EdgeInsets.zero,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ContactEditPage(contact: contact),
                ),
              );
            },
          ),
          IconButton(icon: const Icon(Icons.close), onPressed: onClose),
        ],
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, Contact contact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informazioni',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        _buildInfoRow(context, Icons.badge_outlined, contact.displayReference),
        _buildInfoRow(context, Icons.email, contact.email),
        if (contact.phoneNumbers.isNotEmpty)
          _buildInfoRow(context, Icons.phone, contact.phoneNumbers.first),
        _buildInfoRow(
          context,
          Icons.business,
          '${contact.linkedPropertyIds.length} biens liés',
        ),
        _buildInfoRow(
          context,
          Icons.handshake,
          '${contact.linkedDealIds.length} deals',
        ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isDark ? scheme.onSurfaceVariant : Colors.grey,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: TextStyle(color: scheme.onSurface)),
          ),
        ],
      ),
    );
  }

  Widget _buildScoresSection(BuildContext context, Contact contact) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Indicatori',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        if (contact.heatScore != null)
          _buildScoreBar(
            'Chaleur',
            contact.heatScore!,
            isDark ? const Color(0xFFF87171) : Colors.red,
            context,
          ),
        const SizedBox(height: 8),
        if (contact.matchScore != null)
          _buildScoreBar(
            'Match',
            contact.matchScore!,
            isDark ? const Color(0xFF34D399) : Colors.green,
            context,
          ),
        const SizedBox(height: 8),
        if (contact.trustScore != null)
          _buildScoreBar(
            'Confiance',
            contact.trustScore! * 20.0,
            Theme.of(context).colorScheme.primary,
            context,
          ),
      ],
    );
  }

  Widget _buildScoreBar(
    String label,
    double value,
    Color color,
    BuildContext context,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 14, color: scheme.onSurface),
            ),
            Text(
              '${value.toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: value / 100,
          backgroundColor: isDark ? scheme.surfaceContainer : Colors.grey[200],
          color: color,
          minHeight: 8,
        ),
      ],
    );
  }

  Widget _buildTimelineSection(BuildContext context, Contact contact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Timeline récente',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        if (contact.interactions.isEmpty)
          Text(
            'Aucune interaction',
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Theme.of(context).colorScheme.onSurfaceVariant
                  : Colors.grey,
            ),
          )
        else
          ...contact.interactions
              .take(5)
              .map((interaction) => _buildTimelineItem(interaction, context)),
      ],
    );
  }

  Widget _buildTimelineItem(
    ContactInteraction interaction,
    BuildContext context,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  interaction.type,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurface,
                  ),
                ),
                Text(
                  _formatDate(interaction.date),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? scheme.onSurfaceVariant : Colors.grey,
                  ),
                ),
                if (interaction.notes != null)
                  Text(
                    interaction.notes!,
                    style: TextStyle(fontSize: 12, color: scheme.onSurface),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getRoleLabel(ContactRole role) {
    switch (role) {
      case ContactRole.tenant:
        return 'Locataire';
      case ContactRole.owner:
        return 'Propriétaire';
      case ContactRole.buyer:
        return 'Acheteur';
      case ContactRole.seller:
        return 'Vendeur';
      case ContactRole.investor:
        return 'Investisseur';
      case ContactRole.notary:
        return 'Notaire';
      case ContactRole.propertyManager:
        return 'Syndic';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) return 'Aujourd\'hui';
    if (diff.inDays == 1) return 'Hier';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} jours';
    if (diff.inDays < 30) return 'Il y a ${(diff.inDays / 7).floor()} semaines';
    return 'Il y a ${(diff.inDays / 30).floor()} mois';
  }
}
