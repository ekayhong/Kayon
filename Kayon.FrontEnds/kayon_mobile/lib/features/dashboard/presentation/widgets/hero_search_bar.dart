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

class HeroSearchBar extends ConsumerStatefulWidget {
  const HeroSearchBar({super.key});

  @override
  ConsumerState<HeroSearchBar> createState() => _HeroSearchBarState();
}

class _HeroSearchBarState extends ConsumerState<HeroSearchBar>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  AnimationController? _animationController;
  Animation<double>? _fadeAnimation;
  String _query = '';
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeInOut,
    );
    _focusNode.addListener(() {
      setState(
        () => _showSuggestions = _focusNode.hasFocus && _query.isNotEmpty,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _animationController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Focus(
      onKeyEvent: (node, event) {
        if (event.logicalKey.keyLabel == 'Escape') {
          _controller.clear();
          setState(() {
            _query = '';
            _showSuggestions = false;
          });
          _animationController?.reverse();
          _focusNode.unfocus();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Column(
        children: [
          Container(
            height: 64,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _focusNode.hasFocus
                    ? AppColors.deepBlue
                    : colorScheme.outlineVariant,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color:
                      (_focusNode.hasFocus ? AppColors.deepBlue : Colors.black)
                          .withValues(alpha: 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              onChanged: (value) {
                setState(() => _query = value);
                if (value.isNotEmpty) {
                  _animationController?.forward();
                  setState(() => _showSuggestions = true);
                } else {
                  _animationController?.reverse();
                  setState(() => _showSuggestions = false);
                }
              },
              onTap: () {
                if (_query.isNotEmpty) {
                  setState(() => _showSuggestions = true);
                }
              },
              decoration: InputDecoration(
                hintText: 'Rechercher biens, contacts, transactions...',
                hintStyle: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                  fontSize: 16,
                ),
                prefixIcon: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Icon(
                    Icons.search_rounded,
                    color: AppColors.deepBlue,
                    size: 28,
                  ),
                ),
                suffixIcon: _query.isNotEmpty
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'ESC',
                              style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.7,
                                ),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.clear, size: 24),
                            onPressed: () {
                              _controller.clear();
                              setState(() {
                                _query = '';
                                _showSuggestions = false;
                              });
                              _animationController?.reverse();
                            },
                          ),
                        ],
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
              ),
              style: const TextStyle(fontSize: 16),
            ),
          ),
          if (_showSuggestions && _query.isNotEmpty && _fadeAnimation != null)
            FadeTransition(
              opacity: _fadeAnimation!,
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colorScheme.outlineVariant),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                constraints: const BoxConstraints(maxHeight: 400),
                child: _buildLiveSuggestions(),
              ),
            ),
        ],
      ),
    );
  }

  void _openSection(int tabIndex) {
    setState(() {
      _showSuggestions = false;
    });
    _animationController?.reverse();
    _focusNode.unfocus();
    AppShellScope.of(context)?.navigateToIndex(tabIndex);
  }

  void _openProperty(PropertyListItem property) {
    ref.read(selectedPropertyIdProvider.notifier).setPropertyId(property.id);
    _openSection(1);
  }

  void _openContact(Contact contact) {
    ref.read(selectedContactIdProvider.notifier).setContactId(contact.id);
    _openSection(2);
  }

  void _openTransaction() {
    _openSection(3);
  }

  Widget _buildLiveSuggestions() {
    final propertiesAsync = ref.watch(allPropertiesProvider);
    final contactsAsync = ref.watch(contactsProvider);
    final transactionsAsync = ref.watch(transactionsProvider(null));

    List<PropertyListItem> allProperties = [];
    List<Contact> allContacts = [];
    List<Transaction> allTransactions = [];

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(8),
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, size: 16, color: AppColors.gold),
              const SizedBox(width: 8),
              Text(
                'Suggestions pour "$_query"',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
        propertiesAsync.when(
          data: (result) {
            final properties = result['properties'] as List<PropertyListItem>;
            allProperties = _filterProperties(properties, _query);
            final filtered = allProperties.take(3).toList();
            if (filtered.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Text(
                    'Biens',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                ...filtered.map(
                  (p) => _buildSuggestionTile(
                    Icons.home,
                    p.title,
                    '${p.displayLocation} • ${p.displayPrice}',
                    AppColors.deepBlue,
                    () => _openProperty(p),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: TextButton.icon(
                    onPressed: () {
                      _openSection(1);
                    },
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: Text(
                      'Voir tous les biens (${allProperties.length})',
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => _buildShimmer(),
          error: (_, _) => const SizedBox.shrink(),
        ),
        contactsAsync.when(
          data: (result) {
            final contactsData = result['contacts'] as List? ?? [];
            final contactsList = contactsData.cast<Contact>();
            allContacts = _filterContacts(contactsList, _query);
            final filtered = allContacts.take(3).toList();
            if (filtered.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Text(
                    'Contacts',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                ...filtered.map(
                  (c) => _buildSuggestionTile(
                    Icons.person,
                    c.fullName,
                    c.email,
                    AppColors.gold,
                    () => _openContact(c),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: TextButton.icon(
                    onPressed: () {
                      _openSection(2);
                    },
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: Text(
                      'Voir tous les contacts (${allContacts.length})',
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => _buildShimmer(),
          error: (_, _) => const SizedBox.shrink(),
        ),
        transactionsAsync.when(
          data: (transactions) {
            allTransactions = _filterTransactions(transactions, _query);
            final filtered = allTransactions.take(3).toList();
            if (filtered.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Text(
                    'Transactions',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                ...filtered.map(
                  (t) => _buildSuggestionTile(
                    Icons.receipt_long,
                    t.reference,
                    '${t.type} • ${t.financieres.prixVenteTTC.toStringAsFixed(0)}€',
                    Colors.green,
                    _openTransaction,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: TextButton.icon(
                    onPressed: () {
                      _openSection(3);
                    },
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: Text(
                      'Voir toutes les transactions (${allTransactions.length})',
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => _buildShimmer(),
          error: (_, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildSuggestionTile(
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      dense: true,
      leading: Icon(icon, size: 20, color: color),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12),
      ),
      onTap: onTap,
    );
  }

  Widget _buildShimmer() {
    return Column(
      children: List.generate(
        2,
        (index) => ListTile(
          dense: true,
          leading: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          title: Container(
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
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
      return titleMatch || cityMatch || priceMatch;
    }).toList();
  }

  List<Contact> _filterContacts(List<Contact> contacts, String query) {
    final q = query.toLowerCase();
    return contacts.where((c) {
      final nameMatch = c.fullName.toLowerCase().contains(q);
      final emailMatch = c.email.toLowerCase().contains(q);
      return nameMatch || emailMatch;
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
      return refMatch || typeMatch;
    }).toList();
  }
}
