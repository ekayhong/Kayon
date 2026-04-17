import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'providers/property_providers.dart';
import 'providers/property_selection_provider.dart';
import 'providers/property_table_settings_provider.dart';
import 'widgets/property_data_table_view.dart';
import 'widgets/property_quick_preview.dart';
import 'widgets/property_table_filters_dialog.dart';
import 'widgets/property_print_dialog.dart';
import 'widgets/modern_property_filters_panel.dart';
import '../domain/entities/property.dart';
import '../../contact/data/models/contact_model.dart';
import '../../contact/domain/entities/contact.dart';
import '../../contact/presentation/widgets/contact_data_table_view_new.dart';
import '../../contact/presentation/pages/contact_edit_page.dart';
import '../../../shared/widgets/kayon_loading_indicator.dart';
import '../../../core/debug/performance_overlay.dart' as debug;
import '../../../core/services/dio_service.dart';
import 'property_detail_screen.dart';
import 'property_create_page.dart';

final transactionFiltersProvider =
    NotifierProvider<TransactionFiltersNotifier, Set<TransactionType>>(
      TransactionFiltersNotifier.new,
    );

class TransactionFiltersNotifier extends Notifier<Set<TransactionType>> {
  static const Set<TransactionType> _allTransactions = {
    TransactionType.sale,
    TransactionType.rental,
    TransactionType.lifeAnnuity,
    TransactionType.bareOwnership,
    TransactionType.usufructSale,
  };

  @override
  Set<TransactionType> build() => {};

  void toggleFilter(TransactionType type) {
    final next = Set<TransactionType>.from(state);
    if (next.contains(type)) {
      next.remove(type);
    } else {
      next.add(type);
    }

    // Si toutes les transactions sont sélectionnées, on revient à l'état "Tous".
    state = next.containsAll(_allTransactions) ? {} : next;
    ref.invalidate(allPropertiesProvider);
    ref.invalidate(allPropertiesPaginationProvider);
  }

  void setAll() {
    state = {};
    ref.invalidate(allPropertiesProvider);
    ref.invalidate(allPropertiesPaginationProvider);
  }
}

final propertyTypeFiltersProvider =
    NotifierProvider<PropertyTypeFiltersNotifier, Set<String>>(
      PropertyTypeFiltersNotifier.new,
    );

class PropertyTypeFiltersNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggleFilter(String type) {
    final newSet = Set<String>.from(state);
    if (newSet.contains(type)) {
      newSet.remove(type);
    } else {
      newSet.add(type);
    }
    state = newSet;
    // Compatibilite avec les ecrans encore bases sur FutureProvider.
    ref.invalidate(allPropertiesProvider);
    ref.invalidate(allPropertiesPaginationProvider);
  }

  void clear() {
    state = {};
    ref.invalidate(allPropertiesProvider);
    ref.invalidate(allPropertiesPaginationProvider);
  }
}

final selectedPropertyIdProvider =
    NotifierProvider<SelectedPropertyIdNotifier, String?>(
      SelectedPropertyIdNotifier.new,
    );

class SelectedPropertyIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setPropertyId(String? id) {
    state = id;
  }

  void clear() {
    state = null;
  }
}

class AllPropertiesScreen extends ConsumerStatefulWidget {
  const AllPropertiesScreen({super.key});

  @override
  ConsumerState<AllPropertiesScreen> createState() =>
      _AllPropertiesScreenState();
}

