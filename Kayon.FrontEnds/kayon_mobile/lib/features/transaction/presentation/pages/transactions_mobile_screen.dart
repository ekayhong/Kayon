import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kayon_mobile/core/layout/screen_base.dart';
import 'package:kayon_mobile/shared/widgets/logo_loader.dart';
import '../providers/transaction_providers.dart';
import '../widgets/transaction_create_drawer.dart';
import '../widgets/transaction_edit_dialogs.dart';
import '../../domain/entities/transaction.dart';
import 'transaction_detail_screen.dart';

class TransactionsMobileScreen extends ConsumerStatefulWidget {
  const TransactionsMobileScreen({super.key});

  @override
  ConsumerState<TransactionsMobileScreen> createState() =>
      _TransactionsMobileScreenState();
}

class _TransactionsMobileScreenState
    extends ConsumerState<TransactionsMobileScreen> {
  String? selectedStatut;
  final ScrollController _kanbanHorizontalController = ScrollController();
  final List<String> statuts = [
    'Prospect',
    'Visite',
    'Offre',
    'Compromis',
    'Signature',
    'Archive',
  ];

  @override
  void initState() {
    super.initState();
    _kanbanHorizontalController.addListener(_onKanbanHorizontalScroll);
  }

  void _onKanbanHorizontalScroll() {
    if (mounted) {
      setState(() {});
    }
  }

  void _scrollKanbanForward() {
    if (!_kanbanHorizontalController.hasClients) {
      return;
    }

    final position = _kanbanHorizontalController.position;
    final step = (position.viewportDimension * 0.8).clamp(200.0, 360.0);
    final targetOffset = (position.pixels + step).clamp(
      0.0,
      position.maxScrollExtent,
    );

    _kanbanHorizontalController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _scrollKanbanBackward() {
    if (!_kanbanHorizontalController.hasClients) {
      return;
    }

    final position = _kanbanHorizontalController.position;
    final step = (position.viewportDimension * 0.8).clamp(200.0, 360.0);
    final targetOffset = (position.pixels - step).clamp(
      0.0,
      position.maxScrollExtent,
    );

    _kanbanHorizontalController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _kanbanHorizontalController.removeListener(_onKanbanHorizontalScroll);
    _kanbanHorizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsProvider(selectedStatut));
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return ScreenBase(
      title: 'Transactions',
      body: Column(
        children: [
          _buildStickyHeader(transactionsAsync),
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) => isLandscape
                  ? _buildKanbanMini(transactions)
                  : _buildCardsList(transactions),
              loading: () => const Center(child: LogoLoader()),
              error: (err, stack) => Center(child: Text('Erreur: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyHeader(AsyncValue<List<Transaction>> transactionsAsync) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 4,
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Bouton Nouvelle Transaction
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TransactionCreateDrawer(),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(
                    'Nouveau Deal',
                    style: TextStyle(fontSize: 13),
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 8), // Espace pour équilibre
              ],
            ),
            const SizedBox(height: 16),
            // Recherche et Filtre
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Rechercher...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: _showFilters,
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Chips de métriques
            transactionsAsync.when(
              data: (transactions) {
                final total = transactions.fold<double>(
                  0,
                  (sum, t) => sum + t.valeurPipeline,
                );
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMetricChip(
                      '${(total / 1000000).toStringAsFixed(1)}M€',
                      Colors.blue,
                    ),
                    _buildMetricChip(
                      '${transactions.length} deals',
                      Colors.green,
                    ),
                    _buildMetricChip(
                      '${_getUrgentCount(transactions)} urgents',
                      Colors.red,
                    ),
                  ],
                );
              },
              loading: () => const SizedBox(),
              error: (_, _) => const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricChip(String text, Color color) {
    return Chip(
      label: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: color.withValues(alpha: 0.1),
      padding: EdgeInsets.zero,
    );
  }

  Widget _buildCardsList(List<Transaction> transactions) {
    final sortedTransactions = _sortByUrgency(transactions);

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: sortedTransactions.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final transaction = sortedTransactions[index];
        return _buildSwipeableCard(transaction);
      },
    );
  }

  Widget _buildSwipeableCard(Transaction transaction) {
    return Dismissible(
      key: Key(transaction.id),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          return await _showAdvanceDialog(transaction);
        } else if (direction == DismissDirection.startToEnd) {
          return await _showRegressDialog(transaction);
        }
        return false;
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        decoration: BoxDecoration(
          color: Colors.orange,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.arrow_back, color: Colors.white),
            Text('Retour', style: TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.green,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.arrow_forward, color: Colors.white),
            Text(
              'Avancer',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
      child: _buildCompactCard(transaction),
    );
  }

  Widget _buildCompactCard(Transaction transaction) {
    final isUrgent = _isUrgent(transaction);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _openTransactionDetail(transaction.id),
        onLongPress: () => _showQuickEdit(transaction),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _getSanteColor(transaction.santeDeal),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${transaction.reference} ${transaction.type}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Text(
                    '${(transaction.financieres.prixVenteTTC / 1000).toStringAsFixed(0)}k€',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ...transaction.contacts
                      .take(2)
                      .map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: _getRoleColor(c.role),
                            child: Text(
                              c.role[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                  if (transaction.contacts.length > 2)
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      child: Text(
                        '+${transaction.contacts.length - 2}',
                        style: const TextStyle(
                          fontSize: 8,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  if (transaction.notaire != null)
                    const Icon(Icons.gavel, size: 16, color: Colors.purple),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Commission: ${(transaction.financieres.commissionsAgence / 1000).toStringAsFixed(1)}k€',
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (transaction.dateCloturePrevue != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isUrgent
                            ? Theme.of(context).colorScheme.errorContainer
                            : Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _getClosingText(transaction.dateCloturePrevue!),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isUrgent
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKanbanMini(List<Transaction> transactions) {
    const laneWidth = 200.0;
    const laneHorizontalMargin = 4.0;
    final estimatedContentWidth =
        statuts.length * (laneWidth + (laneHorizontalMargin * 2));
    final viewportWidth = MediaQuery.of(context).size.width;
    final hasHorizontalOverflow = estimatedContentWidth > viewportWidth;

    final horizontalOffset = _kanbanHorizontalController.hasClients
        ? _kanbanHorizontalController.offset
        : 0.0;
    final maxHorizontalOffset = _kanbanHorizontalController.hasClients
        ? _kanbanHorizontalController.position.maxScrollExtent
        : 0.0;
    final showLeftScrollHint = hasHorizontalOverflow && horizontalOffset > 8;
    final showRightScrollHint =
        hasHorizontalOverflow &&
        (!_kanbanHorizontalController.hasClients ||
            horizontalOffset < maxHorizontalOffset - 8);

    return Stack(
      children: [
        Listener(
          onPointerSignal: (pointerSignal) {
            if (pointerSignal is PointerScrollEvent) {
              final dx = pointerSignal.scrollDelta.dx;
              final dy = pointerSignal.scrollDelta.dy;
              final isShiftPressed =
                  HardwareKeyboard.instance.logicalKeysPressed.contains(
                    LogicalKeyboardKey.shiftLeft,
                  ) ||
                  HardwareKeyboard.instance.logicalKeysPressed.contains(
                    LogicalKeyboardKey.shiftRight,
                  );

              final shouldUseHorizontal =
                  _kanbanHorizontalController.hasClients &&
                  (dx.abs() > 0.1 || isShiftPressed);
              if (!shouldUseHorizontal) {
                return;
              }

              final horizontalDelta = dx.abs() > 0.1 ? dx : dy;
              final adjustedHorizontalDelta = horizontalDelta * 0.5;
              final targetOffset =
                  (_kanbanHorizontalController.offset + adjustedHorizontalDelta)
                      .clamp(
                        0.0,
                        _kanbanHorizontalController.position.maxScrollExtent,
                      );

              _kanbanHorizontalController.animateTo(
                targetOffset,
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeOutCubic,
              );
            }
          },
          child: Scrollbar(
            controller: _kanbanHorizontalController,
            thumbVisibility: true,
            interactive: true,
            notificationPredicate: (notification) =>
                notification.metrics.axis == Axis.horizontal,
            child: ListView.builder(
              controller: _kanbanHorizontalController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(8),
              itemCount: statuts.length,
              itemBuilder: (context, index) {
                final statut = statuts[index];
                final statutTransactions = transactions
                    .where((t) => t.statutPipeline == statut)
                    .toList();

                return Container(
                  width: laneWidth,
                  margin: const EdgeInsets.symmetric(
                    horizontal: laneHorizontalMargin,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          children: [
                            Text(
                              statut,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${statutTransactions.length}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListView.builder(
                            padding: const EdgeInsets.all(4),
                            itemCount: statutTransactions.length,
                            itemBuilder: (context, idx) {
                              final transaction = statutTransactions[idx];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 4),
                                child: InkWell(
                                  onTap: () =>
                                      _openTransactionDetail(transaction.id),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          transaction.reference,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          '${(transaction.financieres.prixVenteTTC / 1000).toStringAsFixed(0)}k€',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        if (showLeftScrollHint)
          Align(
            alignment: Alignment.centerLeft,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _scrollKanbanBackward,
                child: Container(
                  width: 30,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Theme.of(
                          context,
                        ).colorScheme.surface.withValues(alpha: 0.92),
                        Theme.of(
                          context,
                        ).colorScheme.surface.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.chevron_left_rounded,
                      size: 16,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurfaceVariant.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (showRightScrollHint)
          Align(
            alignment: Alignment.centerRight,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _scrollKanbanForward,
                child: Container(
                  width: 30,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Theme.of(
                          context,
                        ).colorScheme.surface.withValues(alpha: 0.0),
                        Theme.of(
                          context,
                        ).colorScheme.surface.withValues(alpha: 0.92),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurfaceVariant.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<bool?> _showAdvanceDialog(Transaction transaction) async {
    final currentIndex = statuts.indexOf(transaction.statutPipeline);
    if (currentIndex >= statuts.length - 1) return false;

    final nextStatut = statuts[currentIndex + 1];
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Avancer le deal'),
        content: Text('Passer à "$nextStatut" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              _updateStatut(transaction, nextStatut);
              Navigator.pop(context, true);
            },
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showRegressDialog(Transaction transaction) async {
    final currentIndex = statuts.indexOf(transaction.statutPipeline);
    if (currentIndex <= 0) return false;

    final prevStatut = statuts[currentIndex - 1];
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reculer le deal'),
        content: Text('Revenir à "$prevStatut" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              _updateStatut(transaction, prevStatut);
              Navigator.pop(context, true);
            },
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
  }

  void _updateStatut(Transaction transaction, String newStatut) async {
    final updatedTransaction = Transaction(
      id: transaction.id,
      reference: transaction.reference,
      type: transaction.type,
      sousType: transaction.sousType,
      statutPipeline: newStatut,
      agenceId: transaction.agenceId,
      agentPrincipalId: transaction.agentPrincipalId,
      probabiliteSucces: transaction.probabiliteSucces,
      dateCreation: transaction.dateCreation,
      dateCloturePrevue: transaction.dateCloturePrevue,
      dateClotureReelle: transaction.dateClotureReelle,
      biensPrincipaux: transaction.biensPrincipaux,
      contacts: transaction.contacts,
      financieres: transaction.financieres,
      notaire: transaction.notaire,
      timeline: transaction.timeline,
      taches: transaction.taches,
      valeurPipeline: transaction.valeurPipeline,
      santeDeal: transaction.santeDeal,
      notes: transaction.notes,
      createdAt: transaction.createdAt,
      updatedAt: DateTime.now(),
    );

    try {
      final updateUseCase = ref.read(updateTransactionUseCaseProvider);
      await updateUseCase(transaction.id, updatedTransaction);
      ref.invalidate(transactionsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Statut mis à jour: $newStatut'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showQuickEdit(Transaction transaction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => TransactionQuickEditDialog(transaction: transaction),
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Filtrer par statut',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: statuts.map((statut) {
                final isSelected = selectedStatut == statut;
                return FilterChip(
                  label: Text(statut),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() => selectedStatut = selected ? statut : null);
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _openTransactionDetail(String id) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TransactionDetailScreen(transactionId: id),
      ),
    );
  }

  List<Transaction> _sortByUrgency(List<Transaction> transactions) {
    return transactions..sort((a, b) {
      final aUrgent = _isUrgent(a);
      final bUrgent = _isUrgent(b);
      if (aUrgent && !bUrgent) return -1;
      if (!aUrgent && bUrgent) return 1;
      return 0;
    });
  }

  bool _isUrgent(Transaction transaction) {
    if (transaction.dateCloturePrevue == null) return false;
    return transaction.dateCloturePrevue!.difference(DateTime.now()).inDays <=
        14;
  }

  int _getUrgentCount(List<Transaction> transactions) {
    return transactions.where(_isUrgent).length;
  }

  Color _getSanteColor(String sante) {
    switch (sante) {
      case 'Verte':
        return Colors.green;
      case 'Orange':
        return Colors.orange;
      case 'Rouge':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'vendeur':
        return Colors.blue;
      case 'acheteur':
        return Colors.green;
      case 'notaire':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _getClosingText(DateTime date) {
    final diff = date.difference(DateTime.now()).inDays;
    if (diff < 0) return 'Retard ${-diff}j';
    if (diff == 0) return 'Aujourd\'hui';
    return 'J-$diff';
  }
}
