import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/layout/app_shell_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../property/domain/entities/property_list_item.dart';
import '../../../contact/domain/entities/contact.dart';
import '../../../transaction/domain/entities/transaction.dart';
import '../../../property/presentation/all_properties_screen.dart';
import '../../../property/presentation/property_detail_screen.dart';
import '../../../contact/presentation/pages/contact_list_page.dart';
import '../../../contact/presentation/pages/contact_edit_page.dart';
import '../../../property/presentation/providers/property_providers.dart';
import '../../../contact/presentation/providers/contact_providers.dart';
import '../../../transaction/presentation/providers/transaction_providers.dart';

class HeroSearchBar extends ConsumerStatefulWidget {
  const HeroSearchBar({super.key});

  @override
  ConsumerState<HeroSearchBar> createState() => _HeroSearchBarState();
}

class _HeroSearchBarState extends ConsumerState<HeroSearchBar> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  String _query = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _removeOverlay();
    _focusNode.removeListener(_onFocusChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus && _query.isNotEmpty) {
      _showOverlay();
    } else if (!_focusNode.hasFocus) {
      _removeOverlay();
    }
  }

  void _showOverlay() {
    _removeOverlay();
    _overlayEntry = _buildOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _updateOverlay() {
    if (_query.isEmpty) {
      _removeOverlay();
    } else if (_focusNode.hasFocus) {
      if (_overlayEntry == null) {
        _showOverlay();
      } else {
        _overlayEntry!.markNeedsBuild();
      }
    }
  }

  OverlayEntry _buildOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    // Capture le ProviderContainer pour le passer à l'Overlay
    final container = ProviderScope.containerOf(context);

    return OverlayEntry(
      builder: (_) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 8),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 400),
              // UncontrolledProviderScope rebranche Riverpod dans l'Overlay
              child: UncontrolledProviderScope(
                container: container,
                child: _SearchDropdown(
                  query: _query,
                  onPropertyTap: _openProperty,
                  onContactTap: _openContact,
                  onTransactionTap: () => _openSection(3),
                  onSeeAllProperties: () => _openSection(1),
                  onSeeAllContacts: () => _openSection(2),
                  onSeeAllTransactions: () => _openSection(3),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openSection(int tabIndex) {
    _removeOverlay();
    _focusNode.unfocus();
    AppShellScope.of(context)?.navigateToIndex(tabIndex);
  }

  void _openProperty(PropertyListItem property) {
    _removeOverlay();
    _focusNode.unfocus();
    final isDesktop = MediaQuery.of(context).size.width > 900;
    if (isDesktop) {
      ref.read(selectedPropertyIdProvider.notifier).setPropertyId(property.id);
      AppShellScope.of(context)?.navigateToIndex(1);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PropertyDetailScreen(propertyId: property.id),
        ),
      );
    }
  }

  void _openContact(Contact contact) {
    _removeOverlay();
    _focusNode.unfocus();
    final isDesktop = MediaQuery.of(context).size.width > 900;
    if (isDesktop) {
      ref.read(selectedContactIdProvider.notifier).setContactId(contact.id);
      AppShellScope.of(context)?.navigateToIndex(2);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ContactEditPage(contact: contact)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return CompositedTransformTarget(
      link: _layerLink,
      child: Focus(
        onKeyEvent: (node, event) {
          if (event.logicalKey.keyLabel == 'Escape') {
            _controller.clear();
            _query = '';
            _removeOverlay();
            _focusNode.unfocus();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Container(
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
                color: (_focusNode.hasFocus ? AppColors.deepBlue : Colors.black)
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
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 250), () {
                if (mounted) {
                  _query = value;
                  _updateOverlay();
                }
              });
            },
            onTap: () {
              if (_query.isNotEmpty) _showOverlay();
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
              suffixIcon: ValueListenableBuilder(
                valueListenable: _controller,
                builder: (_, value, __) => value.text.isNotEmpty
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest,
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
                              _query = '';
                              _removeOverlay();
                            },
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 20,
              ),
            ),
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}

class _SearchDropdown extends ConsumerWidget {
  final String query;
  final void Function(PropertyListItem) onPropertyTap;
  final void Function(Contact) onContactTap;
  final VoidCallback onTransactionTap;
  final VoidCallback onSeeAllProperties;
  final VoidCallback onSeeAllContacts;
  final VoidCallback onSeeAllTransactions;

  const _SearchDropdown({
    required this.query,
    required this.onPropertyTap,
    required this.onContactTap,
    required this.onTransactionTap,
    required this.onSeeAllProperties,
    required this.onSeeAllContacts,
    required this.onSeeAllTransactions,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final propertiesAsync = ref.watch(allPropertiesProvider);
    final contactsAsync = ref.watch(contactsProvider);
    final transactionsAsync = ref.watch(transactionsProvider(null));

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: ListView(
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
                  'Suggestions pour "$query"',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          propertiesAsync.when(
            data: (result) {
              final all = _filterProperties(
                result['properties'] as List<PropertyListItem>,
                query,
              );
              final shown = all.take(3).toList();
              if (shown.isEmpty) return const SizedBox.shrink();
              return _Section(
                label: 'Biens',
                seeAllLabel: 'Voir tous les biens (${all.length})',
                seeAllKey: const Key('hero-search-see-all-properties'),
                onSeeAll: onSeeAllProperties,
                children: shown
                    .map(
                      (p) => _SuggestionTile(
                        icon: Icons.home,
                        color: AppColors.deepBlue,
                        title: p.title,
                        subtitle: '${p.displayLocation} • ${p.displayPrice}',
                        onTap: () => onPropertyTap(p),
                      ),
                    )
                    .toList(),
              );
            },
            loading: () => const _Shimmer(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          contactsAsync.when(
            data: (result) {
              final all = _filterContacts(
                (result['contacts'] as List? ?? []).cast<Contact>(),
                query,
              );
              final shown = all.take(3).toList();
              if (shown.isEmpty) return const SizedBox.shrink();
              return _Section(
                label: 'Contacts',
                seeAllLabel: 'Voir tous les contacts (${all.length})',
                seeAllKey: const Key('hero-search-see-all-contacts'),
                onSeeAll: onSeeAllContacts,
                children: shown
                    .map(
                      (c) => _SuggestionTile(
                        icon: Icons.person,
                        color: AppColors.gold,
                        title: c.fullName,
                        subtitle: c.email,
                        onTap: () => onContactTap(c),
                      ),
                    )
                    .toList(),
              );
            },
            loading: () => const _Shimmer(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          transactionsAsync.when(
            data: (transactions) {
              final all = _filterTransactions(transactions, query);
              final shown = all.take(3).toList();
              if (shown.isEmpty) return const SizedBox.shrink();
              return _Section(
                label: 'Transactions',
                seeAllLabel: 'Voir toutes les transactions (${all.length})',
                seeAllKey: const Key('hero-search-see-all-transactions'),
                onSeeAll: onSeeAllTransactions,
                children: shown
                    .map(
                      (t) => _SuggestionTile(
                        icon: Icons.receipt_long,
                        color: Colors.green,
                        title: t.reference,
                        subtitle:
                            '${t.type} • ${t.financieres.prixVenteTTC.toStringAsFixed(0)}€',
                        onTap: onTransactionTap,
                      ),
                    )
                    .toList(),
              );
            },
            loading: () => const _Shimmer(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  List<PropertyListItem> _filterProperties(
    List<PropertyListItem> properties,
    String query,
  ) {
    final q = query.toLowerCase();
    return properties.where((p) {
      return p.title.toLowerCase().contains(q) ||
          (p.city?.toLowerCase().contains(q) ?? false) ||
          (p.price?.toString().contains(q) ?? false);
    }).toList();
  }

  List<Contact> _filterContacts(List<Contact> contacts, String query) {
    final q = query.toLowerCase();
    return contacts.where((c) {
      return c.fullName.toLowerCase().contains(q) ||
          c.email.toLowerCase().contains(q);
    }).toList();
  }

  List<Transaction> _filterTransactions(
    List<Transaction> transactions,
    String query,
  ) {
    final q = query.toLowerCase();
    return transactions.where((t) {
      return t.reference.toLowerCase().contains(q) ||
          t.type.toLowerCase().contains(q);
    }).toList();
  }
}

class _Section extends StatelessWidget {
  final String label;
  final String seeAllLabel;
  final Key seeAllKey;
  final VoidCallback onSeeAll;
  final List<Widget> children;

  const _Section({
    required this.label,
    required this.seeAllLabel,
    required this.seeAllKey,
    required this.onSeeAll,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ),
        ...children,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: TextButton.icon(
            key: seeAllKey,
            onPressed: onSeeAll,
            icon: const Icon(Icons.arrow_forward, size: 16),
            label: Text(seeAllLabel),
          ),
        ),
      ],
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SuggestionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
}

class _Shimmer extends StatelessWidget {
  const _Shimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        2,
        (_) => ListTile(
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
}