class _AllPropertiesScreenState extends ConsumerState<AllPropertiesScreen> {
  @override
  Widget build(BuildContext context) {
    final selectedTransactionFilters = ref.watch(transactionFiltersProvider);
    final selectedPropertyTypes = ref.watch(propertyTypeFiltersProvider);
    final selectedPropertyId = ref.watch(selectedPropertyIdProvider);
    final paginationState = ref.watch(allPropertiesPaginationProvider);

    final isDesktop = MediaQuery.of(context).size.width > 900;

    final properties = List<dynamic>.from(paginationState.properties);
    final totalCount = paginationState.totalCount;

    return debug.PerformanceOverlay(
      componentName: 'AllPropertiesScreen',
      child: Row(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  children: [
                    _buildModernHeader(
                      context,
                      ref,
                      selectedTransactionFilters,
                      selectedPropertyTypes,
                      totalCount,
                    ),
                    Expanded(
                      child: paginationState.isLoading && properties.isEmpty
                          ? _buildTableSkeleton(context)
                          : paginationState.error != null && properties.isEmpty
                          ? Center(
                              child: Text('Erreur: ${paginationState.error}'),
                            )
                          : properties.isEmpty
                          ? const Center(child: Text('Aucun bien'))
                          : _buildTableView(
                              properties,
                              context,
                              totalCount,
                              ref,
                              isDesktop && selectedPropertyId != null,
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
          if (isDesktop && selectedPropertyId != null)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 400,
              child: PropertyQuickPreview(
                propertyId: selectedPropertyId,
                onClose: () =>
                    ref.read(selectedPropertyIdProvider.notifier).clear(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildModernHeader(
    BuildContext context,
    WidgetRef ref,
    Set<TransactionType> selectedTransactionFilters,
    Set<String> selectedPropertyTypes,
    int propertyCount,
  ) {
    final advancedFilters = ref.watch(propertyTableFiltersProvider);
    final selectedProperties = ref.watch(propertySelectionProvider);
    final hasSelection = selectedProperties.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Barre d'actions principale (responsive)
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 980;
              final isUltraCompact = constraints.maxWidth < 700;

              final createButton = FilledButton.icon(
                onPressed: () => _showCreatePropertyDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'Nouveau bien',
                  style: TextStyle(fontSize: 13),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              );

              final countPill = Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.home_work_outlined,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$propertyCount ${propertyCount > 1 ? "biens" : "bien"}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );

              final actionsRow = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: hasSelection
                        ? () => _handlePrint(context, ref)
                        : null,
                    icon: const Icon(Icons.print, size: 20),
                    tooltip: 'Imprimer',
                  ),
                  IconButton(
                    onPressed: hasSelection
                        ? () => _handleExport(context)
                        : null,
                    icon: const Icon(Icons.download, size: 20),
                    tooltip: 'Exporter',
                  ),
                  IconButton(
                    onPressed: hasSelection
                        ? () => _handleShare(context)
                        : null,
                    icon: const Icon(Icons.share, size: 20),
                    tooltip: 'Partager',
                  ),
                ],
              );

              final actionsWrap = Wrap(
                spacing: 4,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: hasSelection
                        ? () => _handlePrint(context, ref)
                        : null,
                    icon: const Icon(Icons.print, size: 20),
                    tooltip: 'Imprimer',
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: hasSelection
                        ? () => _handleExport(context)
                        : null,
                    icon: const Icon(Icons.download, size: 20),
                    tooltip: 'Exporter',
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: hasSelection
                        ? () => _handleShare(context)
                        : null,
                    icon: const Icon(Icons.share, size: 20),
                    tooltip: 'Partager',
                  ),
                ],
              );

              if (isCompact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [createButton, countPill],
                    ),
                    const SizedBox(height: 8),
                    isUltraCompact
                        ? actionsWrap
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: actionsRow,
                          ),
                  ],
                );
              }

              return Row(
                children: [
                  createButton,
                  const SizedBox(width: 12),
                  countPill,
                  const Spacer(),
                  actionsRow,
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          // Nouveau panneau de filtres moderne
          ModernPropertyFiltersPanel(
            selectedTransactions: selectedTransactionFilters,
            selectedPropertyTypes: selectedPropertyTypes,
            advancedFilters: advancedFilters,
            onTransactionToggle: () {
              ref.read(transactionFiltersProvider.notifier).setAll();
            },
            onTransactionTypeToggle: (type) {
              ref.read(transactionFiltersProvider.notifier).toggleFilter(type);
            },
            onPropertyTypeToggle: (type) {
              ref.read(propertyTypeFiltersProvider.notifier).toggleFilter(type);
            },
            onClearAll: () {
              ref.read(transactionFiltersProvider.notifier).setAll();
              ref.read(propertyTypeFiltersProvider.notifier).clear();
              ref.read(propertyTableFiltersProvider.notifier).clearFilters();
            },
            onShowAdvancedFilters: () => _showFiltersDialog(context, ref),
          ),
          // Filtres avancés actifs (chips détaillés)
          if (advancedFilters.hasActiveFilters) ...[
            const SizedBox(height: 12),
            _buildActiveAdvancedFiltersRow(context, ref, advancedFilters),
          ],
        ],
      ),
    );
  }

  Widget _buildActiveAdvancedFiltersRow(
    BuildContext context,
    WidgetRef ref,
    PropertyTableFilters advancedFilters,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.tertiary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.filter_list_alt,
                size: 16,
                color: colorScheme.tertiary,
              ),
              const SizedBox(width: 8),
              Text(
                'Filtres avancés actifs',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onTertiaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (advancedFilters.status != null)
                _buildAdvancedFilterChip(
                  context,
                  ref,
                  icon: Icons.info_outline,
                  label: 'Statut: ${_getStatusLabel(advancedFilters.status!)}',
                  onDelete: () {
                    ref
                        .read(propertyTableFiltersProvider.notifier)
                        .updateFilters(
                          PropertyTableFilters(
                            minPrice: advancedFilters.minPrice,
                            maxPrice: advancedFilters.maxPrice,
                            city: advancedFilters.city,
                            minRooms: advancedFilters.minRooms,
                            minBedrooms: advancedFilters.minBedrooms,
                            minArea: advancedFilters.minArea,
                          ),
                        );
                  },
                ),
              if (advancedFilters.city != null)
                _buildAdvancedFilterChip(
                  context,
                  ref,
                  icon: Icons.location_on_outlined,
                  label: advancedFilters.city!,
                  onDelete: () {
                    ref
                        .read(propertyTableFiltersProvider.notifier)
                        .updateFilters(
                          PropertyTableFilters(
                            minPrice: advancedFilters.minPrice,
                            maxPrice: advancedFilters.maxPrice,
                            status: advancedFilters.status,
                            minRooms: advancedFilters.minRooms,
                            minBedrooms: advancedFilters.minBedrooms,
                            minArea: advancedFilters.minArea,
                          ),
                        );
                  },
                ),
              if (advancedFilters.minPrice != null ||
                  advancedFilters.maxPrice != null)
                _buildAdvancedFilterChip(
                  context,
                  ref,
                  icon: Icons.euro_outlined,
                  label: _formatPriceRange(
                    advancedFilters.minPrice,
                    advancedFilters.maxPrice,
                  ),
                  onDelete: () {
                    ref
                        .read(propertyTableFiltersProvider.notifier)
                        .updateFilters(
                          PropertyTableFilters(
                            status: advancedFilters.status,
                            city: advancedFilters.city,
                            minRooms: advancedFilters.minRooms,
                            minBedrooms: advancedFilters.minBedrooms,
                            minArea: advancedFilters.minArea,
                          ),
                        );
                  },
                ),
              if (advancedFilters.minRooms != null)
                _buildAdvancedFilterChip(
                  context,
                  ref,
                  icon: Icons.meeting_room_outlined,
                  label: '${advancedFilters.minRooms}+ pièces',
                  onDelete: () {
                    ref
                        .read(propertyTableFiltersProvider.notifier)
                        .updateFilters(
                          PropertyTableFilters(
                            minPrice: advancedFilters.minPrice,
                            maxPrice: advancedFilters.maxPrice,
                            status: advancedFilters.status,
                            city: advancedFilters.city,
                            minBedrooms: advancedFilters.minBedrooms,
                            minArea: advancedFilters.minArea,
                          ),
                        );
                  },
                ),
              if (advancedFilters.minBedrooms != null)
                _buildAdvancedFilterChip(
                  context,
                  ref,
                  icon: Icons.bed_outlined,
                  label: '${advancedFilters.minBedrooms}+ chambres',
                  onDelete: () {
                    ref
                        .read(propertyTableFiltersProvider.notifier)
                        .updateFilters(
                          PropertyTableFilters(
                            minPrice: advancedFilters.minPrice,
                            maxPrice: advancedFilters.maxPrice,
                            status: advancedFilters.status,
                            city: advancedFilters.city,
                            minRooms: advancedFilters.minRooms,
                            minArea: advancedFilters.minArea,
                          ),
                        );
                  },
                ),
              if (advancedFilters.minArea != null)
                _buildAdvancedFilterChip(
                  context,
                  ref,
                  icon: Icons.square_foot_outlined,
                  label: '${advancedFilters.minArea}+ m²',
                  onDelete: () {
                    ref
                        .read(propertyTableFiltersProvider.notifier)
                        .updateFilters(
                          PropertyTableFilters(
                            minPrice: advancedFilters.minPrice,
                            maxPrice: advancedFilters.maxPrice,
                            status: advancedFilters.status,
                            city: advancedFilters.city,
                            minRooms: advancedFilters.minRooms,
                            minBedrooms: advancedFilters.minBedrooms,
                          ),
                        );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedFilterChip(
    BuildContext context,
    WidgetRef ref, {
    required IconData icon,
    required String label,
    required VoidCallback onDelete,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.tertiary.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colorScheme.onTertiaryContainer),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onTertiaryContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onDelete,
            borderRadius: BorderRadius.circular(12),
            child: Icon(
              Icons.close,
              size: 16,
              color: colorScheme.onTertiaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  String _formatPriceRange(double? minPrice, double? maxPrice) {
    String formatPrice(double value) {
      final display = value % 1 == 0
          ? value.toInt().toString()
          : value.toStringAsFixed(2);
      return display.replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]} ',
      );
    }

    if (minPrice != null && maxPrice != null) {
      return '${formatPrice(minPrice)}€ - ${formatPrice(maxPrice)}€';
    } else if (minPrice != null) {
      return 'À partir de ${formatPrice(minPrice)}€';
    } else if (maxPrice != null) {
      return 'Jusqu\'à ${formatPrice(maxPrice)}€';
    }
    return '';
  }

  void _showCreatePropertyDialog(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PropertyCreatePage(),
        fullscreenDialog: true,
      ),
    );
  }

  Future<void> _handlePrint(BuildContext context, WidgetRef ref) async {
    final selectedProperties = ref.read(propertySelectionProvider);

    if (selectedProperties.isEmpty) return;

    final propertyDetails = await Future.wait(
      selectedProperties.map(
        (propertyId) => ref.read(propertyDetailProvider(propertyId).future),
      ),
    );

    final firstProperty = propertyDetails.first;

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => PropertyPrintDialog(
          property: firstProperty,
          selectedProperties: propertyDetails,
        ),
      );
    }
  }

  void _handleExport(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exporter'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.table_chart),
              title: const Text('Excel (.xlsx)'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Export Excel à venir')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('CSV (.csv)'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Export CSV à venir')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('PDF (.pdf)'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Export PDF à venir')),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  void _handleShare(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fonctionnalité de partage à venir')),
    );
  }

  void _showFiltersDialog(BuildContext context, WidgetRef ref) {
    debugPrint('Opening filters dialog');
    final currentFilters = ref.read(propertyTableFiltersProvider);
    showDialog(
      context: context,
      builder: (context) => PropertyTableFiltersDialog(
        initialFilters: currentFilters,
        onApply: (filters) {
          ref
              .read(propertyTableFiltersProvider.notifier)
              .updateFilters(filters);
          Navigator.pop(context);
        },
      ),
    );
  }

  Widget _buildTableView(
    List properties,
    BuildContext context,
    int totalCount,
    WidgetRef ref,
    bool isQuickPreviewVisible,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (scrollInfo.metrics.pixels >=
            scrollInfo.metrics.maxScrollExtent * 0.8) {
          ref.read(allPropertiesPaginationProvider.notifier).loadNextPage();
        }
        return false;
      },
      child: PropertyDataTableView(
        properties: properties.cast(),
        totalCount: totalCount,
        enableHorizontalScroll: isQuickPreviewVisible,
        onPropertyTap: (property) {
          final isDesktop = MediaQuery.of(context).size.width > 900;
          if (isDesktop) {
            ref
                .read(selectedPropertyIdProvider.notifier)
                .setPropertyId(property.id);
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PropertyDetailScreen(propertyId: property.id),
              ),
            );
          }
        },
        onSocial: (property) => Navigator.of(context).pushNamed(
          '/social/multidiffusion',
          arguments: {
            'propertyId': property.id,
            'propertyReference': property.displayReference,
          },
        ),
        onProspectsTap: (property) => _openPotentialProspects(
          context,
          property.id,
          property.displayReference,
        ),
        onEdit: (property) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PropertyDetailScreen(propertyId: property.id),
            ),
          );
        },
        onArchive: (property) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Archiver: ${property.title}'),
              action: SnackBarAction(label: 'ANNULER', onPressed: () {}),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openPotentialProspects(
    BuildContext context,
    String propertyId,
    String propertyReference,
  ) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: KayonLoadingIndicator(size: 72)),
    );

    try {
      final dio = GetIt.instance<DioService>().client;
      final response = await dio.get(
        '/properties/$propertyId/potential-prospects',
      );
      final data = response.data;

      final items = data is Map<String, dynamic>
          ? (data['items'] as List<dynamic>? ?? const <dynamic>[])
          : const <dynamic>[];

      final prospects = items
          .whereType<Map<String, dynamic>>()
          .map((item) {
            final contactJson = item['contact'] as Map<String, dynamic>?;
            if (contactJson == null) {
              return null;
            }

            final contact = ContactModel.fromJson(contactJson).toEntity();
            final isStrictMatch = item['isStrictMatch'] == true;
            return _PotentialProspectListItem(
              contact: contact,
              isStrictMatch: isStrictMatch,
            );
          })
          .whereType<_PotentialProspectListItem>()
          .toList();

      if (!context.mounted) {
        return;
      }

      Navigator.of(context, rootNavigator: true).pop();

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => _PotentialProspectsListPage(
            propertyReference: propertyReference,
            prospects: prospects,
          ),
        ),
      );
    } on DioException catch (ex) {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Impossible de charger les prospects potentiels (${ex.response?.statusCode ?? 'n/a'})',
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de charger les prospects potentiels'),
          ),
        );
      }
    }
  }

  Widget _buildTableSkeleton(BuildContext context) {
    return const KayonLoadingIndicator(
      size: 80,
      message: 'Chargement des propriétés...',
    );
  }

  String _getStatusLabel(String status) {
    return switch (status.toLowerCase()) {
      'available' => 'Disponible',
      'underoffer' => 'Sous offre',
      'sold' => 'Vendu',
      'rented' => 'Loué',
      'archived' => 'Archivé',
      'withdrawn' => 'Retiré',
      _ => status,
    };
  }
}

