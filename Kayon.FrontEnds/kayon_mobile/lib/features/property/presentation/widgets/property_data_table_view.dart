import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:kayon_mobile/core/preferences/table_preferences.dart';
import 'package:kayon_mobile/shared/widgets/logo_loader.dart';
import 'package:kayon_mobile/shared/widgets/agency_identity_badge.dart';
import '../../domain/entities/property_list_item.dart';
import '../../../agency/presentation/providers/agency_context_provider.dart';
import '../../../user/presentation/providers/profile_providers.dart';
import '../providers/property_selection_provider.dart';
import 'property_datasource_lazy.dart';

/// Custom ScrollBehavior pour un scroll plus fluide à la molette
class SmoothScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics();
  }
}

class PropertyDataTableView extends ConsumerStatefulWidget {
  final List<PropertyListItem> properties;
  final int? totalCount;
  final bool enableHorizontalScroll;
  final Function(PropertyListItem)? onPropertyTap;
  final Function(Set<String>)? onSelectionChanged;
  final Future<List<PropertyListItem>> Function(int pageIndex)? onLoadMore;
  final Function(PropertyListItem)? onProspectsTap;
  final Function(PropertyListItem)? onSocial;
  final Function(PropertyListItem)? onEdit;
  final Function(PropertyListItem)? onArchive;

  const PropertyDataTableView({
    super.key,
    required this.properties,
    this.totalCount,
    this.enableHorizontalScroll = false,
    this.onPropertyTap,
    this.onSelectionChanged,
    this.onLoadMore,
    this.onProspectsTap,
    this.onSocial,
    this.onEdit,
    this.onArchive,
  });

  @override
  ConsumerState<PropertyDataTableView> createState() =>
      _PropertyDataTableViewState();
}

