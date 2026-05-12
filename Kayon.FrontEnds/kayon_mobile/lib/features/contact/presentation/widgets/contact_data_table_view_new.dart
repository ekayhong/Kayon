import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import '../../../../core/preferences/table_preferences.dart';
import '../../../../shared/widgets/agency_identity_badge.dart';
import '../../../../shared/widgets/contact_reference_badge.dart';
import '../../domain/entities/contact.dart';
import '../../../agency/presentation/providers/agency_context_provider.dart';
import '../../../user/presentation/providers/profile_providers.dart';
import '../providers/contact_selection_provider.dart';
import 'contact_datasource.dart';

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

class ContactDataTableView extends ConsumerStatefulWidget {
  final List<Contact> contacts;
  final int? totalCount;
  final Function(Contact)? onContactTap;
  final Function(Set<String>)? onSelectionChanged;
  final Function(Contact)? onEdit;
  final Function(Contact)? onArchive;
  final bool isAppend;

  const ContactDataTableView({
    super.key,
    required this.contacts,
    this.totalCount,
    this.onContactTap,
    this.onSelectionChanged,
    this.onEdit,
    this.onArchive,
    this.isAppend = false,
  });

  @override
  ConsumerState<ContactDataTableView> createState() =>
      _ContactDataTableViewState();
}

