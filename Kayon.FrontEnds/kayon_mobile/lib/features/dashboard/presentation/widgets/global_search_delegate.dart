import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/layout/app_shell_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../property/domain/entities/property_list_item.dart';
import '../../../contact/domain/entities/contact.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../property/presentation/all_properties_screen.dart';
import '../../../contact/presentation/pages/contact_list_page.dart';
import '../../../property/presentation/providers/property_providers.dart';
import '../../../contact/presentation/providers/contact_providers.dart';
import '../../../transaction/presentation/providers/transaction_providers.dart';

class GlobalSearchDelegate extends SearchDelegate<void> {
  final WidgetRef ref;

  GlobalSearchDelegate(this.ref);

  @override
  String get searchFieldLabel => 'Rechercher biens, contacts, transactions...';

  @override
  ThemeData appBarTheme(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return theme.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        iconTheme: IconThemeData(color: colorScheme.onSurface),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(
          color: colorScheme.onSurface.withValues(alpha: 0.65),
        ),
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _SearchResultsWidget(
    ref: ref,
    query: query,
    onCloseSearch: () => close(context, null),
  );

  @override
  Widget buildSuggestions(BuildContext context) => _SearchResultsWidget(
    ref: ref,
    query: query,
    onCloseSearch: () => close(context, null),
  );
}

class _SearchResultsWidget extends ConsumerStatefulWidget {
  final WidgetRef ref;
  final String query;
  final VoidCallback? onCloseSearch;

  const _SearchResultsWidget({
    required this.ref,
    required this.query,
    this.onCloseSearch,
  });

