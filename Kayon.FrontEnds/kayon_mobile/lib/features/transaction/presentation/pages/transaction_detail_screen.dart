import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:kayon_mobile/shared/widgets/logo_loader.dart';
import '../providers/transaction_providers.dart';
import '../widgets/transaction_edit_dialogs.dart';
import '../../domain/entities/transaction.dart';
import '../../../contact/presentation/providers/contact_providers.dart';
import '../../../contact/domain/entities/contact.dart';
import '../../../property/presentation/providers/property_providers.dart';
import '../../../property/domain/entities/property.dart';
import '../../../user/data/models/user_model.dart';
import '../../../user/presentation/providers/profile_providers.dart';

// ─────────────────────────────────────────────────────────────
// ENTRY POINT
// ─────────────────────────────────────────────────────────────
class TransactionDetailScreen extends ConsumerWidget {
  final String transactionId;

  const TransactionDetailScreen({super.key, required this.transactionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionAsync = ref.watch(
      transactionDetailProvider(transactionId),
    );

    return Scaffold(
      body: transactionAsync.when(
        data: (tx) => _TransactionDetailContent(tx: tx),
        loading: () => const Center(child: LogoLoader()),
        error: (_, _) => _ErrorBody(transactionId: transactionId),
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  final String transactionId;

  const _ErrorBody({required this.transactionId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              const Text(
                'Transaction introuvable',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Aucune transaction avec l\'ID $transactionId.',
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Retour'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// MAIN CONTENT
// ─────────────────────────────────────────────────────────────
class _TransactionDetailContent extends ConsumerWidget {
  final Transaction tx;

  const _TransactionDetailContent({required this.tx});

  static final _currency = NumberFormat.currency(
    locale: 'fr_FR',
    symbol: '€',
    decimalDigits: 0,
  );

  static String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _deleteTransaction(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la transaction ?'),
        content: Text(
          'Cette action est définitive.\n\nRéférence: ${tx.reference}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final deleteUseCase = ref.read(deleteTransactionUseCaseProvider);
      await deleteUseCase(tx.id);

      ref.invalidate(transactionsProvider);
      ref.invalidate(transactionDetailProvider(tx.id));

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaction supprimée'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur de suppression: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 1100;
    final isTablet = width >= 700;

    // ── Agent name resolution ──────────────────────────────────
    final currentUser = ref.watch(currentUserProvider);
    final agentUserAsync = tx.agentPrincipalId.isNotEmpty
        ? ref.watch(userByIdProvider(tx.agentPrincipalId))
        : const AsyncValue<User>.loading();

    var agentName = tx.agentPrincipalId;
    if (currentUser != null && currentUser.id == tx.agentPrincipalId) {
      agentName = currentUser.fullName;
    }
    if (agentName == tx.agentPrincipalId) {
      final fromUser = agentUserAsync.maybeWhen(
        data: (user) => user.fullName.trim(),
        orElse: () => null,
      );
      if (fromUser != null && fromUser.isNotEmpty) {
        agentName = fromUser;
      }
    }

    // ── Days to closing ────────────────────────────────────────
    final daysLeft = tx.dateCloturePrevue?.difference(DateTime.now()).inDays;
    final isUrgent = daysLeft != null && daysLeft < 14;
    final isLate = daysLeft != null && daysLeft < 0;

    return CustomScrollView(
      slivers: [
        // ── AppBar compacte (sans extension) ───────────────────
        SliverAppBar(
          toolbarHeight: 56,
          pinned: true,
          title: Text(
            tx.reference,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Modifier',
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (_) => TransactionQuickEditDialog(transaction: tx),
                );
              },
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'delete') {
                  _deleteTransaction(context, ref);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'archive',
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.archive),
                    title: Text('Archiver'),
                  ),
                ),
                const PopupMenuItem(
                  value: 'duplicate',
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.copy),
                    title: Text('Dupliquer'),
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    dense: true,
                    leading: Icon(Icons.delete_outline, color: Colors.red),
                    title: Text(
                      'Supprimer',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        SliverToBoxAdapter(
          child: _TransactionMetaHeader(
            reference: tx.reference,
            type: tx.type,
            sousType: tx.sousType,
            statutPipeline: tx.statutPipeline,
            santeDeal: tx.santeDeal,
          ),
        ),

        // ── KPI cards ──────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: _CompactSummaryStrip(
              isWide: isWide,
              isTablet: isTablet,
              priceTtc: _currency.format(tx.financieres.prixVenteTTC),
              commission: _currency.format(tx.financieres.commissionsAgence),
              probability: '${tx.probabiliteSucces} %',
              closing: daysLeft != null
                  ? (isLate
                        ? '${(-daysLeft)}j passés'
                        : (daysLeft == 0 ? "Aujourd'hui" : 'J−$daysLeft'))
                  : '—',
              closingColor: isLate
                  ? Colors.red
                  : (isUrgent ? Colors.orange : cs.outline),
            ),
          ),
        ),

        // ── Closing date details ───────────────────────────────
        if (tx.dateCloturePrevue != null || tx.dateCreation != DateTime(0))
          SliverToBoxAdapter(
            child: _Section(
              icon: Icons.info_outline,
              title: 'Informations générales',
              child: _InfoGrid(tx: tx, fmtDate: _fmtDate),
            ),
          ),

        // ── Agent principal ────────────────────────────────────
        SliverToBoxAdapter(
          child: _Section(
            icon: Icons.badge_outlined,
            title: 'Agent principal',
            child: _AgentTile(agentName: agentName),
          ),
        ),

        // ── Biens rattachés ────────────────────────────────────
        if (tx.biensPrincipaux.isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              icon: Icons.home_outlined,
              title: 'Bien(s) rattaché(s)',
              child: Column(
                children: tx.biensPrincipaux
                    .map((id) => _PropertyCard(propertyId: id))
                    .toList(),
              ),
            ),
          ),

        // ── Intervenants ───────────────────────────────────────
        if (tx.contacts.isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              icon: Icons.people_outline,
              title: 'Intervenants',
              child: Column(
                children: tx.contacts
                    .map((c) => _ContactCard(contact: c))
                    .toList(),
              ),
            ),
          ),

        // ── Notaire ────────────────────────────────────────────
        if (tx.notaire != null)
          SliverToBoxAdapter(
            child: _Section(
              icon: Icons.gavel_outlined,
              title: 'Notaire',
              child: _NotaireCard(notaire: tx.notaire!, tx: tx),
            ),
          ),

        // ── Détail financier ───────────────────────────────────
        SliverToBoxAdapter(
          child: _Section(
            icon: Icons.account_balance_outlined,
            title: 'Détail financier',
            child: _FinanceCard(
              financieres: tx.financieres,
              currency: _currency,
            ),
          ),
        ),

        // ── Timeline ───────────────────────────────────────────
        if (tx.timeline.isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              icon: Icons.timeline,
              title: 'Timeline',
              child: Column(
                children: tx.timeline
                    .map((e) => _TimelineEventTile(event: e, fmtDate: _fmtDate))
                    .toList(),
              ),
            ),
          ),

        // ── Notes ──────────────────────────────────────────────
        if (tx.notes != null && tx.notes!.trim().isNotEmpty)
          SliverToBoxAdapter(
            child: _Section(
              icon: Icons.notes,
              title: 'Notes',
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(tx.notes!, style: theme.textTheme.bodyMedium),
              ),
            ),
          ),

        // ── Actions ────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => NotaireRelanceDialog(transaction: tx),
                  ),
                  icon: const Icon(Icons.mail, size: 16),
                  label: const Text('Relancer Notaire'),
                ),
                OutlinedButton.icon(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => DocumentUploadDialog(transaction: tx),
                  ),
                  icon: const Icon(Icons.upload_file, size: 16),
                  label: const Text('Upload doc'),
                ),
              ],
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 48)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// META HEADER
// ─────────────────────────────────────────────────────────────
class _TransactionMetaHeader extends StatelessWidget {
  final String reference;
  final String type;
  final String? sousType;
  final String statutPipeline;
  final String santeDeal;