class _PropertyDataTableViewState extends ConsumerState<PropertyDataTableView>
    with AutomaticKeepAliveClientMixin {
  PropertyLazyLoadingDataSource? _dataSource;
  Map<String, String> _agencyNamesById = const <String, String>{};
  Map<String, String> _agencyBrandColorsById = const <String, String>{};
  final DataGridController _dataGridController = DataGridController();
  final ScrollController _scrollController = ScrollController();
  final ScrollController _horizontalScrollController = ScrollController();
  bool _isInitialized = false;
  // ValueNotifiers pour isoler les rebuilds liés au scroll
  final ValueNotifier<bool> _showScrollToTop = ValueNotifier(false);
  final ValueNotifier<bool> _showHorizontalScrollHint = ValueNotifier(true);

  // Filtres de colonnes
  final Map<String, dynamic> _columnFilters = <String, dynamic>{};

  // Valeurs uniques pour les filtres dropdown
  Set<String> _uniqueTypes = <String>{};
  Set<String> _uniqueStatuses = <String>{};
  Set<String> _uniqueCities = <String>{};
  Set<String> _uniqueTransactionTypes = <String>{};
  double? _minPrice;
  double? _maxPrice;

  // Configuration des colonnes visibles
  Map<String, bool> _visibleColumns = <String, bool>{};

  // Métadonnées des colonnes
  Map<String, ColumnMetadata> _columnMetadata = <String, ColumnMetadata>{};
  List<String> _columnOrder = <String>[];

  String? _sortColumn;
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();

    // Initialiser les colonnes visibles
    _visibleColumns = {
      'reference': true,
      'transactionType': false,
      'status': true,
      'type': true,
      'price': true,
      'city': true,
      'postalCode': false,
      'livingArea': false,
      'roomsCount': false,
      'bedroomsCount': false,
      'landArea': false,
      'agency': true,
      'updatedAt': false,
      'createdAt': false,
      'actions': true,
    };

    // Initialiser les métadonnées des colonnes
    _columnMetadata = {
      'reference': ColumnMetadata(
        'Référence / Titre',
        280,
        Alignment.centerLeft,
        true,
      ),
      'type': ColumnMetadata('Type', 120, Alignment.centerLeft, true),
      'price': ColumnMetadata('Prix', 130, Alignment.centerRight, true),
      'city': ColumnMetadata('Ville', 150, Alignment.centerLeft, true),
      'postalCode': ColumnMetadata(
        'Code Postal',
        100,
        Alignment.centerLeft,
        true,
      ),
      'status': ColumnMetadata('Statut', 110, Alignment.centerLeft, true),
      'transactionType': ColumnMetadata(
        'Transaction',
        110,
        Alignment.centerLeft,
        true,
      ),
      'bedroomsCount': ColumnMetadata(
        'Chambres',
        90,
        Alignment.centerRight,
        false,
      ),
      'roomsCount': ColumnMetadata('Pièces', 80, Alignment.centerRight, false),
      'livingArea': ColumnMetadata(
        'Surface hab.',
        110,
        Alignment.centerRight,
        false,
      ),
      'landArea': ColumnMetadata(
        'Surface terrain',
        120,
        Alignment.centerRight,
        false,
      ),
      'agency': ColumnMetadata('Agence', 170, Alignment.centerLeft, false),
      'createdAt': ColumnMetadata('Créé le', 110, Alignment.centerLeft, false),
      'updatedAt': ColumnMetadata(
        'Modifié le',
        110,
        Alignment.centerLeft,
        false,
      ),
      'actions': ColumnMetadata('Actions', 176, Alignment.center, false),
    };

    _columnOrder = [
      'reference',
      'transactionType',
      'status',
      'type',
      'price',
      'city',
      'postalCode',
      'livingArea',
      'roomsCount',
      'bedroomsCount',
      'landArea',
      'agency',
      'updatedAt',
      'createdAt',
      'actions',
    ];

    // Écouter le scroll pour afficher/masquer le bouton "Retour en haut"
    _scrollController.addListener(_onScroll);
    _horizontalScrollController.addListener(_onHorizontalScroll);
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      _showScrollToTop.value = _scrollController.offset > 500;
    }
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _scrollHorizontallyForward() {
    if (!_horizontalScrollController.hasClients) {
      return;
    }

    final position = _horizontalScrollController.position;
    final step = (position.viewportDimension * 0.8).clamp(240.0, 420.0);
    final targetOffset = (position.pixels + step).clamp(
      0.0,
      position.maxScrollExtent,
    );

    _horizontalScrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _scrollHorizontallyBackward() {
    if (!_horizontalScrollController.hasClients) {
      return;
    }

    final position = _horizontalScrollController.position;
    final step = (position.viewportDimension * 0.8).clamp(240.0, 420.0);
    final targetOffset = (position.pixels - step).clamp(
      0.0,
      position.maxScrollExtent,
    );

    _horizontalScrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _onHorizontalScroll() {
    if (!_horizontalScrollController.hasClients) return;
    _showHorizontalScrollHint.value =
        _horizontalScrollController.offset <= 8;
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _initializeDataSource();
      _loadTablePreferences();
      _isInitialized = true;
    }
  }

  @override
  void didUpdateWidget(PropertyDataTableView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.properties != widget.properties && _dataSource != null) {
      _extractUniqueValues();
      _applyFilters();
    }

    if (!oldWidget.enableHorizontalScroll && widget.enableHorizontalScroll) {
      if (_horizontalScrollController.hasClients) {
        _horizontalScrollController.jumpTo(0);
      }
      _showHorizontalScrollHint.value = true;
    }
  }

  Future<void> _loadTablePreferences() async {
    final userId = ref.read(currentUserProvider)?.id ?? 'anonymous';
    final saved = await TablePreferencesStorage.load(
      scope: 'properties',
      userId: userId,
      agencyId: null,
    );
    if (!mounted || saved == null) {
      return;
    }

    final visible = saved['visibleColumns'];
    if (visible is Map) {
      for (final entry in visible.entries) {
        final key = entry.key.toString();
        if (_visibleColumns.containsKey(key) && entry.value is bool) {
          _visibleColumns[key] = entry.value as bool;
        }
      }
    }

    final widths = saved['columnWidths'];
    if (widths is Map) {
      for (final entry in widths.entries) {
        final key = entry.key.toString();
        final value = entry.value;
        if (_columnMetadata.containsKey(key) && value is num) {
          final old = _columnMetadata[key]!;
          final width = value.toDouble().clamp(60.0, 1200.0);
          _columnMetadata[key] = ColumnMetadata(
            old.title,
            width,
            old.alignment,
            old.filterable,
          );
        }
      }
    }

    final sort = saved['sort'];
    if (sort is Map) {
      final column = sort['column'];
      final ascending = sort['ascending'];
      if (column is String && _columnMetadata.containsKey(column)) {
        _sortColumn = column;
      }
      if (ascending is bool) {
        _sortAscending = ascending;
      }
    }

    final order = saved['columnOrder'];
    if (order is List) {
      final parsedOrder = order
          .whereType<String>()
          .where(_columnMetadata.containsKey)
          .toList();

      if (parsedOrder.isNotEmpty) {
        _columnOrder = parsedOrder;
      }

      for (final key in _columnMetadata.keys) {
        if (!_columnOrder.contains(key)) {
          _columnOrder.add(key);
        }
      }
    }

    setState(() {
      _applyFilters();
    });
  }

  Future<void> _saveTablePreferences() async {
    final userId = ref.read(currentUserProvider)?.id ?? 'anonymous';
    await TablePreferencesStorage.save(
      scope: 'properties',
      userId: userId,
      agencyId: null,
      payload: {
        'visibleColumns': _visibleColumns,
        'columnWidths': {
          for (final entry in _columnMetadata.entries)
            entry.key: entry.value.width,
        },
        'columnOrder': _columnOrder,
        'sort': {'column': _sortColumn, 'ascending': _sortAscending},
      },
    );
  }

  void _showPreferencesSavedToast([
    String message = 'Préférences enregistrées',
  ]) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 1200),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _resetTablePreferences() async {
    final userId = ref.read(currentUserProvider)?.id ?? 'anonymous';
    await TablePreferencesStorage.clear(
      scope: 'properties',
      userId: userId,
      agencyId: null,
    );

    setState(() {
      _visibleColumns = {
        'reference': true,
        'transactionType': false,
        'status': true,
        'type': true,
        'price': true,
        'city': true,
        'postalCode': false,
        'livingArea': false,
        'roomsCount': false,
        'bedroomsCount': false,
        'landArea': false,
        'agency': true,
        'updatedAt': false,
        'createdAt': false,
        'actions': true,
      };

      _columnMetadata = {
        'reference': ColumnMetadata(
          'Référence / Titre',
          280,
          Alignment.centerLeft,
          true,
        ),
        'type': ColumnMetadata('Type', 120, Alignment.centerLeft, true),
        'price': ColumnMetadata('Prix', 130, Alignment.centerRight, true),
        'city': ColumnMetadata('Ville', 150, Alignment.centerLeft, true),
        'postalCode': ColumnMetadata(
          'Code Postal',
          100,
          Alignment.centerLeft,
          true,
        ),
        'status': ColumnMetadata('Statut', 110, Alignment.centerLeft, true),
        'transactionType': ColumnMetadata(
          'Transaction',
          110,
          Alignment.centerLeft,
          true,
        ),
        'bedroomsCount': ColumnMetadata(
          'Chambres',
          90,
          Alignment.centerRight,
          false,
        ),
        'roomsCount': ColumnMetadata(
          'Pièces',
          80,
          Alignment.centerRight,
          false,
        ),
        'livingArea': ColumnMetadata(
          'Surface hab.',
          110,
          Alignment.centerRight,
          false,
        ),
        'landArea': ColumnMetadata(
          'Surface terrain',
          120,
          Alignment.centerRight,
          false,
        ),
        'agency': ColumnMetadata('Agence', 170, Alignment.centerLeft, false),
        'createdAt': ColumnMetadata(
          'Créé le',
          110,
          Alignment.centerLeft,
          false,
        ),
        'updatedAt': ColumnMetadata(
          'Modifié le',
          110,
          Alignment.centerLeft,
          false,
        ),
        'actions': ColumnMetadata('Actions', 176, Alignment.center, false),
      };

      _columnOrder = [
        'reference',
        'transactionType',
        'status',
        'type',
        'price',
        'city',
        'postalCode',
        'livingArea',
        'roomsCount',
        'bedroomsCount',
        'landArea',
        'agency',
        'updatedAt',
        'createdAt',
        'actions',
      ];

      _sortColumn = null;
      _sortAscending = true;
      _columnFilters.clear();
      _initializeDataSource();
    });

    _showPreferencesSavedToast('Préférences réinitialisées');
  }

  Future<void> _confirmAndResetTablePreferences() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Réinitialiser la vue ?'),
        content: const Text(
          'Cette action va réinitialiser les colonnes, tailles, tri et filtres de la table.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _resetTablePreferences();
    }
  }

  bool _isColumnSortable(String columnName) {
    return {
      'reference',
      'transactionType',
      'status',
      'type',
      'price',
      'city',
      'postalCode',
      'livingArea',
      'roomsCount',
      'bedroomsCount',
      'landArea',
      'agency',
      'updatedAt',
      'createdAt',
    }.contains(columnName);
  }

  void _toggleSort(String columnName) {
    if (!_isColumnSortable(columnName)) {
      return;
    }

    setState(() {
      if (_sortColumn == columnName) {
        _sortAscending = !_sortAscending;
      } else {
        _sortColumn = columnName;
        _sortAscending = true;
      }
      _applyFilters();
    });
    _saveTablePreferences();
  }

  int _compareValues(dynamic left, dynamic right) {
    if (left == null && right == null) return 0;
    if (left == null) return -1;
    if (right == null) return 1;

    if (left is num && right is num) {
      return left.compareTo(right);
    }

    if (left is DateTime && right is DateTime) {
      return left.compareTo(right);
    }

    return left.toString().toLowerCase().compareTo(
      right.toString().toLowerCase(),
    );
  }

  dynamic _extractSortablePropertyValue(
    PropertyListItem property,
    String columnName,
  ) {
    switch (columnName) {
      case 'reference':
        return property.displayReference;
      case 'transactionType':
        return property.transactionType;
      case 'status':
        return property.status;
      case 'type':
        return property.propertyType;
      case 'price':
        return property.price;
      case 'city':
        return property.city;
      case 'postalCode':
        return property.postalCode;
      case 'livingArea':
        return property.livingArea;
      case 'roomsCount':
        return property.roomsCount;
      case 'bedroomsCount':
        return property.bedroomsCount;
      case 'landArea':
        return property.landArea;
      case 'agency':
        return property.agencyId ?? '-';
      case 'updatedAt':
        return property.updatedAt;
      case 'createdAt':
        return property.createdAt;
      default:
        return null;
    }
  }

  void _applySort(List<PropertyListItem> properties) {
    final activeSortColumn = _sortColumn;
    if (activeSortColumn == null || !_isColumnSortable(activeSortColumn)) {
      return;
    }

    properties.sort((a, b) {
      final result = _compareValues(
        _extractSortablePropertyValue(a, activeSortColumn),
        _extractSortablePropertyValue(b, activeSortColumn),
      );
      return _sortAscending ? result : -result;
    });
  }

  void _initializeDataSource() {
    final selectedPropertyIds = ref.read(propertySelectionProvider);

    // Extraire les valeurs uniques pour les filtres
    _extractUniqueValues();

    _dataSource = PropertyLazyLoadingDataSource(
      initialProperties: widget.properties,
      onPropertyTap: widget.onPropertyTap,
      selectedPropertyIds: selectedPropertyIds,
      onSelectionChanged: (selection) {
        // Mettre à jour le provider Riverpod
        ref.read(propertySelectionProvider.notifier).clearSelection();
        for (String id in selection) {
          ref.read(propertySelectionProvider.notifier).toggleSelection(id);
        }

        // Mettre à jour le datasource pour forcer le rebuild des checkboxes
        _dataSource?.updateSelection(selection);

        widget.onSelectionChanged?.call(selection);
      },
      colorScheme: Theme.of(context).colorScheme,
      onLoadMore: widget.onLoadMore,
      onProspectsTap: widget.onProspectsTap,
      onSocial: widget.onSocial,
      visibleColumns: _visibleColumns,
      columnOrder: _columnOrder,
      getCellValue: _getCellValue,
      agencyNamesById: _agencyNamesById,
      agencyBrandColorsById: _agencyBrandColorsById,
      onEdit: widget.onEdit,
      onArchive: widget.onArchive,
    );

    // Appliquer les filtres initiaux si présents
    _applyFilters();
  }

  dynamic _getCellValue(PropertyListItem property, String columnName) {
    switch (columnName) {
      case 'reference':
        return property;
      case 'type':
        return _getPropertyTypeLabel(property.propertyType);
      case 'price':
        return property.price != null
            ? '${(property.price! / 1000).toStringAsFixed(0)}k€'
            : '-';
      case 'city':
        return property.city?.isEmpty ?? true ? '-' : property.city!;
      case 'postalCode':
        return property.postalCode ?? '-';
      case 'status':
        final statusValue = property.status?.isEmpty ?? true
            ? 'Nouveau'
            : property.status!;
        return {'text': statusValue, 'color': _getStatusColor(statusValue)};
      case 'transactionType':
        return _getDisplayTransactionType(property.transactionType);
      case 'potentialProspectsCount':
        return property.displayPotentialProspects;
      case 'bedroomsCount':
        return property.bedroomsCount?.toString() ?? '-';
      case 'roomsCount':
        return property.roomsCount?.toString() ?? '-';
      case 'livingArea':
        return property.livingArea != null
            ? '${property.livingArea!.toStringAsFixed(0)} m²'
            : '-';
      case 'landArea':
        return property.landArea != null
            ? '${property.landArea!.toStringAsFixed(0)} m²'
            : '-';
      case 'agency':
        return property.agencyId ?? '-';
      case 'createdAt':
        return property.createdAt != null
            ? '${property.createdAt!.day}/${property.createdAt!.month}/${property.createdAt!.year}'
            : '-';
      case 'updatedAt':
        return property.updatedAt != null
            ? '${property.updatedAt!.day}/${property.updatedAt!.month}/${property.updatedAt!.year}'
            : '-';
      default:
        return '-';
    }
  }

  String _getPropertyTypeLabel(String? type) {
    if (type == null || type.isEmpty) return '-';
    return _getDisplayPropertyType(type);
  }

  bool _isSameMap(Map<String, String> a, Map<String, String> b) {
    if (identical(a, b)) {
      return true;
    }

    if (a.length != b.length) {
      return false;
    }

    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) {
        return false;
      }
    }

    return true;
  }

  String _getAgencyLabel(String? agencyId) {
    if (agencyId == null || agencyId.trim().isEmpty) {
      return 'Agence inconnue';
    }

    return _agencyNamesById[agencyId] ?? agencyId;
  }

  Color _getAgencyColor(String? agencyId) {
    if (agencyId == null || agencyId.trim().isEmpty) {
      return Theme.of(context).colorScheme.outlineVariant;
    }

    final brandColor = _agencyBrandColorsById[agencyId];
    if (brandColor == null || brandColor.trim().isEmpty) {
      return Theme.of(context).colorScheme.primary;
    }

    try {
      final hex = brandColor.replaceAll('#', '');
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      }
      if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
    } catch (_) {
      // Fallback below.
    }

    return Theme.of(context).colorScheme.primary;
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
      case 'disponible':
        return Colors.green;
      case 'sold':
      case 'vendu':
        return Colors.red;
      case 'rented':
      case 'loué':
        return Colors.orange;
      case 'undercontract':
      case 'sous compromis':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  void _extractUniqueValues() {
    _uniqueTypes = widget.properties
        .map((p) => p.propertyType)
        .where((t) => t != null && t.isNotEmpty)
        .cast<String>()
        .toSet();

    _uniqueStatuses = widget.properties
        .map((p) => p.status)
        .where((s) => s != null && s.isNotEmpty)
        .cast<String>()
        .toSet();

    _uniqueCities = widget.properties
        .map((p) => p.city)
        .where((c) => c != null && c.isNotEmpty)
        .cast<String>()
        .toSet();

    _uniqueTransactionTypes = widget.properties
        .map((p) => p.transactionType)
        .where((t) => t.isNotEmpty)
        .toSet();

    final prices = widget.properties
        .map((p) => p.price)
        .where((p) => p != null)
        .cast<double>()
        .toList();

    if (prices.isNotEmpty) {
      _minPrice = prices.reduce((a, b) => a < b ? a : b);
      _maxPrice = prices.reduce((a, b) => a > b ? a : b);
    }
  }

  void _applyFilters() {
    if (_dataSource == null) return;

    List<PropertyListItem> filteredProperties = List.from(widget.properties);

    // Filtre par référence/titre (texte libre)
    if (_columnFilters['reference'] != null &&
        _columnFilters['reference'].isNotEmpty) {
      final searchText = _columnFilters['reference'].toLowerCase();
      filteredProperties = filteredProperties.where((property) {
        return property.displayReference.toLowerCase().contains(searchText) ||
            property.title.toLowerCase().contains(searchText);
      }).toList();
    }

    // Filtre par type (multi-sélection)
    if (_columnFilters['type'] != null &&
        (_columnFilters['type'] as Set<String>).isNotEmpty) {
      final selectedTypes = _columnFilters['type'] as Set<String>;
      filteredProperties = filteredProperties.where((property) {
        return selectedTypes.contains(property.propertyType);
      }).toList();
    }

    // Filtre par prix (range)
    if (_columnFilters['priceMin'] != null ||
        _columnFilters['priceMax'] != null) {
      final minPrice = _columnFilters['priceMin'] as double?;
      final maxPrice = _columnFilters['priceMax'] as double?;

      filteredProperties = filteredProperties.where((property) {
        if (property.price == null) return false;
        if (minPrice != null && property.price! < minPrice) return false;
        if (maxPrice != null && property.price! > maxPrice) return false;
        return true;
      }).toList();
    }

    // Filtre par ville (multi-sélection)
    if (_columnFilters['city'] != null &&
        (_columnFilters['city'] as Set<String>).isNotEmpty) {
      final selectedCities = _columnFilters['city'] as Set<String>;
      filteredProperties = filteredProperties.where((property) {
        return selectedCities.contains(property.city);
      }).toList();
    }

    // Filtre par code postal (texte libre)
    if (_columnFilters['postalCode'] != null &&
        _columnFilters['postalCode'].isNotEmpty) {
      final searchText = _columnFilters['postalCode'].toLowerCase();
      filteredProperties = filteredProperties.where((property) {
        return property.postalCode?.toLowerCase().contains(searchText) ?? false;
      }).toList();
    }

    // Filtre par statut (multi-sélection)
    if (_columnFilters['status'] != null &&
        (_columnFilters['status'] as Set<String>).isNotEmpty) {
      final selectedStatuses = _columnFilters['status'] as Set<String>;
      filteredProperties = filteredProperties.where((property) {
        return selectedStatuses.contains(property.status);
      }).toList();
    }

    // Filtre par type de transaction (multi-sélection)
    if (_columnFilters['transactionType'] != null &&
        (_columnFilters['transactionType'] as Set<String>).isNotEmpty) {
      final selectedTypes = _columnFilters['transactionType'] as Set<String>;
      filteredProperties = filteredProperties.where((property) {
        return selectedTypes.contains(property.transactionType);
      }).toList();
    }

    _applySort(filteredProperties);

    _dataSource!.updateProperties(filteredProperties);
  }

  void _syncAgencyVisuals(
    Map<String, String> namesById,
    Map<String, String> brandColorsById,
  ) {
    if (_isSameMap(_agencyNamesById, namesById) &&
        _isSameMap(_agencyBrandColorsById, brandColorsById)) {
      return;
    }

    _agencyNamesById = namesById;
    _agencyBrandColorsById = brandColorsById;
    _dataSource?.updateAgencyVisuals(
      agencyNamesById: _agencyNamesById,
      agencyBrandColorsById: _agencyBrandColorsById,
    );
  }

  void _showColumnFilter(String columnName, String columnTitle) {
    switch (columnName) {
      case 'reference':
      case 'postalCode':
        _showTextFilter(columnName, columnTitle);
        break;
      case 'type':
        _showMultiSelectFilter(
          columnName,
          columnTitle,
          _uniqueTypes,
          (type) => _getDisplayPropertyType(type),
        );
        break;
      case 'price':
        _showPriceRangeFilter();
        break;
      case 'city':
        _showMultiSelectFilter(
          columnName,
          columnTitle,
          _uniqueCities,
          (city) => city,
        );
        break;
      case 'status':
        _showMultiSelectFilter(
          columnName,
          columnTitle,
          _uniqueStatuses,
          (status) => _getDisplayStatus(status),
        );
        break;
      case 'transactionType':
        _showMultiSelectFilter(
          columnName,
          columnTitle,
          _uniqueTransactionTypes,
          (type) => _getDisplayTransactionType(type),
        );
        break;
    }
  }

  String _getDisplayTransactionType(String type) {
    switch (type.toLowerCase()) {
      case 'sale':
        return 'Vente';
      case 'rent':
      case 'rental':
        return 'Location';
      case 'lifeannuity':
        return 'Viager';
      case 'bareownership':
        return 'Nue-propriete';
      case 'usufructsale':
        return 'Usufruit';
      default:
        return type;
    }
  }

  String _getDisplayPropertyType(String type) {
    switch (type.toLowerCase()) {
      case 'house':
        return 'Maison';
      case 'apartment':
        return 'Appartement';
      case 'land':
        return 'Terrain';
      case 'commercial':
        return 'Local commercial';
      case 'lifeannuity':
        return 'Viager';
      case 'parking':
        return 'Parking';
      case 'building':
        return 'Immeuble';
      case 'office':
        return 'Bureau';
      case 'other':
        return 'Autre';
      default:
        return type;
    }
  }

  String _getDisplayStatus(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return 'Disponible';
      case 'sold':
        return 'Vendu';
      case 'rented':
        return 'Loué';
      case 'underoffer':
      case 'undercontract':
        return 'Sous compromis';
      case 'archived':
        return 'Archive';
      case 'withdrawn':
        return 'Retire';
      default:
        return status;
    }
  }

  void _showTextFilter(String columnName, String columnTitle) {
    final currentFilter = _columnFilters[columnName] as String? ?? '';
    final controller = TextEditingController(text: currentFilter);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Filtrer: $columnTitle'),
        content: SizedBox(
          width: isDesktop ? 400 : MediaQuery.of(context).size.width * 0.8,
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Rechercher...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: currentFilter.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        controller.clear();
                      },
                    )
                  : null,
            ),
            autofocus: true,
            onSubmitted: (value) {
              setState(() {
                if (value.isEmpty) {
                  _columnFilters.remove(columnName);
                } else {
                  _columnFilters[columnName] = value;
                }
              });
              _applyFilters();
              Navigator.pop(context);
            },
          ),
        ),
        actions: [
          if (currentFilter.isNotEmpty)
            TextButton(
              onPressed: () {
                setState(() {
                  _columnFilters.remove(columnName);
                });
                _applyFilters();
                Navigator.pop(context);
              },
              child: const Text('Effacer'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                if (controller.text.isEmpty) {
                  _columnFilters.remove(columnName);
                } else {
                  _columnFilters[columnName] = controller.text;
                }
              });
              _applyFilters();
              Navigator.pop(context);
            },
            child: const Text('Appliquer'),
          ),
        ],
      ),
    );
  }

  void _showMultiSelectFilter(
    String columnName,
    String columnTitle,
    Set<String> availableValues,
    String Function(String) displayMapper,
  ) {
    final currentSelection =
        _columnFilters[columnName] as Set<String>? ?? <String>{};
    final selectedValues = Set<String>.from(currentSelection);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Filtrer: $columnTitle'),
          content: SizedBox(
            width: isDesktop ? 400 : MediaQuery.of(context).size.width * 0.8,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (availableValues.length > 5)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            setDialogState(() {
                              selectedValues.addAll(availableValues);
                            });
                          },
                          icon: const Icon(Icons.select_all, size: 18),
                          label: const Text('Tout'),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            setDialogState(() {
                              selectedValues.clear();
                            });
                          },
                          icon: const Icon(Icons.clear, size: 18),
                          label: const Text('Aucun'),
                        ),
                      ],
                    ),
                  ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: availableValues.map((value) {
                      final isSelected = selectedValues.contains(value);
                      return CheckboxListTile(
                        dense: true,
                        title: Text(displayMapper(value)),
                        value: isSelected,
                        onChanged: (checked) {
                          setDialogState(() {
                            if (checked == true) {
                              selectedValues.add(value);
                            } else {
                              selectedValues.remove(value);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            if (currentSelection.isNotEmpty)
              TextButton(
                onPressed: () {
                  setState(() {
                    _columnFilters.remove(columnName);
                  });
                  _applyFilters();
                  Navigator.pop(context);
                },
                child: const Text('Effacer'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  if (selectedValues.isEmpty) {
                    _columnFilters.remove(columnName);
                  } else {
                    _columnFilters[columnName] = selectedValues;
                  }
                });
                _applyFilters();
                Navigator.pop(context);
              },
              child: const Text('Appliquer'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPriceRangeFilter() {
    if (_minPrice == null || _maxPrice == null) return;

    final currentMinPrice = _columnFilters['priceMin'] as double? ?? _minPrice!;
    final currentMaxPrice = _columnFilters['priceMax'] as double? ?? _maxPrice!;
    final isDesktop = MediaQuery.of(context).size.width > 900;

    double minValue = currentMinPrice;
    double maxValue = currentMaxPrice;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Filtrer: Prix'),
          content: SizedBox(
            width: isDesktop ? 400 : MediaQuery.of(context).size.width * 0.8,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fourchette: ${_formatPrice(minValue)} - ${_formatPrice(maxValue)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Text('Minimum: ${_formatPrice(minValue)}'),
                Slider(
                  value: minValue,
                  min: _minPrice!,
                  max: _maxPrice!,
                  divisions: 100,
                  label: _formatPrice(minValue),
                  onChanged: (value) {
                    setDialogState(() {
                      minValue = value;
                      if (minValue > maxValue) {
                        maxValue = minValue;
                      }
                    });
                  },
                ),
                const SizedBox(height: 8),
                Text('Maximum: ${_formatPrice(maxValue)}'),
                Slider(
                  value: maxValue,
                  min: _minPrice!,
                  max: _maxPrice!,
                  divisions: 100,
                  label: _formatPrice(maxValue),
                  onChanged: (value) {
                    setDialogState(() {
                      maxValue = value;
                      if (maxValue < minValue) {
                        minValue = maxValue;
                      }
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            if (_columnFilters.containsKey('priceMin') ||
                _columnFilters.containsKey('priceMax'))
              TextButton(
                onPressed: () {
                  setState(() {
                    _columnFilters.remove('priceMin');
                    _columnFilters.remove('priceMax');
                  });
                  _applyFilters();
                  Navigator.pop(context);
                },
                child: const Text('Effacer'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  if (minValue == _minPrice && maxValue == _maxPrice) {
                    _columnFilters.remove('priceMin');
                    _columnFilters.remove('priceMax');
                  } else {
                    _columnFilters['priceMin'] = minValue;
                    _columnFilters['priceMax'] = maxValue;
                  }
                });
                _applyFilters();
                Navigator.pop(context);
              },
              child: const Text('Appliquer'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(double price) {
    if (price >= 1000000) {
      return '${(price / 1000000).toStringAsFixed(1)}M€';
    } else if (price >= 1000) {
      return '${(price / 1000).toStringAsFixed(0)}k€';
    } else {
      return '${price.toStringAsFixed(0)}€';
    }
  }

  void _showColumnManager() {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    const lockedColumns = <String>{'reference', 'actions'};

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Gérer les colonnes'),
          content: SizedBox(
            width: isDesktop ? 500 : MediaQuery.of(context).size.width * 0.9,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        setDialogState(() {
                          _visibleColumns.updateAll((key, value) => true);
                        });
                      },
                      icon: const Icon(Icons.select_all, size: 18),
                      label: const Text('Tout afficher'),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        setDialogState(() {
                          _visibleColumns.updateAll(
                            (key, value) => lockedColumns.contains(key),
                          );
                        });
                      },
                      icon: const Icon(Icons.clear, size: 18),
                      label: const Text('Tout masquer'),
                    ),
                  ],
                ),
                const Divider(),
                Flexible(
                  child: ReorderableListView.builder(
                    shrinkWrap: true,
                    buildDefaultDragHandles: false,
                    itemCount: _columnOrder.length,
                    onReorder: (oldIndex, newIndex) {
                      setDialogState(() {
                        if (oldIndex < newIndex) {
                          newIndex -= 1;
                        }
                        final moved = _columnOrder.removeAt(oldIndex);
                        _columnOrder.insert(newIndex, moved);
                      });
                    },
                    itemBuilder: (context, index) {
                      final columnName = _columnOrder[index];
                      final metadata = _columnMetadata[columnName]!;
                      final isVisible = _visibleColumns[columnName]!;
                      final isLocked = lockedColumns.contains(columnName);

                      return ListTile(
                        key: ValueKey(columnName),
                        dense: true,
                        leading: Checkbox(
                          value: isVisible,
                          onChanged: isLocked
                              ? null
                              : (checked) {
                                  setDialogState(() {
                                    _visibleColumns[columnName] =
                                        checked ?? false;
                                  });
                                },
                        ),
                        title: Text(metadata.title),
                        subtitle: Row(
                          children: [
                            if (isLocked)
                              const Text(
                                'Obligatoire',
                                style: TextStyle(fontSize: 11),
                              ),
                            if (isLocked) const SizedBox(width: 8),
                            if (metadata.filterable)
                              const Text(
                                'Filtrable',
                                style: TextStyle(fontSize: 11),
                              ),
                            const SizedBox(width: 8),
                            Text(
                              'Largeur: ${metadata.width.toInt()}px',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, size: 18),
                              tooltip: isLocked
                                  ? 'Largeur verrouillée'
                                  : 'Modifier la largeur',
                              onPressed: isLocked
                                  ? null
                                  : () {
                                      _showColumnWidthDialog(
                                        columnName,
                                        metadata,
                                        setDialogState,
                                      );
                                    },
                            ),
                            ReorderableDragStartListener(
                              index: index,
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(Icons.drag_indicator),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  // Recréer le datasource avec les nouvelles colonnes visibles
                  _initializeDataSource();
                });
                _saveTablePreferences();
                _showPreferencesSavedToast();
              },
              child: const Text('Appliquer'),
            ),
          ],
        ),
      ),
    );
  }

  void _showColumnWidthDialog(
    String columnName,
    ColumnMetadata metadata,
    StateSetter setDialogState,
  ) {
    final controller = TextEditingController(
      text: metadata.width.toInt().toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Largeur: ${metadata.title}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Largeur (px)',
            hintText: 'Ex: 150',
            suffixText: 'px',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              final newWidth = double.tryParse(controller.text);
              if (newWidth != null && newWidth > 50 && newWidth < 1000) {
                setDialogState(() {
                  _columnMetadata[columnName] = ColumnMetadata(
                    metadata.title,
                    newWidth,
                    metadata.alignment,
                    metadata.filterable,
                  );
                });
                _saveTablePreferences();
                _showPreferencesSavedToast();
                Navigator.pop(context);
              }
            },
            child: const Text('Appliquer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    ref.listen(userAgenciesProvider, (_, next) {
      next.whenData((agencies) {
        final namesById = <String, String>{};
        final colorsById = <String, String>{};
        for (final agency in agencies) {
          namesById[agency.id] = agency.legalName;
          colorsById[agency.id] = agency.brandColor;
        }
        _syncAgencyVisuals(namesById, colorsById);
      });
    });

    if (_dataSource == null) {
      return const Center(child: LogoLoader());
    }

    if (_dataSource!.properties.isEmpty) {
      return Column(
        children: [
          _buildToolbar(),
          const Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.home_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Aucune propriété trouvée'),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final isDesktop = MediaQuery.of(context).size.width > 900;

    return isDesktop ? _buildDesktopGrid() : _buildMobileList();
  }

  Widget _buildDesktopGrid() {
    final visibleColumns = _columnOrder
        .where((columnName) => _visibleColumns[columnName] ?? false)
        .toList(growable: false);
    final columnsWidth = visibleColumns.fold<double>(
      50,
      (sum, columnName) => sum + (_columnMetadata[columnName]?.width ?? 120),
    );

    return Column(
      children: [
        _buildToolbar(),
        Expanded(
          child: Stack(
            children: [
              ScrollConfiguration(
                behavior: SmoothScrollBehavior(),
                child: Listener(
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

                      final canScrollHorizontally =
                          widget.enableHorizontalScroll &&
                          _horizontalScrollController.hasClients &&
                          _horizontalScrollController.position.maxScrollExtent >
                              0;
                      final shouldUseHorizontal =
                          canScrollHorizontally &&
                          (dx.abs() > 0.1 || isShiftPressed);

                      if (shouldUseHorizontal) {
                        final horizontalDelta = dx.abs() > 0.1 ? dx : dy;
                        final adjustedHorizontalDelta = horizontalDelta * 0.5;
                        final newHorizontalOffset =
                            (_horizontalScrollController.offset +
                                    adjustedHorizontalDelta)
                                .clamp(
                                  0.0,
                                  _horizontalScrollController
                                      .position
                                      .maxScrollExtent,
                                );

                        _horizontalScrollController.animateTo(
                          newHorizontalOffset,
                          duration: const Duration(milliseconds: 100),
                          curve: Curves.easeOutCubic,
                        );
                        return;
                      }

                      // Scroll vertical par défaut
                      if (_scrollController.hasClients) {
                        final adjustedVerticalDelta = dy * 0.5;
                        final newOffset =
                            (_scrollController.offset + adjustedVerticalDelta)
                                .clamp(
                                  0.0,
                                  _scrollController.position.maxScrollExtent,
                                );

                        _scrollController.animateTo(
                          newOffset,
                          duration: const Duration(milliseconds: 100),
                          curve: Curves.easeOutCubic,
                        );
                      }
                    }
                  },
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      // Synchroniser notre ScrollController avec le scroll interne du DataGrid
                      if (notification is ScrollUpdateNotification) {
                        if (!_scrollController.hasClients) return false;

                        // Mettre à jour notre controller sans déclencher de notification
                        _scrollController.jumpTo(
                          notification.metrics.pixels.clamp(
                            0.0,
                            notification.metrics.maxScrollExtent,
                          ),
                        );
                      }
                      return false;
                    },
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final minTableWidth = columnsWidth + 16;
                        final table = SizedBox(
                          width: widget.enableHorizontalScroll
                              ? (constraints.maxWidth > minTableWidth
                                    ? constraints.maxWidth
                                    : minTableWidth)
                              : constraints.maxWidth,
                          child: SfDataGrid(
                            source: _dataSource!,
                            controller: _dataGridController,
                            columns: _buildColumns(),
                            rowHeight: 56,
                            headerRowHeight: 48,
                            columnWidthMode: ColumnWidthMode.none,
                            allowColumnsResizing: true,
                            columnResizeMode: ColumnResizeMode.onResize,
                            onColumnResizeUpdate: (ColumnResizeUpdateDetails details) {
                              // Bloquer le redimensionnement de la colonne actions
                              if (details.column.columnName == 'actions') {
                                return false;
                              }

                              // Mettre à jour la largeur de la colonne dans les métadonnées
                              setState(() {
                                if (_columnMetadata.containsKey(
                                  details.column.columnName,
                                )) {
                                  final oldMetadata =
                                      _columnMetadata[details
                                          .column
                                          .columnName]!;
                                  _columnMetadata[details.column.columnName] =
                                      ColumnMetadata(
                                        oldMetadata.title,
                                        details.width,
                                        oldMetadata.alignment,
                                        oldMetadata.filterable,
                                      );
                                }
                              });
                              _saveTablePreferences();
                              return true;
                            },
                            allowSorting: false,
                            allowFiltering: false,
                            shrinkWrapRows: false,
                            onCellTap: (DataGridCellTapDetails details) {
                              if (details.rowColumnIndex.rowIndex > 0 &&
                                  details.rowColumnIndex.columnIndex != 0) {
                                final index =
                                    details.rowColumnIndex.rowIndex - 1;
                                if (index < _dataSource!.properties.length) {
                                  final property =
                                      _dataSource!.properties[index];
                                  widget.onPropertyTap?.call(property);
                                }
                              }
                            },
                            gridLinesVisibility: GridLinesVisibility.horizontal,
                            headerGridLinesVisibility:
                                GridLinesVisibility.horizontal,
                            selectionMode: SelectionMode.single,
                          ),
                        );

                        final hasHorizontalOverflow =
                            widget.enableHorizontalScroll &&
                            minTableWidth > constraints.maxWidth;
                        final horizontalOffset =
                            _horizontalScrollController.hasClients
                            ? _horizontalScrollController.offset
                            : 0.0;
                        final maxHorizontalOffset =
                            _horizontalScrollController.hasClients
                            ? _horizontalScrollController
                                  .position
                                  .maxScrollExtent
                            : 0.0;
                        final showLeftScrollHint =
                            hasHorizontalOverflow && horizontalOffset > 8;
                        final showRightScrollHint =
                            hasHorizontalOverflow &&
                            horizontalOffset < maxHorizontalOffset - 8;

                        if (!hasHorizontalOverflow) {
                          return table;
                        }

                        return Stack(
                          children: [
                            SingleChildScrollView(
                              controller: _horizontalScrollController,
                              scrollDirection: Axis.horizontal,
                              child: table,
                            ),
                            if (showLeftScrollHint)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: _scrollHorizontallyBackward,
                                    child: Container(
                                      width: 34,
                                      height: double.infinity,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                          colors: [
                                            Theme.of(context)
                                                .colorScheme
                                                .surface
                                                .withValues(alpha: 0.92),
                                            Theme.of(context)
                                                .colorScheme
                                                .surface
                                                .withValues(alpha: 0.0),
                                          ],
                                        ),
                                      ),
                                      child: Center(
                                        child: Icon(
                                          Icons.chevron_left_rounded,
                                          size: 18,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant
                                              .withValues(alpha: 0.85),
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
                                    onTap: _scrollHorizontallyForward,
                                    child: Container(
                                      width: 34,
                                      height: double.infinity,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                          colors: [
                                            Theme.of(context)
                                                .colorScheme
                                                .surface
                                                .withValues(alpha: 0.0),
                                            Theme.of(context)
                                                .colorScheme
                                                .surface
                                                .withValues(alpha: 0.92),
                                          ],
                                        ),
                                      ),
                                      child: Center(
                                        child: Icon(
                                          Icons.chevron_right_rounded,
                                          size: 18,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant
                                              .withValues(alpha: 0.85),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
              // Bouton "Retour en haut"
              ValueListenableBuilder<bool>(
                valueListenable: _showScrollToTop,
                builder: (context, show, child) => show
                    ? Positioned(
                        right: 24,
                        bottom: 24,
                        child: FloatingActionButton(
                          mini: true,
                          onPressed: _scrollToTop,
                          tooltip: 'Retour en haut',
                          child: const Icon(Icons.arrow_upward),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<GridColumn> _buildColumns() {
    // Vérification de sécurité
    if (_visibleColumns.isEmpty || _columnMetadata.isEmpty) {
      return [
        GridColumn(
          columnName: 'selected',
          width: 50,
          visible: true,
          label: Container(),
        ),
      ];
    }

    final scheme = Theme.of(context).colorScheme;
    final headerStyle = TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 13,
      color: scheme.onSurface,
    );

    // IMPORTANT: L'ordre DOIT correspondre à l'ordre des cellules dans le datasource!
    // Datasource order: selected, puis colonnes explicites ci-dessous
    // Nous devons donc respecter l'ordre défini ci-dessous
    final columnOrder = ['selected', ..._columnOrder];

    final columns = <GridColumn>[];

    for (final columnName in columnOrder) {
      if (columnName == 'selected') {
        // Sélection (toujours visible)
        columns.add(
          GridColumn(
            columnName: 'selected',
            width: 50,
            visible: true,
            label: Container(
              padding: const EdgeInsets.all(8),
              alignment: Alignment.center,
              child: GestureDetector(
                onTap: () {
                  final allSelected =
                      _dataSource!.properties.length ==
                      ref.read(propertySelectionProvider).length;

                  Set<String> newSelection;
                  if (allSelected) {
                    ref
                        .read(propertySelectionProvider.notifier)
                        .clearSelection();
                    newSelection = {};
                  } else {
                    final allIds = _dataSource!.properties
                        .map((p) => p.id)
                        .toList();
                    ref
                        .read(propertySelectionProvider.notifier)
                        .selectAll(allIds);
                    newSelection = allIds.toSet();
                  }

                  _dataSource?.updateSelection(newSelection);
                },
                child: const Icon(Icons.done_all, size: 20),
              ),
            ),
          ),
        );
      } else if (_columnMetadata.containsKey(columnName) &&
          _visibleColumns.containsKey(columnName)) {
        final metadata = _columnMetadata[columnName]!;
        final isVisible = _visibleColumns[columnName] ?? true;

        columns.add(
          GridColumn(
            columnName: columnName,
            width: metadata.width,
            visible: isVisible,
            label: metadata.filterable
                ? _buildColumnHeader(
                    metadata.title,
                    columnName,
                    headerStyle,
                    metadata.alignment,
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    alignment: metadata.alignment,
                    child: Text(
                      metadata.title,
                      style: headerStyle,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
          ),
        );
      }
    }

    return columns;
  }

  Widget _buildColumnHeader(
    String title,
    String columnName,
    TextStyle style,
    Alignment alignment,
  ) {
    bool hasFilter = false;

    // Vérifier si un filtre est actif pour cette colonne
    switch (columnName) {
      case 'reference':
        hasFilter =
            _columnFilters.containsKey(columnName) &&
            (_columnFilters[columnName] as String).isNotEmpty;
        break;
      case 'type':
      case 'city':
      case 'status':
        hasFilter =
            _columnFilters.containsKey(columnName) &&
            (_columnFilters[columnName] as Set<String>).isNotEmpty;
        break;
      case 'price':
        hasFilter =
            _columnFilters.containsKey('priceMin') ||
            _columnFilters.containsKey('priceMax');
        break;
    }

    final scheme = Theme.of(context).colorScheme;
    final sortable = _isColumnSortable(columnName);
    final isSorted = _sortColumn == columnName;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: InkWell(
              onTap: sortable ? () => _toggleSort(columnName) : null,
              borderRadius: BorderRadius.circular(4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      style: style,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isSorted) ...[
                    const SizedBox(width: 2),
                    Icon(
                      _sortAscending
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      size: 12,
                      color: scheme.primary,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: () => _showColumnFilter(columnName, title),
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                hasFilter ? Icons.filter_alt : Icons.filter_alt_outlined,
                size: 16,
                color: hasFilter ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getFilterDescription() {
    final List<String> descriptions = [];

    // Référence
    if (_columnFilters.containsKey('reference') &&
        (_columnFilters['reference'] as String).isNotEmpty) {
      descriptions.add('Réf: "${_columnFilters['reference']}"');
    }

    // Type
    if (_columnFilters.containsKey('type') &&
        (_columnFilters['type'] as Set<String>).isNotEmpty) {
      final types = (_columnFilters['type'] as Set<String>)
          .map((t) => _getDisplayPropertyType(t))
          .join(', ');
      descriptions.add('Type: $types');
    }

    // Prix
    if (_columnFilters.containsKey('priceMin') ||
        _columnFilters.containsKey('priceMax')) {
      final minPrice = _columnFilters['priceMin'] as double?;
      final maxPrice = _columnFilters['priceMax'] as double?;

      if (minPrice != null && maxPrice != null) {
        descriptions.add(
          'Prix: ${_formatPrice(minPrice)} - ${_formatPrice(maxPrice)}',
        );
      } else if (minPrice != null) {
        descriptions.add('Prix: ≥ ${_formatPrice(minPrice)}');
      } else if (maxPrice != null) {
        descriptions.add('Prix: ≤ ${_formatPrice(maxPrice)}');
      }
    }

    // Ville
    if (_columnFilters.containsKey('city') &&
        (_columnFilters['city'] as Set<String>).isNotEmpty) {
      final cities = (_columnFilters['city'] as Set<String>).toList();
      if (cities.length <= 3) {
        descriptions.add('Ville: ${cities.join(', ')}');
      } else {
        descriptions.add(
          'Ville: ${cities.take(2).join(', ')} +${cities.length - 2}',
        );
      }
    }

    // Statut
    if (_columnFilters.containsKey('status') &&
        (_columnFilters['status'] as Set<String>).isNotEmpty) {
      final statuses = (_columnFilters['status'] as Set<String>)
          .map((s) => _getDisplayStatus(s))
          .join(', ');
      descriptions.add('Statut: $statuses');
    }

    return descriptions.join(' • ');
  }

  Widget _buildToolbar() {
    final selectedCount = ref.watch(propertySelectionProvider).length;
    final scheme = Theme.of(context).colorScheme;
    final filterDescription = _getFilterDescription();
    final hasActiveFilters = filterDescription.isNotEmpty;

    // Calculer le nombre total de propriétés
    final totalProperties = widget.totalCount ?? widget.properties.length;

    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
      ),
      child: Row(
        children: [
          Text(
            '$totalProperties propriétés',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
              fontSize: 16,
            ),
          ),
          if (hasActiveFilters) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.filter_alt,
                      size: 14,
                      color: scheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        filterDescription,
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 6),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _columnFilters.clear();
                        });
                        _applyFilters();
                      },
                      icon: Icon(
                        Icons.clear_all,
                        size: 14,
                        color: scheme.onPrimaryContainer,
                      ),
                      label: Text(
                        'Effacer tout',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 0,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else
            const Spacer(),
          if (selectedCount > 0) ...[
            const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '$selectedCount sélectionné(s)',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.view_column),
            tooltip: 'Gérer les colonnes',
            onPressed: _showColumnManager,
          ),
          IconButton(
            icon: const Icon(Icons.restore),
            tooltip: 'Réinitialiser la vue',
            onPressed: _confirmAndResetTablePreferences,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
            onPressed: () {
              _dataSource!.updateProperties(widget.properties);
              setState(() {
                _columnFilters.clear();
              });
              _applyFilters();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMobileList() {
    final selectedPropertyIds = ref.watch(propertySelectionProvider);
    final properties = _dataSource!.properties;

    if (properties.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.home_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Aucune propriété trouvée'),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildMobileToolbar(),
        Expanded(
          child: Stack(
            children: [
              ListView.builder(
                controller: _scrollController,
                itemCount: properties.length + 1,
                itemExtent: null,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildMobileHeader(selectedPropertyIds, properties);
                  }
                  final property = properties[index - 1];
                  final isSelected = selectedPropertyIds.contains(property.id);
                  return _buildMobilePropertyCard(property, isSelected);
                },
              ),
              // Bouton "Retour en haut"
              ValueListenableBuilder<bool>(
                valueListenable: _showScrollToTop,
                builder: (context, show, child) => show
                    ? Positioned(
                        right: 16,
                        bottom: 16,
                        child: FloatingActionButton(
                          mini: true,
                          onPressed: _scrollToTop,
                          tooltip: 'Retour en haut',
                          child: const Icon(Icons.arrow_upward),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileToolbar() {
    final scheme = Theme.of(context).colorScheme;
    final filterDescription = _getFilterDescription();
    final hasActiveFilters = filterDescription.isNotEmpty;

    // Calculer le nombre total de propriétés
    final totalProperties = widget.totalCount ?? widget.properties.length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '$totalProperties propriétés',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const Spacer(),
              if (hasActiveFilters)
                IconButton(
                  icon: const Icon(Icons.clear_all, size: 20),
                  tooltip: 'Effacer tout',
                  onPressed: () {
                    setState(() {
                      _columnFilters.clear();
                    });
                    _applyFilters();
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildMobileFilterChip('Référence', 'reference'),
                const SizedBox(width: 8),
                _buildMobileFilterChip('Type', 'type'),
                const SizedBox(width: 8),
                _buildMobileFilterChip('Prix', 'price'),
                const SizedBox(width: 8),
                _buildMobileFilterChip('Ville', 'city'),
                const SizedBox(width: 8),
                _buildMobileFilterChip('Statut', 'status'),
              ],
            ),
          ),
          if (hasActiveFilters) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.filter_alt,
                    size: 14,
                    color: scheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      filterDescription,
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMobileFilterChip(String label, String columnName) {
    final scheme = Theme.of(context).colorScheme;
    bool hasFilter = false;

    switch (columnName) {
      case 'reference':
        hasFilter =
            _columnFilters.containsKey(columnName) &&
            (_columnFilters[columnName] as String).isNotEmpty;
        break;
      case 'type':
      case 'city':
      case 'status':
        hasFilter =
            _columnFilters.containsKey(columnName) &&
            (_columnFilters[columnName] as Set<String>).isNotEmpty;
        break;
      case 'price':
        hasFilter =
            _columnFilters.containsKey('priceMin') ||
            _columnFilters.containsKey('priceMax');
        break;
    }

    return FilterChip(
      label: Text(label),
      selected: hasFilter,
      onSelected: (_) => _showColumnFilter(columnName, label),
      avatar: Icon(
        hasFilter ? Icons.filter_alt : Icons.filter_alt_outlined,
        size: 16,
        color: hasFilter ? scheme.primary : scheme.onSurfaceVariant,
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        color: hasFilter ? scheme.primary : scheme.onSurface,
      ),
    );
  }

  Widget _buildMobileHeader(
    Set<String> selectedPropertyIds,
    List<PropertyListItem> properties,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Set<String> newSelection;
              if (selectedPropertyIds.length == properties.length) {
                ref.read(propertySelectionProvider.notifier).clearSelection();
                newSelection = {};
              } else {
                final allIds = properties.map((p) => p.id).toList();
                ref.read(propertySelectionProvider.notifier).selectAll(allIds);
                newSelection = allIds.toSet();
              }

              // Mettre à jour le datasource pour forcer le rebuild des checkboxes
              _dataSource?.updateSelection(newSelection);
            },
            child: Icon(
              selectedPropertyIds.length == properties.length
                  ? Icons.done_all
                  : Icons.select_all,
              color: scheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            selectedPropertyIds.isEmpty
                ? '${widget.totalCount ?? properties.length} propriétés'
                : '${selectedPropertyIds.length}/${widget.totalCount ?? properties.length}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobilePropertyCard(PropertyListItem property, bool isSelected) {
    final scheme = Theme.of(context).colorScheme;
    final agencyLabel = _getAgencyLabel(property.agencyId);
    final agencyColor = _getAgencyColor(property.agencyId);
    return RepaintBoundary(
      child: InkWell(
        onTap: () => widget.onPropertyTap?.call(property),
        onLongPress: () => ref
            .read(propertySelectionProvider.notifier)
            .toggleSelection(property.id),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected ? scheme.primaryContainer : scheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? scheme.primary : scheme.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Checkbox(
                value: isSelected,
                onChanged: (_) => ref
                    .read(propertySelectionProvider.notifier)
                    .toggleSelection(property.id),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      property.city ?? '-',
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '${(property.price ?? 0 / 1000).toStringAsFixed(0)}k€',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: scheme.primary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          property.propertyType?.split('.').last ?? '-',
                          style: TextStyle(
                            fontSize: 11,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AgencyIdentityBadge(
                        label: agencyLabel,
                        color: agencyColor,
                        compact: true,
                        maxWidth: 160,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _showScrollToTop.dispose();
    _showHorizontalScrollHint.dispose();
    _dataGridController.dispose();
    _scrollController.dispose();
    _horizontalScrollController.dispose();
    super.dispose();
  }
}

class ColumnMetadata {
  final String title;
  final double width;
  final Alignment alignment;
  final bool filterable;

  ColumnMetadata(this.title, this.width, this.alignment, this.filterable);
}