  @override
  ConsumerState<_SearchResultsWidget> createState() =>
      _SearchResultsWidgetState();
}

class _SearchResultsWidgetState extends ConsumerState<_SearchResultsWidget>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<PropertyListItem> _properties = [];
  List<Contact> _contacts = [];
  List<Transaction> _transactions = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (widget.query.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: colorScheme.onSurface.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 16),
            Text(
              'Recherchez des biens, contacts ou transactions',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      );
    }

    // Chargement lazy : providers watchés uniquement si query non vide
    final propertiesAsync = ref.watch(allPropertiesProvider);
    final contactsAsync = ref.watch(contactsProvider);
    final transactionsAsync = ref.watch(transactionsProvider(null));

    return propertiesAsync.when(
      data: (propResult) {
        _properties = _filterProperties(
          propResult['properties'] as List<PropertyListItem>,
          widget.query,
        );
        return contactsAsync.when(
          data: (contactResult) {
            final contactsData = contactResult['contacts'] as List? ?? [];
            final contactsList = contactsData.cast<Contact>();
            _contacts = _filterContacts(contactsList, widget.query);
            return transactionsAsync.when(
              data: (transactions) {
                _transactions = _filterTransactions(transactions, widget.query);
                return _buildTabView();
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => _buildTabView(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _buildTabView(),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const Center(child: Text('Erreur de chargement')),
    );
  }

  void _openSection(int tabIndex) {
    widget.onCloseSearch?.call();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppShellScope.of(context)?.navigateToIndex(tabIndex);
    });
  }

  void _openProperty(PropertyListItem property) {
    widget.ref
        .read(selectedPropertyIdProvider.notifier)
        .setPropertyId(property.id);
    _openSection(1);
  }

  void _openContact(Contact contact) {
    widget.ref
        .read(selectedContactIdProvider.notifier)
        .setContactId(contact.id);
    _openSection(2);
  }

  void _openTransaction() {
    _openSection(3);
  }

  Widget _buildTabView() {
    final colorScheme = Theme.of(context).colorScheme;
    final total = _properties.length + _contacts.length + _transactions.length;

    if (total == 0) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: colorScheme.onSurface.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun résultat pour "${widget.query}"',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: colorScheme.surface,
          child: Row(
            children: [
              const Icon(
                Icons.analytics_outlined,
                size: 20,
                color: AppColors.deepBlue,
              ),
              const SizedBox(width: 8),
              Text(
                'Résumé : ${_properties.length} biens, ${_contacts.length} contacts, ${_transactions.length} transactions',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        TabBar(
          controller: _tabController,
          labelColor: AppColors.deepBlue,
          unselectedLabelColor: colorScheme.onSurface.withValues(alpha: 0.75),
          indicatorColor: AppColors.deepBlue,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(text: 'Biens (${_properties.length})'),
            Tab(text: 'Contacts (${_contacts.length})'),
            Tab(text: 'Transactions (${_transactions.length})'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildPropertiesTab(),
              _buildContactsTab(),
              _buildTransactionsTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPropertiesTab() {
    if (_properties.isEmpty) {
      return const Center(child: Text('Aucun bien trouvé'));
    }
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: _properties.length,
            itemBuilder: (context, index) =>
                _buildPropertyTile(_properties[index]),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          child: TextButton.icon(
            onPressed: () => _openSection(1),
            icon: const Icon(Icons.arrow_forward),
            label: Text('Voir tous les biens (${_properties.length})'),
          ),
        ),
      ],
    );
  }

  Widget _buildContactsTab() {
    if (_contacts.isEmpty) {
      return const Center(child: Text('Aucun contact trouvé'));
    }
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: _contacts.length,
            itemBuilder: (context, index) =>
                _buildContactTile(_contacts[index]),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          child: TextButton.icon(
            onPressed: () => _openSection(2),
            icon: const Icon(Icons.arrow_forward),
            label: Text('Voir tous les contacts (${_contacts.length})'),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionsTab() {
    if (_transactions.isEmpty) {
      return const Center(child: Text('Aucune transaction trouvée'));
    }
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: _transactions.length,
            itemBuilder: (context, index) =>
                _buildTransactionTile(_transactions[index]),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          child: TextButton.icon(
            onPressed: _openTransaction,
            icon: const Icon(Icons.arrow_forward),
            label: Text(
              'Voir toutes les transactions (${_transactions.length})',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPropertyTile(PropertyListItem property) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.deepBlue.withValues(alpha: 0.1),
        child: const Icon(Icons.home, color: AppColors.deepBlue, size: 20),
      ),
      title: Text(property.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${property.displayLocation} • ${property.displayPrice}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _openProperty(property),
    );
  }

  Widget _buildContactTile(Contact contact) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppColors.gold.withValues(alpha: 0.1),
        child: Text(
          contact.firstName[0] + contact.lastName[0],
          style: const TextStyle(
            color: AppColors.gold,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      title: Text(
        contact.fullName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        contact.email,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (contact.phoneNumbers.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.phone, size: 20),
              onPressed: () {},
            ),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: () => _openContact(contact),
    );
  }

  Widget _buildTransactionTile(Transaction transaction) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.green.withValues(alpha: 0.1),
        child: const Icon(Icons.receipt_long, color: Colors.green, size: 20),
      ),
      title: Text(
        transaction.reference,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${transaction.type} • ${transaction.financieres.prixVenteTTC.toStringAsFixed(0)}€',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: _openTransaction,
    );
  }

  List<PropertyListItem> _filterProperties(
    List<PropertyListItem> properties,
    String query,
  ) {
    final q = query.toLowerCase();
    return properties.where((p) {
      final titleMatch = p.title.toLowerCase().contains(q);
      final cityMatch = p.city?.toLowerCase().contains(q) ?? false;
      final priceMatch = p.price?.toString().contains(q) ?? false;
      final score = _fuzzyScore(q, p.title.toLowerCase());
      return titleMatch || cityMatch || priceMatch || score > 0.5;
    }).toList();
  }

  List<Contact> _filterContacts(List<Contact> contacts, String query) {
    final q = query.toLowerCase();
    return contacts.where((c) {
      final nameMatch = c.fullName.toLowerCase().contains(q);
      final emailMatch = c.email.toLowerCase().contains(q);
      final score = _fuzzyScore(q, c.fullName.toLowerCase());
      return nameMatch || emailMatch || score > 0.5;
    }).toList();
  }

  List<Transaction> _filterTransactions(
    List<Transaction> transactions,
    String query,
  ) {
    final q = query.toLowerCase();
    return transactions.where((t) {
      final refMatch = t.reference.toLowerCase().contains(q);
      final typeMatch = t.type.toLowerCase().contains(q);
      final priceMatch = t.financieres.prixVenteTTC.toString().contains(q);
      return refMatch || typeMatch || priceMatch;
    }).toList();
  }

  double _fuzzyScore(String query, String target) {
    if (query.isEmpty || target.isEmpty) return 0;
    int matches = 0;
    int queryIndex = 0;
    for (int i = 0; i < target.length && queryIndex < query.length; i++) {
      if (target[i] == query[queryIndex]) {
        matches++;
        queryIndex++;
      }
    }
    return matches / query.length;
  }
}
