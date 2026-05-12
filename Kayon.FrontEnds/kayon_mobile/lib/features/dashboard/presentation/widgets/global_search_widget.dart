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

class GlobalSearchWidget extends ConsumerStatefulWidget {
  const GlobalSearchWidget({super.key});

  @override
  ConsumerState<GlobalSearchWidget> createState() => _GlobalSearchWidgetState();
}

class _GlobalSearchWidgetState extends ConsumerState<GlobalSearchWidget> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _controller,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Rechercher biens, contacts, transactions...',
              hintStyle: TextStyle(
                color: AppColors.slate.withValues(alpha: 0.5),
                fontSize: 14,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: AppColors.slate.withValues(alpha: 0.5),
                size: 20,
              ),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),
        if (_query.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildSearchResults(),
        ],
      ],
    );
  }

  Widget _buildSearchResults() {
    final propertiesAsync = ref.watch(allPropertiesProvider);
    final contactsAsync = ref.watch(contactsProvider);
    final transactionsAsync = ref.watch(transactionsProvider(null));

    return Column(
      children: [
        propertiesAsync.when(
          data: (result) {
            final properties = result['properties'] as List<PropertyListItem>;
            final filtered = _filterProperties(properties, _query);
            if (filtered.isEmpty) return const SizedBox.shrink();
            return _buildSection(
              'Biens',
              filtered.length,
              Icons.apartment,
              filtered.map((p) => _buildPropertyTile(p)).toList(),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),
        contactsAsync.when(
          data: (result) {
            final contactsData = result['contacts'] as List? ?? [];
            final contacts = contactsData.cast<Contact>();
            final filtered = _filterContacts(contacts, _query);
            if (filtered.isEmpty) return const SizedBox.shrink();
            return _buildSection(
              'Contacts',
              filtered.length,
              Icons.people,
              filtered.map((c) => _buildContactTile(c)).toList(),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),
        transactionsAsync.when(
          data: (transactions) {
            final filtered = _filterTransactions(transactions, _query);
            if (filtered.isEmpty) return const SizedBox.shrink();
            return _buildSection(
              'Transactions',
              filtered.length,
              Icons.receipt_long,
              filtered.map((t) => _buildTransactionTile(t)).toList(),
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildSection(
    String title,
    int count,
    IconData icon,
    List<Widget> children,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, size: 20, color: AppColors.deepBlue),
                const SizedBox(width: 8),
                Text(
                  '$title ($count)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate,
                  ),
                ),
              ],
            ),
          ),
          ...children,
        ],
      ),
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

  void _openProperty(PropertyListItem property) {
    ref.read(selectedPropertyIdProvider.notifier).setPropertyId(property.id);
    AppShellScope.of(context)?.navigateToIndex(1);
  }

  void _openContact(Contact contact) {
    ref.read(selectedContactIdProvider.notifier).setContactId(contact.id);
    AppShellScope.of(context)?.navigateToIndex(2);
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
      onTap: () => AppShellScope.of(context)?.navigateToIndex(3),
    );
  }

  List<PropertyListItem> _filterProperties(
    List<PropertyListItem> properties,
    String query,
  ) {
    final q = query.toLowerCase();
    return properties
        .where((p) {
          final titleMatch = p.title.toLowerCase().contains(q);
          final cityMatch = p.city?.toLowerCase().contains(q) ?? false;
          final priceMatch = p.price?.toString().contains(q) ?? false;
          final score = _fuzzyScore(q, p.title.toLowerCase());
          return titleMatch || cityMatch || priceMatch || score > 0.5;
        })
        .take(5)
        .toList();
  }

  List<Contact> _filterContacts(List<Contact> contacts, String query) {
    final q = query.toLowerCase();
    return contacts
        .where((c) {
          final nameMatch = c.fullName.toLowerCase().contains(q);
          final emailMatch = c.email.toLowerCase().contains(q);
          final score = _fuzzyScore(q, c.fullName.toLowerCase());
          return nameMatch || emailMatch || score > 0.5;
        })
        .take(5)
        .toList();
  }

  List<Transaction> _filterTransactions(
    List<Transaction> transactions,
    String query,
  ) {
    final q = query.toLowerCase();
    return transactions
        .where((t) {
          final refMatch = t.reference.toLowerCase().contains(q);
          final typeMatch = t.type.toLowerCase().contains(q);
          final priceMatch = t.financieres.prixVenteTTC.toString().contains(q);
          return refMatch || typeMatch || priceMatch;
        })
        .take(5)
        .toList();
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