class _PotentialProspectsListPage extends ConsumerWidget {
  const _PotentialProspectsListPage({
    required this.propertyReference,
    required this.prospects,
  });

  final String propertyReference;
  final List<_PotentialProspectListItem> prospects;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _PotentialProspectsFilterView(
      propertyReference: propertyReference,
      prospects: prospects,
    );
  }
}

enum _PotentialProspectFilter { all, strict, nonStrict }

class _PotentialProspectsFilterView extends StatefulWidget {
  const _PotentialProspectsFilterView({
    required this.propertyReference,
    required this.prospects,
  });

  final String propertyReference;
  final List<_PotentialProspectListItem> prospects;

  @override
  State<_PotentialProspectsFilterView> createState() =>
      _PotentialProspectsFilterViewState();
}

class _PotentialProspectsFilterViewState
    extends State<_PotentialProspectsFilterView> {
  _PotentialProspectFilter _activeFilter = _PotentialProspectFilter.all;

  List<_PotentialProspectListItem> get _filteredProspects {
    switch (_activeFilter) {
      case _PotentialProspectFilter.strict:
        return widget.prospects.where((item) => item.isStrictMatch).toList();
      case _PotentialProspectFilter.nonStrict:
        return widget.prospects.where((item) => !item.isStrictMatch).toList();
      case _PotentialProspectFilter.all:
        return widget.prospects;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strictCount = widget.prospects
        .where((item) => item.isStrictMatch)
        .length;
    final nonStrictCount = widget.prospects.length - strictCount;
    final filteredContacts = _filteredProspects
        .map((item) => item.contact)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Prospects potentiels - ${widget.propertyReference}'),
      ),
      body: widget.prospects.isEmpty
          ? const Center(child: Text('Aucun prospect potentiel pour ce bien.'))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text('Tous (${widget.prospects.length})'),
                        selected: _activeFilter == _PotentialProspectFilter.all,
                        onSelected: (_) => setState(
                          () => _activeFilter = _PotentialProspectFilter.all,
                        ),
                      ),
                      ChoiceChip(
                        label: Text('Stricts ($strictCount)'),
                        selected:
                            _activeFilter == _PotentialProspectFilter.strict,
                        onSelected: (_) => setState(
                          () => _activeFilter = _PotentialProspectFilter.strict,
                        ),
                      ),
                      ChoiceChip(
                        label: Text('Non stricts ($nonStrictCount)'),
                        selected:
                            _activeFilter == _PotentialProspectFilter.nonStrict,
                        onSelected: (_) => setState(
                          () => _activeFilter =
                              _PotentialProspectFilter.nonStrict,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ContactDataTableView(
                    contacts: filteredContacts,
                    totalCount: filteredContacts.length,
                    onContactTap: (contact) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ContactEditPage(contact: contact),
                        ),
                      );
                    },
                    onEdit: (contact) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ContactEditPage(contact: contact),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _PotentialProspectListItem {
  const _PotentialProspectListItem({
    required this.contact,
    required this.isStrictMatch,
  });

  final Contact contact;
  final bool isStrictMatch;
}
