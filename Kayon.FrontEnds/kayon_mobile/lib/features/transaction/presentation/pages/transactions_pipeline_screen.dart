import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kayon_mobile/core/layout/screen_base.dart';
import 'package:kayon_mobile/shared/widgets/logo_loader.dart';
import '../providers/transaction_providers.dart';
import '../widgets/transaction_card.dart';
import '../widgets/transaction_create_drawer.dart';
import '../../domain/entities/transaction.dart';
import 'transaction_detail_screen.dart';

class TransactionsPipelineScreen extends ConsumerStatefulWidget {
  const TransactionsPipelineScreen({super.key});

  @override
  ConsumerState<TransactionsPipelineScreen> createState() =>
      _TransactionsPipelineScreenState();
}

class _TransactionsPipelineScreenState
    extends ConsumerState<TransactionsPipelineScreen> {
  String? selectedStatut;
  final List<String> statuts = [
    'Prospect',
    'Visite',
    'Offre',
    'Compromis',
    'Signature',
    'Archive',
  ];
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsProvider(selectedStatut));

    return ScreenBase(
      title: '',
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list),
          onPressed: _showFilters,
        ),
        IconButton(
          icon: const Icon(Icons.file_download),
          onPressed: () {
            // Export Excel
          },
        ),
      ],
      body: Column(
        children: [
          _buildHeader(context),
          _buildMetrics(transactionsAsync),
          Expanded(
            child: transactionsAsync.when(
              data: (transactions) => _buildKanbanView(transactions),
              loading: () => const Center(child: LogoLoader()),
              error: (err, stack) => Center(child: Text('Erreur: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          FilledButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TransactionCreateDrawer(),
                ),
              );
            },
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Nouveau Deal', style: TextStyle(fontSize: 13)),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetrics(AsyncValue<List<Transaction>> transactionsAsync) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      color: scheme.surfaceContainerHighest,
      child: transactionsAsync.when(
        data: (transactions) {
          final total = transactions.fold<double>(
            0,
            (sum, t) => sum + t.valeurPipeline,
          );
          final urgents = transactions
              .where(
                (t) =>
                    t.dateCloturePrevue != null &&
                    t.dateCloturePrevue!.difference(DateTime.now()).inDays <=
                        14,
              )
              .length;

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetricItem(
                'Pipeline Total',
                '${(total / 1000000).toStringAsFixed(1)}M€',
                Colors.blue,
              ),
              _buildMetricItem('Deals', '${transactions.length}', Colors.green),
              _buildMetricItem('Urgents', '$urgents', Colors.red),
            ],
          );
        },
        loading: () => const SizedBox(height: 60),
        error: (_, _) => const SizedBox(height: 60),
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildKanbanView(List<Transaction> transactions) {
    return ListView.builder(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      itemCount: statuts.length,
      itemBuilder: (context, index) {
        final statut = statuts[index];
        final statutTransactions = transactions
            .where((t) => t.statutPipeline == statut)
            .toList();

        return Container(
          width: 300,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Text(
                      statut,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${statutTransactions.length}',
                        style: const TextStyle(
                          fontSize: 12,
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
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: statutTransactions.length,
                    itemBuilder: (context, idx) {
                      final transaction = statutTransactions[idx];
                      return Draggable<Transaction>(
                        data: transaction,
                        feedback: Material(
                          elevation: 4,
                          child: SizedBox(
                            width: 280,
                            child: TransactionCard(
                              transaction: transaction,
                              onTap: () {},
                            ),
                          ),
                        ),
                        childWhenDragging: Opacity(
                          opacity: 0.3,
                          child: TransactionCard(
                            transaction: transaction,
                            onTap: () {},
                          ),
                        ),
                        child: TransactionCard(
                          transaction: transaction,
                          onTap: () => _openTransactionDetail(transaction.id),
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
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filtres',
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
                    setState(() {
                      selectedStatut = selected ? statut : null;
                    });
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
}