class _ContactDataTableViewState extends ConsumerState<ContactDataTableView>
    with AutomaticKeepAliveClientMixin {
  ContactDataSource? _dataSource;
  Map<String, String> _agencyNamesById = const <String, String>{};
  Map<String, String> _agencyBrandColorsById = const <String, String>{};
  final DataGridController _dataGridController = DataGridController();
  final ScrollController _scrollController = ScrollController();
  final ScrollController _horizontalScrollController = ScrollController();
  bool _isInitialized = false;
  bool _showScrollToTop = false;

  // Filtres de colonnes
  final Map<String, dynamic> _columnFilters = <String, dynamic>{};

  // Valeurs uniques pour les filtres dropdown
  Set<String> _uniqueRoles = <String>{};
  Set<String> _uniqueAgencies = <String>{};
  double? _minHeatScore;
  double? _maxHeatScore;
  double? _minMatchScore;
  double? _maxMatchScore;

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
      'fullName': true,
      'roles': true,
      'relationStatus': false,
      'phone': true,
      'email': true,
      'agency': true,
      'heatScore': true,
      'matchScore': false,
      'lastInteractionDate': false,
      'source': false,
      'preferredContactMethod': false,
      'properties': false,
      'deals': false,
      'tagsCount': false,
      'trustScore': false,
      'createdAt': false,
      'updatedAt': false,
      'actions': true,
    };

    // Initialiser les métadonnées des colonnes
    _columnMetadata = {
      'fullName': ColumnMetadata(
        'Nom complet',
        200,
        Alignment.centerLeft,
        true,
      ),
      'email': ColumnMetadata('Email', 200, Alignment.centerLeft, true),
      'phone': ColumnMetadata('Téléphone', 140, Alignment.centerLeft, true),
      'roles': ColumnMetadata('Rôles', 180, Alignment.centerLeft, true),
      'relationStatus': ColumnMetadata(
        'Statut relation',
        150,
        Alignment.centerLeft,
        false,
      ),
      'source': ColumnMetadata('Source', 140, Alignment.centerLeft, false),
      'preferredContactMethod': ColumnMetadata(
        'Contact préféré',
        150,
        Alignment.centerLeft,
        false,
      ),
      'trustScore': ColumnMetadata(
        'Confiance',
        95,
        Alignment.centerRight,
        false,
      ),
      'lastInteractionDate': ColumnMetadata(
        'Dernière interaction',
        140,
        Alignment.centerLeft,
        false,
      ),
      'createdAt': ColumnMetadata('Créé le', 110, Alignment.centerLeft, false),
      'updatedAt': ColumnMetadata(
        'Modifié le',
        110,
        Alignment.centerLeft,
        false,
      ),
      'tagsCount': ColumnMetadata('Tags', 80, Alignment.centerRight, false),
      'properties': ColumnMetadata('Biens', 100, Alignment.centerRight, false),
      'deals': ColumnMetadata('Deals', 100, Alignment.centerRight, false),
      'heatScore': ColumnMetadata('Chaleur', 110, Alignment.centerRight, true),
      'matchScore': ColumnMetadata('Match', 110, Alignment.centerRight, true),
      'agency': ColumnMetadata('Agence', 150, Alignment.centerLeft, true),
      'actions': ColumnMetadata('Actions', 90, Alignment.center, false),
    };

    _columnOrder = [
      'fullName',
      'roles',
      'relationStatus',
      'phone',
      'email',
      'agency',
      'heatScore',
      'matchScore',
      'lastInteractionDate',
      'source',
      'preferredContactMethod',
      'tagsCount',
      'trustScore',
      'createdAt',
      'updatedAt',
      'properties',
      'deals',
      'actions',
    ];

    // Écouter le scroll pour afficher/masquer le bouton "Retour en haut"
    _scrollController.addListener(_onScroll);
    _horizontalScrollController.addListener(_onHorizontalScroll);
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      final showButton = _scrollController.offset > 500;
      if (showButton != _showScrollToTop) {
        setState(() {
          _showScrollToTop = showButton;
        });
      }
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

  void _onHorizontalScroll() {
    if (mounted) {
      setState(() {});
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

  Future<void> _loadTablePreferences() async {
    final userId = ref.read(currentUserProvider)?.id ?? 'anonymous';
    final agencyId = ref.read(currentAgencyProvider);
    final saved = await TablePreferencesStorage.load(
      scope: 'contacts',
      userId: userId,
      agencyId: agencyId,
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
    final agencyId = ref.read(currentAgencyProvider);
    await TablePreferencesStorage.save(
      scope: 'contacts',
      userId: userId,
      agencyId: agencyId,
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
    final agencyId = ref.read(currentAgencyProvider);
    await TablePreferencesStorage.clear(
      scope: 'contacts',
      userId: userId,
      agencyId: agencyId,
    );

    setState(() {
      _visibleColumns = {
        'fullName': true,
        'roles': true,
        'relationStatus': false,
        'phone': true,
        'email': true,
        'agency': true,
        'heatScore': true,
        'matchScore': false,
        'lastInteractionDate': false,
        'source': false,
        'preferredContactMethod': false,
        'properties': false,
        'deals': false,
        'tagsCount': false,
        'trustScore': false,
        'createdAt': false,
        'updatedAt': false,
        'actions': true,
      };

      _columnMetadata = {
        'fullName': ColumnMetadata(
          'Nom complet',
          200,
          Alignment.centerLeft,
          true,
        ),
        'email': ColumnMetadata('Email', 200, Alignment.centerLeft, true),
        'phone': ColumnMetadata('Téléphone', 140, Alignment.centerLeft, true),
        'roles': ColumnMetadata('Rôles', 180, Alignment.centerLeft, true),
        'relationStatus': ColumnMetadata(
          'Statut relation',
          150,
          Alignment.centerLeft,
          false,
        ),
        'source': ColumnMetadata('Source', 140, Alignment.centerLeft, false),
        'preferredContactMethod': ColumnMetadata(
          'Contact préféré',
          150,
          Alignment.centerLeft,
          false,
        ),
        'trustScore': ColumnMetadata(
          'Confiance',
          95,
          Alignment.centerRight,
          false,
        ),
        'lastInteractionDate': ColumnMetadata(
          'Dernière interaction',
          140,
          Alignment.centerLeft,
          false,
        ),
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
        'tagsCount': ColumnMetadata('Tags', 80, Alignment.centerRight, false),
        'properties': ColumnMetadata(
          'Biens',
          100,
          Alignment.centerRight,
          false,
        ),
        'deals': ColumnMetadata('Deals', 100, Alignment.centerRight, false),
        'heatScore': ColumnMetadata(
          'Chaleur',
          110,
          Alignment.centerRight,
          true,
        ),
        'matchScore': ColumnMetadata('Match', 110, Alignment.centerRight, true),
        'agency': ColumnMetadata('Agence', 150, Alignment.centerLeft, true),
        'actions': ColumnMetadata('Actions', 90, Alignment.center, false),
      };

      _columnOrder = [
        'fullName',
        'roles',
        'relationStatus',
        'phone',
        'email',
        'agency',
        'heatScore',
        'matchScore',
        'lastInteractionDate',
        'source',
        'preferredContactMethod',
        'tagsCount',
        'trustScore',
        'createdAt',
        'updatedAt',
        'properties',
        'deals',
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
      'fullName',
      'email',
      'phone',
      'roles',
      'relationStatus',
      'agency',
      'heatScore',
      'matchScore',
      'lastInteractionDate',
      'source',
      'preferredContactMethod',
      'properties',
      'deals',
      'tagsCount',
      'trustScore',
      'createdAt',
      'updatedAt',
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

  dynamic _extractSortableContactValue(Contact contact, String columnName) {
    switch (columnName) {
      case 'fullName':
        return contact.fullName;
      case 'email':
        return contact.email;
      case 'phone':
        return contact.phoneNumbers.isNotEmpty
            ? contact.phoneNumbers.first
            : '';
      case 'roles':
        return contact.roles.isNotEmpty
            ? contact.roles.first.toString().split('.').last
            : '';
      case 'relationStatus':
        return contact.relationStatus.toString().split('.').last;
      case 'agency':
        return _getAgencyLabel(contact.agencyId);
      case 'heatScore':
        return contact.heatScore;
      case 'matchScore':
        return contact.matchScore;
      case 'lastInteractionDate':
        return contact.lastInteractionDate;
      case 'source':
        return contact.source;
      case 'preferredContactMethod':
        return contact.preferredContactMethod;
      case 'properties':
        return contact.linkedPropertyIds.length;
      case 'deals':
        return contact.linkedDealIds.length;
      case 'tagsCount':
        return contact.tags.length;
      case 'trustScore':
        return contact.trustScore;
      case 'createdAt':
        return contact.createdAt;
      case 'updatedAt':
        return contact.updatedAt;
      default:
        return null;
    }
  }

  void _applySort(List<Contact> contacts) {
    final activeSortColumn = _sortColumn;
    if (activeSortColumn == null || !_isColumnSortable(activeSortColumn)) {
      return;
    }

    contacts.sort((a, b) {
      final result = _compareValues(
        _extractSortableContactValue(a, activeSortColumn),
        _extractSortableContactValue(b, activeSortColumn),
      );
      return _sortAscending ? result : -result;
    });
  }

  void _initializeDataSource() {
    final selectedContactIds = ref.read(contactSelectionProvider);

    // Extraire les valeurs uniques pour les filtres
    _extractUniqueValues();

    _dataSource = ContactDataSource(
      contacts: widget.contacts,
      onContactTap: widget.onContactTap,
      selectedContactIds: selectedContactIds,
      onSelectionChanged: (selection) {
        // Mettre à jour le provider Riverpod
        ref.read(contactSelectionProvider.notifier).clearSelection();
        for (String id in selection) {
          ref.read(contactSelectionProvider.notifier).toggleSelection(id);
        }

        widget.onSelectionChanged?.call(selection);
      },
      colorScheme: Theme.of(context).colorScheme,
      agencyNamesById: _agencyNamesById,
      agencyBrandColorsById: _agencyBrandColorsById,
      onEdit: widget.onEdit,
      onArchive: widget.onArchive,
    );

    // Appliquer les filtres initiaux si présents
    _applyFilters();
  }

  void _extractUniqueValues() {
    _uniqueRoles = widget.contacts
        .expand((c) => c.roles)
        .map((r) => r.toString().split('.').last)
        .toSet();

    _uniqueAgencies = widget.contacts
        .map((c) => c.agencyId)
        .where((a) => a.isNotEmpty)
        .toSet();

    final heatScores = widget.contacts
        .map((c) => c.heatScore)
        .where((s) => s != null)
        .cast<double>()
        .toList();

    if (heatScores.isNotEmpty) {
      _minHeatScore = heatScores.reduce((a, b) => a < b ? a : b);
      _maxHeatScore = heatScores.reduce((a, b) => a > b ? a : b);
    }

    final matchScores = widget.contacts
        .map((c) => c.matchScore)
        .where((s) => s != null)
        .cast<double>()
        .toList();

    if (matchScores.isNotEmpty) {
      _minMatchScore = matchScores.reduce((a, b) => a < b ? a : b);
      _maxMatchScore = matchScores.reduce((a, b) => a > b ? a : b);
    }
  }

  void _applyFilters() {
    if (_dataSource == null) return;

    List<Contact> filteredContacts = List.from(widget.contacts);

    // Filtre par nom complet (texte libre)
    if (_columnFilters['fullName'] != null &&
        _columnFilters['fullName'].isNotEmpty) {
      final searchText = _columnFilters['fullName'].toLowerCase();
      filteredContacts = filteredContacts.where((contact) {
        return contact.fullName.toLowerCase().contains(searchText);
      }).toList();
    }

    // Filtre par email (texte libre)
    if (_columnFilters['email'] != null && _columnFilters['email'].isNotEmpty) {
      final searchText = _columnFilters['email'].toLowerCase();
      filteredContacts = filteredContacts.where((contact) {
        return contact.email.toLowerCase().contains(searchText);
      }).toList();
    }

    // Filtre par téléphone (texte libre)
    if (_columnFilters['phone'] != null && _columnFilters['phone'].isNotEmpty) {
      final searchText = _columnFilters['phone'].toLowerCase();
      filteredContacts = filteredContacts.where((contact) {
        return contact.phoneNumbers.any(
          (phone) => phone.toLowerCase().contains(searchText),
        );
      }).toList();
    }

    // Filtre par rôles (multi-sélection)
    if (_columnFilters['roles'] != null &&
        (_columnFilters['roles'] as Set<String>).isNotEmpty) {
      final selectedRoles = _columnFilters['roles'] as Set<String>;
      filteredContacts = filteredContacts.where((contact) {
        return contact.roles.any(
          (r) => selectedRoles.contains(r.toString().split('.').last),
        );
      }).toList();
    }

    // Filtre par agence (multi-sélection)
    if (_columnFilters['agency'] != null &&
        (_columnFilters['agency'] as Set<String>).isNotEmpty) {
      final selectedAgencies = _columnFilters['agency'] as Set<String>;
      filteredContacts = filteredContacts.where((contact) {
        return selectedAgencies.contains(contact.agencyId);
      }).toList();
    }

    // Filtre par heat score (range)
    if (_columnFilters['heatScoreMin'] != null ||
        _columnFilters['heatScoreMax'] != null) {
      final minScore = _columnFilters['heatScoreMin'] as double?;
      final maxScore = _columnFilters['heatScoreMax'] as double?;

      filteredContacts = filteredContacts.where((contact) {
        if (contact.heatScore == null) return false;
        if (minScore != null && contact.heatScore! < minScore) return false;
        if (maxScore != null && contact.heatScore! > maxScore) return false;
        return true;
      }).toList();
    }

    // Filtre par match score (range)
    if (_columnFilters['matchScoreMin'] != null ||
        _columnFilters['matchScoreMax'] != null) {
      final minScore = _columnFilters['matchScoreMin'] as double?;
      final maxScore = _columnFilters['matchScoreMax'] as double?;

      filteredContacts = filteredContacts.where((contact) {
        if (contact.matchScore == null) return false;
        if (minScore != null && contact.matchScore! < minScore) return false;
        if (maxScore != null && contact.matchScore! > maxScore) return false;
        return true;
      }).toList();
    }

    _applySort(filteredContacts);

    // Recréer le datasource avec les contacts filtrés
    final selectedContactIds = ref.read(contactSelectionProvider);
    _dataSource = ContactDataSource(
      contacts: filteredContacts,
      onContactTap: widget.onContactTap,
      selectedContactIds: selectedContactIds,
      onSelectionChanged: (selection) {
        ref.read(contactSelectionProvider.notifier).clearSelection();
        for (String id in selection) {
          ref.read(contactSelectionProvider.notifier).toggleSelection(id);
        }
        widget.onSelectionChanged?.call(selection);
      },
      colorScheme: Theme.of(context).colorScheme,
      agencyNamesById: _agencyNamesById,
      agencyBrandColorsById: _agencyBrandColorsById,
      onEdit: widget.onEdit,
      onArchive: widget.onArchive,
    );
    setState(() {});
  }

  void _showColumnFilter(String columnName, String columnTitle) {
    switch (columnName) {
      case 'fullName':
      case 'email':
      case 'phone':
        _showTextFilter(columnName, columnTitle);
        break;
      case 'roles':
        _showMultiSelectFilter(
          columnName,
          columnTitle,
          _uniqueRoles,
          (role) => _getRoleLabel(role),
        );
        break;
      case 'agency':
        _showMultiSelectFilter(
          columnName,
          columnTitle,
          _uniqueAgencies,
          _getAgencyLabel,
        );
        break;
      case 'heatScore':
        _showScoreRangeFilter(
          'heatScore',
          'Chaleur',
          _minHeatScore,
          _maxHeatScore,
        );
        break;
      case 'matchScore':
        _showScoreRangeFilter(
          'matchScore',
          'Match',
          _minMatchScore,
          _maxMatchScore,
        );
        break;
    }
  }

  String _getRoleLabel(String role) {
    switch (role.toLowerCase()) {
      case 'owner':
        return 'Propriétaire';
      case 'buyer':
        return 'Acheteur';
      case 'seller':
        return 'Vendeur';
      case 'tenant':
        return 'Locataire';
      case 'investor':
        return 'Investisseur';
      case 'notary':
        return 'Notaire';
      case 'propertymanager':
      case 'property manager':
      case 'property_manager':
        return 'Syndic';
      case 'landlord':
        return 'Propriétaire';
      case 'agent':
        return 'Agent';
      default:
        return role;
    }
  }

  String _getAgencyLabel(String agencyId) {
    return _agencyNamesById[agencyId] ?? agencyId;
  }

  Color _getAgencyBrandColor(String agencyId) {
    final colorValue = _agencyBrandColorsById[agencyId] ?? '#3B82F6';
    try {
      final hex = colorValue.replaceAll('#', '');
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

  void _showScoreRangeFilter(
    String scoreType,
    String title,
    double? minScore,
    double? maxScore,
  ) {
    if (minScore == null || maxScore == null) return;

    final currentMinScore =
        _columnFilters['${scoreType}Min'] as double? ?? minScore;
    final currentMaxScore =
        _columnFilters['${scoreType}Max'] as double? ?? maxScore;
    final isDesktop = MediaQuery.of(context).size.width > 900;

    double minValue = currentMinScore;
    double maxValue = currentMaxScore;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Filtrer: $title'),
          content: SizedBox(
            width: isDesktop ? 400 : MediaQuery.of(context).size.width * 0.8,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fourchette: ${minValue.toStringAsFixed(0)} - ${maxValue.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Text('Minimum: ${minValue.toStringAsFixed(0)}'),
                Slider(
                  value: minValue,
                  min: minScore,
                  max: maxScore,
                  divisions: 100,
                  label: minValue.toStringAsFixed(0),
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
                Text('Maximum: ${maxValue.toStringAsFixed(0)}'),
                Slider(
                  value: maxValue,
                  min: minScore,
                  max: maxScore,
                  divisions: 100,
                  label: maxValue.toStringAsFixed(0),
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
            if (_columnFilters.containsKey('${scoreType}Min') ||
                _columnFilters.containsKey('${scoreType}Max'))
              TextButton(
                onPressed: () {
                  setState(() {
                    _columnFilters.remove('${scoreType}Min');
                    _columnFilters.remove('${scoreType}Max');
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
                  if (minValue == minScore && maxValue == maxScore) {
                    _columnFilters.remove('${scoreType}Min');
                    _columnFilters.remove('${scoreType}Max');
                  } else {
                    _columnFilters['${scoreType}Min'] = minValue;
                    _columnFilters['${scoreType}Max'] = maxValue;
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

  void _showColumnManager() {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    const lockedColumns = <String>{'fullName', 'actions'};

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
  void didUpdateWidget(ContactDataTableView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contacts != widget.contacts && _dataSource != null) {
      if (widget.isAppend && oldWidget.contacts.length < widget.contacts.length) {
        // Scroll infini : on ajoute uniquement les nouvelles lignes
        final newContacts = widget.contacts.sublist(oldWidget.contacts.length);
        _dataSource!.appendContacts(newContacts);
      } else {
        // Reset complet (filtre, agence, refresh)
        _extractUniqueValues();
        _applyFilters();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Important pour AutomaticKeepAliveClientMixin

    final agenciesAsync = ref.watch(userAgenciesProvider);
    agenciesAsync.whenData((agencies) {
      final latestAgencyNamesById = <String, String>{};
      final latestAgencyBrandColorsById = <String, String>{};

      for (final agency in agencies) {
        latestAgencyNamesById[agency.id] = agency.legalName;
        latestAgencyBrandColorsById[agency.id] = agency.brandColor;
      }

      _syncAgencyVisuals(latestAgencyNamesById, latestAgencyBrandColorsById);
    });

    if (_dataSource == null) {
      return const Center(child: CircularProgressIndicator());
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
                        final hasHorizontalOverflow =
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

                        final table = SizedBox(
                          width: hasHorizontalOverflow
                              ? minTableWidth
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
                            onColumnResizeUpdate:
                                (ColumnResizeUpdateDetails details) {
                                  if (details.column.columnName == 'actions') {
                                    return false;
                                  }

                                  setState(() {
                                    if (_columnMetadata.containsKey(
                                      details.column.columnName,
                                    )) {
                                      final oldMetadata =
                                          _columnMetadata[details
                                              .column
                                              .columnName]!;
                                      _columnMetadata[details
                                          .column
                                          .columnName] = ColumnMetadata(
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
                                if (index < widget.contacts.length) {
                                  final contact = widget.contacts[index];
                                  widget.onContactTap?.call(contact);
                                }
                              }
                            },
                            gridLinesVisibility: GridLinesVisibility.horizontal,
                            headerGridLinesVisibility:
                                GridLinesVisibility.horizontal,
                            selectionMode: SelectionMode.multiple,
                          ),
                        );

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
              if (_showScrollToTop)
                Positioned(
                  right: 24,
                  bottom: 24,
                  child: FloatingActionButton(
                    mini: true,
                    onPressed: _scrollToTop,
                    tooltip: 'Retour en haut',
                    child: const Icon(Icons.arrow_upward),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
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

  List<GridColumn> _buildColumns() {
    final scheme = Theme.of(context).colorScheme;
    final headerStyle = TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 13,
      color: scheme.onSurface,
    );

    // IMPORTANT: L'ordre DOIT correspondre à l'ordre des cellules dans le datasource!
    // Datasource order: selected, fullName, roles, relationStatus, phone, email, agency, heatScore, matchScore, lastInteractionDate, source, preferredContactMethod, tagsCount, trustScore, createdAt, updatedAt, properties, deals, actions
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
                  final allContacts = widget.contacts;
                  final allSelected =
                      allContacts.length ==
                      ref.read(contactSelectionProvider).length;

                  if (allSelected) {
                    ref
                        .read(contactSelectionProvider.notifier)
                        .clearSelection();
                  } else {
                    final allIds = allContacts.map((c) => c.id).toList();
                    ref
                        .read(contactSelectionProvider.notifier)
                        .selectAll(allIds);
                  }
                  setState(() {});
                },
                child: const Icon(Icons.done_all, size: 20),
              ),
            ),
          ),
        );
      } else if (_columnMetadata.containsKey(columnName)) {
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
      case 'fullName':
      case 'email':
      case 'phone':
        hasFilter =
            _columnFilters.containsKey(columnName) &&
            (_columnFilters[columnName] as String).isNotEmpty;
        break;
      case 'roles':
      case 'agency':
        hasFilter =
            _columnFilters.containsKey(columnName) &&
            (_columnFilters[columnName] as Set<String>).isNotEmpty;
        break;
      case 'heatScore':
        hasFilter =
            _columnFilters.containsKey('heatScoreMin') ||
            _columnFilters.containsKey('heatScoreMax');
        break;
      case 'matchScore':
        hasFilter =
            _columnFilters.containsKey('matchScoreMin') ||
            _columnFilters.containsKey('matchScoreMax');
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

    // Nom complet
    if (_columnFilters.containsKey('fullName') &&
        (_columnFilters['fullName'] as String).isNotEmpty) {
      descriptions.add('Nom: "${_columnFilters['fullName']}"');
    }

    // Email
    if (_columnFilters.containsKey('email') &&
        (_columnFilters['email'] as String).isNotEmpty) {
      descriptions.add('Email: "${_columnFilters['email']}"');
    }

    // Téléphone
    if (_columnFilters.containsKey('phone') &&
        (_columnFilters['phone'] as String).isNotEmpty) {
      descriptions.add('Tél: "${_columnFilters['phone']}"');
    }

    // Rôles
    if (_columnFilters.containsKey('roles') &&
        (_columnFilters['roles'] as Set<String>).isNotEmpty) {
      final roles = (_columnFilters['roles'] as Set<String>)
          .map((r) => _getRoleLabel(r))
          .join(', ');
      descriptions.add('Rôles: $roles');
    }

    // Agence
    if (_columnFilters.containsKey('agency') &&
        (_columnFilters['agency'] as Set<String>).isNotEmpty) {
      final agencies = (_columnFilters['agency'] as Set<String>)
          .map(_getAgencyLabel)
          .toList();
      if (agencies.length <= 3) {
        descriptions.add('Agence: ${agencies.join(', ')}');
      } else {
        descriptions.add(
          'Agence: ${agencies.take(2).join(', ')} +${agencies.length - 2}',
        );
      }
    }

    // Heat Score
    if (_columnFilters.containsKey('heatScoreMin') ||
        _columnFilters.containsKey('heatScoreMax')) {
      final minScore = _columnFilters['heatScoreMin'] as double?;
      final maxScore = _columnFilters['heatScoreMax'] as double?;

      if (minScore != null && maxScore != null) {
        descriptions.add(
          'Chaleur: ${minScore.toStringAsFixed(0)} - ${maxScore.toStringAsFixed(0)}',
        );
      } else if (minScore != null) {
        descriptions.add('Chaleur: ≥ ${minScore.toStringAsFixed(0)}');
      } else if (maxScore != null) {
        descriptions.add('Chaleur: ≤ ${maxScore.toStringAsFixed(0)}');
      }
    }

    // Match Score
    if (_columnFilters.containsKey('matchScoreMin') ||
        _columnFilters.containsKey('matchScoreMax')) {
      final minScore = _columnFilters['matchScoreMin'] as double?;
      final maxScore = _columnFilters['matchScoreMax'] as double?;

      if (minScore != null && maxScore != null) {
        descriptions.add(
          'Match: ${minScore.toStringAsFixed(0)} - ${maxScore.toStringAsFixed(0)}',
        );
      } else if (minScore != null) {
        descriptions.add('Match: ≥ ${minScore.toStringAsFixed(0)}');
      } else if (maxScore != null) {
        descriptions.add('Match: ≤ ${maxScore.toStringAsFixed(0)}');
      }
    }

    return descriptions.join(' • ');
  }

  Widget _buildToolbar() {
    final selectedCount = ref.watch(contactSelectionProvider).length;
    final scheme = Theme.of(context).colorScheme;
    final filterDescription = _getFilterDescription();
    final hasActiveFilters = filterDescription.isNotEmpty;

    // Calculer le nombre total de contacts
    final totalContacts = widget.totalCount ?? widget.contacts.length;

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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$totalContacts contacts',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                  fontSize: 16,
                ),
              ),
            ],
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
                    InkWell(
                      onTap: () {
                        setState(() {
                          _columnFilters.clear();
                        });
                        _applyFilters();
                      },
                      child: Icon(
                        Icons.close,
                        size: 14,
                        color: scheme.onPrimaryContainer,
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
    final selectedContactIds = ref.watch(contactSelectionProvider);
    final contacts = widget.contacts;

    return Column(
      children: [
        _buildMobileToolbar(),
        Expanded(
          child: Stack(
            children: [
              ListView.builder(
                controller: _scrollController,
                itemCount: contacts.length + 1,
                itemExtent: null,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildMobileHeader(selectedContactIds, contacts);
                  }
                  final contact = contacts[index - 1];
                  final isSelected = selectedContactIds.contains(contact.id);
                  return _buildMobileContactCard(contact, isSelected);
                },
              ),
              // Bouton "Retour en haut"
              if (_showScrollToTop)
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: FloatingActionButton(
                    mini: true,
                    onPressed: _scrollToTop,
                    tooltip: 'Retour en haut',
                    child: const Icon(Icons.arrow_upward),
                  ),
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

    final totalContacts = widget.totalCount ?? widget.contacts.length;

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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$totalContacts contacts',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                ],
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
                _buildMobileFilterChip('Nom', 'fullName'),
                const SizedBox(width: 8),
                _buildMobileFilterChip('Email', 'email'),
                const SizedBox(width: 8),
                _buildMobileFilterChip('Téléphone', 'phone'),
                const SizedBox(width: 8),
                _buildMobileFilterChip('Rôles', 'roles'),
                const SizedBox(width: 8),
                _buildMobileFilterChip('Chaleur', 'heatScore'),
                const SizedBox(width: 8),
                _buildMobileFilterChip('Match', 'matchScore'),
                const SizedBox(width: 8),
                _buildMobileFilterChip('Agence', 'agency'),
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
      case 'fullName':
      case 'email':
      case 'phone':
        hasFilter =
            _columnFilters.containsKey(columnName) &&
            (_columnFilters[columnName] as String).isNotEmpty;
        break;
      case 'roles':
      case 'agency':
        hasFilter =
            _columnFilters.containsKey(columnName) &&
            (_columnFilters[columnName] as Set<String>).isNotEmpty;
        break;
      case 'heatScore':
        hasFilter =
            _columnFilters.containsKey('heatScoreMin') ||
            _columnFilters.containsKey('heatScoreMax');
        break;
      case 'matchScore':
        hasFilter =
            _columnFilters.containsKey('matchScoreMin') ||
            _columnFilters.containsKey('matchScoreMax');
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
    Set<String> selectedContactIds,
    List<Contact> contacts,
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
              if (selectedContactIds.length == contacts.length) {
                ref.read(contactSelectionProvider.notifier).clearSelection();
              } else {
                final allIds = contacts.map((c) => c.id).toList();
                ref.read(contactSelectionProvider.notifier).selectAll(allIds);
              }
              setState(() {});
            },
            child: Icon(
              selectedContactIds.length == contacts.length
                  ? Icons.done_all
                  : Icons.select_all,
              color: scheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${widget.totalCount ?? contacts.length} contacts',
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

  Widget _buildMobileContactCard(Contact contact, bool isSelected) {
    final scheme = Theme.of(context).colorScheme;
    final agencyLabel = _getAgencyLabel(contact.agencyId);
    final agencyColor = _getAgencyBrandColor(contact.agencyId);
    return RepaintBoundary(
      child: InkWell(
        onTap: () => widget.onContactTap?.call(contact),
        onLongPress: () => ref
            .read(contactSelectionProvider.notifier)
            .toggleSelection(contact.id),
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
                    .read(contactSelectionProvider.notifier)
                    .toggleSelection(contact.id),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.fullName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (contact.contactCode != null &&
                        contact.contactCode!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      ContactReferenceBadge(
                        reference: contact.contactCode!,
                        compact: true,
                      ),
                    ],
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
                    const SizedBox(height: 4),
                    Text(
                      contact.email,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (contact.phoneNumbers.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        contact.phoneNumbers.first,
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (contact.roles.isNotEmpty)
                          Expanded(
                            child: Text(
                              contact.roles
                                  .map(
                                    (r) => _getRoleLabel(
                                      r.toString().split('.').last,
                                    ),
                                  )
                                  .join(', '),
                              style: TextStyle(
                                fontSize: 11,
                                color: scheme.primary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        if (contact.heatScore != null) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.local_fire_department,
                            size: 14,
                            color: _getHeatScoreColor(contact.heatScore!),
                          ),
                          Text(
                            ' ${contact.heatScore!.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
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

  Color _getHeatScoreColor(double score) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (score >= 80) return isDark ? const Color(0xFFF87171) : Colors.red;
    if (score >= 60) return isDark ? const Color(0xFFFBBF24) : Colors.orange;
    if (score >= 40) return isDark ? const Color(0xFFFDE047) : Colors.yellow;
    return isDark ? const Color(0xFF60A5FA) : Colors.blue;
  }

  @override
  void dispose() {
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