  const _TransactionMetaHeader({
    required this.reference,
    required this.type,
    required this.sousType,
    required this.statutPipeline,
    required this.santeDeal,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final displayType = (sousType != null && sousType!.isNotEmpty)
        ? '$type · $sousType'
        : type;

    return Container(
      color: cs.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _MiniPill(label: 'Réf', value: reference),
            const SizedBox(width: 8),
            _MiniPill(label: 'Type', value: displayType),
            const SizedBox(width: 8),
            _MiniPill(label: 'Statut', value: statutPipeline),
            const SizedBox(width: 8),
            _SanteBadge(santeDeal),
          ],
        ),
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  final String label;
  final String value;

  const _MiniPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: RichText(
        text: TextSpan(
          style: TextStyle(color: cs.onSurface, fontSize: 12),
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(color: cs.outline),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// COMPACT SUMMARY STRIP
// ─────────────────────────────────────────────────────────────
class _CompactSummaryStrip extends StatelessWidget {
  final bool isWide;
  final bool isTablet;
  final String priceTtc;
  final String commission;
  final String probability;
  final String closing;
  final Color closingColor;

  const _CompactSummaryStrip({
    required this.isWide,
    required this.isTablet,
    required this.priceTtc,
    required this.commission,
    required this.probability,
    required this.closing,
    required this.closingColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final baseFont = isWide ? 13.0 : 12.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Wrap(
        spacing: 18,
        runSpacing: 10,
        children: [
          _MiniStat(
            icon: Icons.euro_rounded,
            label: 'Prix TTC',
            value: priceTtc,
            valueColor: cs.primary,
            fontSize: baseFont,
          ),
          _MiniStat(
            icon: Icons.handshake_outlined,
            label: 'Commission',
            value: commission,
            valueColor: Colors.teal,
            fontSize: baseFont,
          ),
          _MiniStat(
            icon: Icons.trending_up,
            label: 'Probabilité',
            value: probability,
            valueColor: Colors.indigo,
            fontSize: baseFont,
          ),
          _MiniStat(
            icon: Icons.calendar_today_outlined,
            label: 'Closing',
            value: closing,
            valueColor: closingColor,
            fontSize: baseFont,
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;
  final double fontSize;

  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueColor,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: fontSize + 1, color: cs.outline),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: TextStyle(fontSize: fontSize, color: cs.outline),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// SECTION WRAPPER
// ─────────────────────────────────────────────────────────────
class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _Section({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// INFO GRID
// ─────────────────────────────────────────────────────────────
class _InfoGrid extends StatelessWidget {
  final Transaction tx;
  final String Function(DateTime) fmtDate;

  const _InfoGrid({required this.tx, required this.fmtDate});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final items = <_InfoItem>[
      _InfoItem(Icons.today_outlined, 'Créé le', fmtDate(tx.dateCreation)),
      if (tx.dateClotureReelle != null)
        _InfoItem(
          Icons.event_available,
          'Clôturé le',
          fmtDate(tx.dateClotureReelle!),
        ),
      _InfoItem(
        Icons.query_stats_outlined,
        'Valeur pipeline',
        NumberFormat.currency(
          locale: 'fr_FR',
          symbol: '€',
          decimalDigits: 0,
        ).format(tx.valeurPipeline),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Icon(item.icon, size: 15, color: cs.outline),
                    const SizedBox(width: 8),
                    Text(
                      '${item.label} :',
                      style: TextStyle(fontSize: 13, color: cs.outline),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.value,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String label;
  final String value;

  const _InfoItem(this.icon, this.label, this.value);
}

// ─────────────────────────────────────────────────────────────
// AGENT TILE
// ─────────────────────────────────────────────────────────────
class _AgentTile extends StatelessWidget {
  final String agentName;

  const _AgentTile({required this.agentName});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final initials = agentName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase())
        .take(2)
        .join();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: cs.primaryContainer,
        child: Text(
          initials,
          style: TextStyle(
            color: cs.onPrimaryContainer,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        agentName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: const Text('Agent responsable'),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// CONTACT CARD — résout le nom via contactDetailProvider
// ─────────────────────────────────────────────────────────────
class _ContactCard extends ConsumerWidget {
  final TransactionContact contact;

  const _ContactCard({required this.contact});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactAsync = ref.watch(contactDetailProvider(contact.contactId));
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final roleColor = _roleColor(contact.role, cs);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            CircleAvatar(
              backgroundColor: roleColor.withValues(alpha: 0.15),
              child: contactAsync.maybeWhen(
                data: (c) => Text(
                  _initials(c.firstName, c.lastName),
                  style: TextStyle(
                    color: roleColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                orElse: () => Icon(Icons.person, color: roleColor, size: 18),
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: contactAsync.when(
                data: (c) => _ContactInfo(
                  c: c,
                  contact: contact,
                  roleColor: roleColor,
                  cs: cs,
                ),
                loading: () => const Text(
                  'Chargement...',
                  style: TextStyle(color: Colors.grey),
                ),
                error: (_, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Contact inconnu',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (contact.principal) _RoleBadge('Principal', cs),
                      ],
                    ),
                    const SizedBox(height: 4),
                    _RoleBadge(contact.role, cs),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _initials(String first, String last) {
    final a = first.isNotEmpty ? first[0].toUpperCase() : '';
    final b = last.isNotEmpty ? last[0].toUpperCase() : '';
    return '$a$b';
  }

  Color _roleColor(String role, ColorScheme cs) {
    switch (role.toLowerCase()) {
      case 'vendeur':
        return Colors.blue;
      case 'acheteur':
        return Colors.green;
      case 'notaire':
        return Colors.purple;
      case 'locataire':
        return Colors.teal;
      case 'bailleur':
        return Colors.indigo;
      default:
        return cs.primary;
    }
  }
}

class _ContactInfo extends StatelessWidget {
  final Contact c;
  final TransactionContact contact;
  final Color roleColor;
  final ColorScheme cs;

  const _ContactInfo({
    required this.c,
    required this.contact,
    required this.roleColor,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${c.firstName} ${c.lastName}'.trim(),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (contact.principal)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Principal',
                  style: TextStyle(fontSize: 10, color: cs.onPrimaryContainer),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        _RoleBadge(contact.role, cs),
        if (c.email.isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.mail_outline, size: 12, color: cs.outline),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  c.email,
                  style: TextStyle(fontSize: 12, color: cs.outline),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
        if (c.phoneNumbers.isNotEmpty) ...[
          const SizedBox(height: 2),
          Row(
            children: [
              Icon(Icons.phone_outlined, size: 12, color: cs.outline),
              const SizedBox(width: 4),
              Text(
                c.phoneNumbers.first,
                style: TextStyle(fontSize: 12, color: cs.outline),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// ROLE BADGE
// ─────────────────────────────────────────────────────────────
class _RoleBadge extends StatelessWidget {
  final String role;
  final ColorScheme cs;

  const _RoleBadge(this.role, this.cs);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        role,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: cs.onSecondaryContainer,
        ),
      ),
    );
  }
}

class _SanteBadge extends StatelessWidget {
  final String sante;

  const _SanteBadge(this.sante);

  @override
  Widget build(BuildContext context) {
    final Color color;
    final IconData icon;
    switch (sante) {
      case 'Verte':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      case 'Orange':
        color = Colors.orange;
        icon = Icons.warning_amber_rounded;
        break;
      case 'Rouge':
        color = Colors.red;
        icon = Icons.cancel;
        break;
      default:
        color = Colors.grey;
        icon = Icons.circle_outlined;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            sante,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// NOTAIRE CARD
// ─────────────────────────────────────────────────────────────
class _NotaireCard extends StatelessWidget {
  final NotaireInfo notaire;
  final Transaction tx;

  const _NotaireCard({required this.notaire, required this.tx});

  static String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.purple.withValues(alpha: 0.12),
              child: const Icon(Icons.gavel, color: Colors.purple, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notaire.officeNotarial ?? 'Étude notariale',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (notaire.dateActePrevue != null)
                    Text(
                      'Acte prévu le ${_fmtDate(notaire.dateActePrevue!)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.outline,
                      ),
                    ),
                ],
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => NotaireRelanceDialog(transaction: tx),
              ),
              icon: const Icon(Icons.mail, size: 14),
              label: const Text('Relancer'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                textStyle: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// FINANCE CARD
// ─────────────────────────────────────────────────────────────
class _FinanceCard extends StatelessWidget {
  final Financieres financieres;
  final NumberFormat currency;

  const _FinanceCard({required this.financieres, required this.currency});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _FinRow(
            'Prix net vendeur HT',
            currency.format(financieres.prixVenteHT),
            false,
            cs,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1),
          ),
          _FinRow(
            'Prix TTC',
            currency.format(financieres.prixVenteTTC),
            true,
            cs,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.teal.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.teal.withValues(alpha: 0.25)),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.handshake_outlined,
                    size: 16,
                    color: Colors.teal,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Commission agence :',
                    style: TextStyle(color: Colors.teal.shade700, fontSize: 13),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    currency.format(financieres.commissionsAgence),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FinRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlighted;
  final ColorScheme cs;

  const _FinRow(this.label, this.value, this.highlighted, this.cs);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label :',
            style: TextStyle(
              fontSize: highlighted ? 14 : 13,
              color: highlighted ? cs.onSurface : cs.outline,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: highlighted ? 16 : 13,
              fontWeight: highlighted ? FontWeight.bold : FontWeight.w500,
              color: highlighted ? cs.primary : cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// TIMELINE EVENT
// ─────────────────────────────────────────────────────────────
class _TimelineEventTile extends StatelessWidget {
  final TimelineEvent event;
  final String Function(DateTime) fmtDate;

  const _TimelineEventTile({required this.event, required this.fmtDate});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check,
                  size: 16,
                  color: cs.onPrimaryContainer,
                ),
              ),
              Expanded(child: Container(width: 2, color: cs.outlineVariant)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.etape,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    fmtDate(event.date),
                    style: TextStyle(fontSize: 12, color: cs.outline),
                  ),
                  if (event.notes != null) ...[
                    const SizedBox(height: 4),
                    Text(event.notes!, style: const TextStyle(fontSize: 13)),
                  ],
                  if (event.documentsLies.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      children: event.documentsLies
                          .map(
                            (_) => const Chip(
                              label: Text(
                                'DOC',
                                style: TextStyle(fontSize: 10),
                              ),
                              avatar: Icon(Icons.picture_as_pdf, size: 14),
                              padding: EdgeInsets.zero,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// PROPERTY CARD — bien rattaché à la transaction
// ─────────────────────────────────────────────────────────────
class _PropertyCard extends ConsumerWidget {
  final String propertyId;

  const _PropertyCard({required this.propertyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final propertyAsync = ref.watch(propertyDetailProvider(propertyId));
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.home_outlined, color: cs.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: propertyAsync.when(
                data: (p) => _PropertyInfo(p: p, cs: cs),
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                error: (_, _) => Text(
                  propertyId,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PropertyInfo extends StatelessWidget {
  final Property p;
  final ColorScheme cs;

  const _PropertyInfo({required this.p, required this.cs});

  @override
  Widget build(BuildContext context) {
    final details = <String>[];
    if (p.livingArea != null) details.add('${p.livingArea!.toInt()} m²');
    if (p.roomsCount != null) {
      details.add('${p.roomsCount} pièce${p.roomsCount! > 1 ? 's' : ''}');
    }
    if (p.bedroomsCount != null) {
      details.add('${p.bedroomsCount} ch.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                p.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
            const SizedBox(width: 6),
            _PropertyTypeBadge(p.transactionType, cs),
          ],
        ),
        if (p.displayLocation.isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 12, color: cs.outline),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  p.displayLocation,
                  style: TextStyle(fontSize: 12, color: cs.outline),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              p.displayPrice,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: cs.primary,
              ),
            ),
            if (details.isNotEmpty) ...[
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  details.join(' · '),
                  style: TextStyle(fontSize: 11, color: cs.outline),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _PropertyTypeBadge extends StatelessWidget {
  final TransactionType type;
  final ColorScheme cs;

  const _PropertyTypeBadge(this.type, this.cs);

  String get _label {
    switch (type) {
      case TransactionType.sale:
        return 'Vente';
      case TransactionType.rental:
        return 'Location';
      case TransactionType.lifeAnnuity:
        return 'Viager';
      case TransactionType.bareOwnership:
        return 'Nue-prop.';
      case TransactionType.usufructSale:
        return 'Usufruit';
    }
  }

  Color get _color {
    switch (type) {
      case TransactionType.sale:
        return Colors.blue;
      case TransactionType.rental:
        return Colors.teal;
      case TransactionType.lifeAnnuity:
        return Colors.purple;
      case TransactionType.bareOwnership:
        return Colors.indigo;
      case TransactionType.usufructSale:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: _color.withValues(alpha: 0.3)),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}
