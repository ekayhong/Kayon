import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/agency/presentation/providers/agency_context_provider.dart';
import '../../features/property/domain/entities/property.dart';
import '../../features/property/domain/entities/property_list_item.dart';
import '../../features/property/presentation/providers/property_providers.dart';

class PropertyLinkSection extends ConsumerWidget {
  const PropertyLinkSection({
    super.key,
    required this.selectedPropertyIds,
    required this.onSelectedPropertyIdsChanged,
    this.title = 'Propriétés liées',
    this.emptyLabel = 'Aucune propriété liée pour le moment.',
  });

  final List<String> selectedPropertyIds;
  final ValueChanged<List<String>> onSelectedPropertyIdsChanged;
  final String title;
  final String emptyLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.home_work_outlined,
                  color: scheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${selectedPropertyIds.length} sélectionnée(s)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () async {
                  final nextIds = await showModalBottomSheet<List<String>>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => _PropertyLinkPickerSheet(
                      initialSelectedPropertyIds: selectedPropertyIds,
                    ),
                  );

                  if (nextIds != null) {
                    onSelectedPropertyIdsChanged(nextIds);
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('Lier'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (selectedPropertyIds.isEmpty)
            _EmptyLinkedPropertiesHint(text: emptyLabel)
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: selectedPropertyIds
                  .map(
                    (propertyId) => _LinkedPropertyChip(
                      propertyId: propertyId,
                      onRemoved: () {
                        final nextIds = List<String>.from(selectedPropertyIds)
                          ..remove(propertyId);
                        onSelectedPropertyIdsChanged(nextIds);
                      },
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _EmptyLinkedPropertiesHint extends StatelessWidget {
  const _EmptyLinkedPropertiesHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.link_off_outlined, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

String _propertyLabel(Property property) {
  final code = property.propertyCode?.trim();
  if (code != null && code.isNotEmpty) return code;
  final title = property.title.trim();
  return title.isNotEmpty ? title : property.id;
}

class _LinkedPropertyChip extends ConsumerWidget {
  const _LinkedPropertyChip({
    required this.propertyId,
    required this.onRemoved,
  });

  final String propertyId;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final propertyAsync = ref.watch(propertyDetailProvider(propertyId));
    final scheme = Theme.of(context).colorScheme;

    return propertyAsync.when(
      data: (property) {
        final label = _propertyLabel(property);
        final secondary = property.displayLocation.isNotEmpty
            ? property.displayLocation
            : property.displayPrice;

        return InputChip(
          avatar: CircleAvatar(
            backgroundColor: scheme.primaryContainer,
            child: Icon(
              Icons.home_work_outlined,
              size: 16,
              color: scheme.primary,
            ),
          ),
          label: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  secondary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          onDeleted: onRemoved,
          deleteIcon: const Icon(Icons.close, size: 18),
          backgroundColor: scheme.surfaceContainerHighest.withValues(
            alpha: 0.6,
          ),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        );
      },
      loading: () => Chip(
        avatar: const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        label: Text(propertyId),
      ),
      error: (_, _) => InputChip(label: Text(propertyId), onDeleted: onRemoved),
    );
  }
}

class _PropertyLinkPickerSheet extends ConsumerStatefulWidget {
  const _PropertyLinkPickerSheet({required this.initialSelectedPropertyIds});

  final List<String> initialSelectedPropertyIds;

  @override
  ConsumerState<_PropertyLinkPickerSheet> createState() =>
      _PropertyLinkPickerSheetState();
}

class _PropertyLinkPickerSheetState
    extends ConsumerState<_PropertyLinkPickerSheet> {
  static const int _pageSize = 20;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Set<String> _selectedIds = {};
  final List<PropertyListItem> _items = [];

  Timer? _debounce;
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 0;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedIds.addAll(widget.initialSelectedPropertyIds);
    _scrollController.addListener(_handleScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (_scrollController.position.extentAfter < 320) {
      _loadNextPage();
    }
  }

  Future<void> _reload() async {
    _currentPage = 0;
    _hasMore = true;
    _items.clear();
    await _loadNextPage(reset: true);
  }

  Future<void> _loadNextPage({bool reset = false}) async {
    if (_isLoading || !_hasMore) return;

    setState(() => _isLoading = true);

    try {
      final agencyId = ref.read(currentAgencyProvider);
      final usecase = ref.read(getPropertiesUseCaseProvider);
      final response = await usecase(
        page: _currentPage + 1,
        pageSize: _pageSize,
        search: _query.isEmpty ? null : _query,
        agencyId: agencyId,
      );

      final fetched =
          (response['properties'] as List?)?.cast<PropertyListItem>() ??
          const <PropertyListItem>[];
      final totalCount = response['totalCount'] as int? ?? 0;

      setState(() {
        _currentPage += 1;
        _items.addAll(fetched);
        _hasMore = _items.length < totalCount && fetched.isNotEmpty;
      });
    } catch (_) {
      if (mounted && reset) {
        setState(() {
          _hasMore = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => _query = value.trim());
      _reload();
    });
  }

  void _toggleSelection(String propertyId) {
    setState(() {
      if (_selectedIds.contains(propertyId)) {
        _selectedIds.remove(propertyId);
      } else {
        _selectedIds.add(propertyId);
      }
    });
  }

  void _confirm() {
    Navigator.of(context).pop(_selectedIds.toList());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final selectedCount = _selectedIds.length;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isDesktop ? 920 : double.infinity,
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        child: Material(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(Icons.search, color: scheme.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lier des propriétés',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$selectedCount sélectionnée(s)',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Rechercher par référence, ville ou titre',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.45,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      selectedCount == 0
                          ? 'Sélectionnez une ou plusieurs propriétés.'
                          : '$selectedCount propriété(s) déjà sélectionnée(s).',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _items.isEmpty && !_isLoading
                      ? Center(
                          child: Text(
                            _query.isEmpty
                                ? 'Aucune propriété disponible'
                                : 'Aucun résultat pour "$_query"',
                          ),
                        )
                      : ListView.separated(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                          itemCount: _items.length + (_hasMore ? 1 : 0),
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            if (index >= _items.length) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                child: Center(
                                  child: _isLoading
                                      ? const CircularProgressIndicator()
                                      : const SizedBox.shrink(),
                                ),
                              );
                            }

                            final item = _items[index];
                            final selected = _selectedIds.contains(item.id);

                            return _SelectablePropertyCard(
                              item: item,
                              selected: selected,
                              onTap: () => _toggleSelection(item.id),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _confirm,
                          child: Text(
                            selectedCount == 0
                                ? 'Aucune sélection'
                                : 'Valider ($selectedCount)',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectablePropertyCard extends StatelessWidget {
  const _SelectablePropertyCard({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final PropertyListItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.45)
              : scheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.4 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 96,
                height: 84,
                child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: item.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => Container(
                          color: scheme.surfaceContainerHighest,
                          child: Icon(
                            Icons.home_work_outlined,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        errorWidget: (_, _, _) => Container(
                          color: scheme.surfaceContainerHighest,
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : Container(
                        color: scheme.surfaceContainerHighest,
                        child: Icon(
                          Icons.home_work_outlined,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Checkbox(value: selected, onChanged: (_) => onTap()),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.displayReference,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PropertyMetaBadge(
                        label: item.displayPropertyType,
                        icon: Icons.category_outlined,
                      ),
                      _PropertyMetaBadge(
                        label: item.displayStatus,
                        icon: _statusIcon(item.status),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.displayLocation.isNotEmpty
                        ? item.displayLocation
                        : 'Localisation non renseignée',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.euro_outlined,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.displayPrice,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (item.propertyType != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            item.displayPropertyType,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PropertyMetaBadge extends StatelessWidget {
  const _PropertyMetaBadge({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

IconData _statusIcon(String? status) {
  switch (status?.toLowerCase()) {
    case 'sold':
      return Icons.check_circle_outline;
    case 'rented':
      return Icons.key_outlined;
    case 'undercontract':
      return Icons.handshake_outlined;
    case 'available':
    default:
      return Icons.verified_outlined;
  }
}
