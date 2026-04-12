import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../../domain/entities/address.dart';
import '../pages/agency_edit_page.dart' show AgencyEditLoader;
import '../pages/agency_users_page.dart';
import '../pages/agency_social_config_page.dart';

class AgencyDataTableView extends StatefulWidget {
  final List<Agency> agencies;
  final String? selectedAgencyId;
  final ValueChanged<Agency>? onAgencyTap;

  const AgencyDataTableView({
    super.key,
    required this.agencies,
    this.selectedAgencyId,
    this.onAgencyTap,
  });

  @override
  State<AgencyDataTableView> createState() => _AgencyDataTableViewState();
}

class _AgencyDataTableViewState extends State<AgencyDataTableView> {
  late final DataGridController _dataGridController;
  late final ScrollController _horizontalScrollController;
  late AgencyDataSource _dataSource;
  bool _isDataSourceInitialized = false;
  Map<String, String> _columnFilters = {};
  List<Agency> _filteredAgencies = const [];

  static const Map<String, double> _columnWidths = {
    'agency': 260,
    'code': 90,
    'city': 140,
    'manager': 170,
    'phone': 140,
    'email': 210,
    'staff': 90,
    'actions': 130,
  };

  @override
  void initState() {
    super.initState();
    _dataGridController = DataGridController();
    _horizontalScrollController = ScrollController()
      ..addListener(_onHorizontalScroll);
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isDataSourceInitialized) {
      _refreshDataSource();
      _isDataSourceInitialized = true;
    }
  }

  @override
  void didUpdateWidget(covariant AgencyDataTableView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.agencies != widget.agencies ||
        oldWidget.selectedAgencyId != widget.selectedAgencyId) {
      _refreshDataSource();
    }
  }

  AgencyDataSource _buildDataSource() {
    return AgencyDataSource(
      agencies: _filteredAgencies,
      selectedAgencyId: widget.selectedAgencyId,
      colorScheme: Theme.of(context).colorScheme,
      onEdit: (agency) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AgencyEditLoader(agencyId: agency.id),
          fullscreenDialog: true,
        ),
      ),
      onUsers: (agency) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AgencyUsersPage(
            agencyId: agency.id,
            agencyName: agency.legalName,
          ),
          fullscreenDialog: true,
        ),
      ),
      onSocial: (agency) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AgencySocialConfigPage(
            agencyId: agency.id,
            agencyName: agency.legalName,
          ),
          fullscreenDialog: true,
        ),
      ),
    );
  }

  void _applyFilters() {
    _filteredAgencies = widget.agencies.where((agency) {
      final agencyFilter = _columnFilters['agency']?.trim().toLowerCase();
      if (agencyFilter != null &&
          agencyFilter.isNotEmpty &&
          !agency.legalName.toLowerCase().contains(agencyFilter)) {
        return false;
      }

      final codeFilter = _columnFilters['code']?.trim().toLowerCase();
      if (codeFilter != null &&
          codeFilter.isNotEmpty &&
          !agency.code.toLowerCase().contains(codeFilter)) {
        return false;
      }

      final cityFilter = _columnFilters['city']?.trim().toLowerCase();
      final city = (agency.address.city ?? '').toLowerCase();
      if (cityFilter != null &&
          cityFilter.isNotEmpty &&
          !city.contains(cityFilter)) {
        return false;
      }

      final managerFilter = _columnFilters['manager']?.trim().toLowerCase();
      final manager =
          (agency.managerName ?? AgencyDataSource._buildAdminName(agency))
              .toLowerCase();
      if (managerFilter != null &&
          managerFilter.isNotEmpty &&
          !manager.contains(managerFilter)) {
        return false;
      }

      final phoneFilter = _columnFilters['phone']?.trim().toLowerCase();
      if (phoneFilter != null &&
          phoneFilter.isNotEmpty &&
          !agency.phone.toLowerCase().contains(phoneFilter)) {
        return false;
      }

      final emailFilter = _columnFilters['email']?.trim().toLowerCase();
      if (emailFilter != null &&
          emailFilter.isNotEmpty &&
          !agency.email.toLowerCase().contains(emailFilter)) {
        return false;
      }

      final staffFilter = _columnFilters['staff']?.trim();
      if (staffFilter != null &&
          staffFilter.isNotEmpty &&
          !(agency.staffSize ?? 0).toString().contains(staffFilter)) {
        return false;
      }

      return true;
    }).toList();
  }

  void _refreshDataSource() {
    _applyFilters();
    _dataSource = _buildDataSource();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isMobile = MediaQuery.of(context).size.width < 900;

    if (isMobile) {
      return _buildMobileList(theme);
    }

    return _buildDesktopGrid(theme);
  }

  Widget _buildDesktopGrid(ThemeData theme) {
    final totalColumnsWidth =
        _columnWidths.values.fold<double>(0, (sum, w) => sum + w) + 16;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            _buildToolbar(theme),
            Expanded(
              child: ScrollConfiguration(
                behavior: const MaterialScrollBehavior().copyWith(
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.stylus,
                    PointerDeviceKind.trackpad,
                  },
                ),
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

                      if (!shouldUseHorizontal) {
                        return;
                      }

                      final horizontalDelta = dx.abs() > 0.1 ? dx : dy;
                      final adjustedHorizontalDelta = horizontalDelta * 0.5;
                      final targetOffset =
                          (_horizontalScrollController.offset +
                                  adjustedHorizontalDelta)
                              .clamp(
                                0.0,
                                _horizontalScrollController
                                    .position
                                    .maxScrollExtent,
                              );

                      _horizontalScrollController.animateTo(
                        targetOffset,
                        duration: const Duration(milliseconds: 100),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final hasHorizontalOverflow =
                          totalColumnsWidth > constraints.maxWidth;
                      final horizontalOffset =
                          _horizontalScrollController.hasClients
                          ? _horizontalScrollController.offset
                          : 0.0;
                      final maxHorizontalOffset =
                          _horizontalScrollController.hasClients
                          ? _horizontalScrollController.position.maxScrollExtent
                          : 0.0;
                      final showLeftScrollHint =
                          hasHorizontalOverflow && horizontalOffset > 8;
                      final showRightScrollHint =
                          hasHorizontalOverflow &&
                          horizontalOffset < maxHorizontalOffset - 8;

                      final grid = SizedBox(
                        width: hasHorizontalOverflow
                            ? totalColumnsWidth
                            : constraints.maxWidth,
                        child: SfDataGrid(
                          source: _dataSource,
                          controller: _dataGridController,
                          allowSorting: false,
                          highlightRowOnHover: true,
                          gridLinesVisibility: GridLinesVisibility.horizontal,
                          headerGridLinesVisibility:
                              GridLinesVisibility.horizontal,
                          columnWidthMode: ColumnWidthMode.none,
                          rowHeight: 72,
                          headerRowHeight: 48,
                          selectionMode: SelectionMode.single,
                          navigationMode: GridNavigationMode.row,
                          onCellTap: (details) {
                            if (details.rowColumnIndex.rowIndex <= 0) {
                              return;
                            }

                            final agencyIndex =
                                details.rowColumnIndex.rowIndex - 1;
                            if (agencyIndex >= 0 &&
                                agencyIndex < _filteredAgencies.length) {
                              widget.onAgencyTap?.call(
                                _filteredAgencies[agencyIndex],
                              );
                            }
                          },
                          columns: [
                            GridColumn(
                              columnName: 'agency',
                              width: _columnWidths['agency']!,
                              label: _buildHeaderCell(
                                context,
                                'Agence',
                                'agency',
                              ),
                            ),
                            GridColumn(
                              columnName: 'code',
                              width: _columnWidths['code']!,
                              label: _buildHeaderCell(context, 'Code', 'code'),
                            ),
                            GridColumn(
                              columnName: 'city',
                              width: _columnWidths['city']!,
                              label: _buildHeaderCell(context, 'Ville', 'city'),
                            ),
                            GridColumn(
                              columnName: 'manager',
                              width: _columnWidths['manager']!,
                              label: _buildHeaderCell(
                                context,
                                'Responsable',
                                'manager',
                              ),
                            ),
                            GridColumn(
                              columnName: 'phone',
                              width: _columnWidths['phone']!,
                              label: _buildHeaderCell(
                                context,
                                'Téléphone',
                                'phone',
                              ),
                            ),
                            GridColumn(
                              columnName: 'email',
                              width: _columnWidths['email']!,
                              label: _buildHeaderCell(
                                context,
                                'Email',
                                'email',
                              ),
                            ),
                            GridColumn(
                              columnName: 'staff',
                              width: _columnWidths['staff']!,
                              label: _buildHeaderCell(
                                context,
                                'Utilisateurs',
                                'staff',
                              ),
                            ),
                            GridColumn(
                              columnName: 'actions',
                              width: _columnWidths['actions']!,
                              allowSorting: false,
                              label: Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                color: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                                child: Text(
                                  'Actions',
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.onSurface,
                                      ),
                                ),
                              ),
                            ),
                          ],
                          footerFrozenRowsCount: 0,
                          frozenColumnsCount: 0,
                          tableSummaryRows: const [],
                          shrinkWrapRows: false,
                          shrinkWrapColumns: false,
                          verticalScrollPhysics: const BouncingScrollPhysics(),
                          horizontalScrollPhysics:
                              const BouncingScrollPhysics(),
                        ),
                      );

                      if (!hasHorizontalOverflow) {
                        return grid;
                      }

                      return Stack(
                        children: [
                          SingleChildScrollView(
                            controller: _horizontalScrollController,
                            scrollDirection: Axis.horizontal,
                            child: grid,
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
                                          Theme.of(context).colorScheme.surface
                                              .withValues(alpha: 0.92),
                                          Theme.of(context).colorScheme.surface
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
                                          Theme.of(context).colorScheme.surface
                                              .withValues(alpha: 0.0),
                                          Theme.of(context).colorScheme.surface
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
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _dataGridController.dispose();
    _horizontalScrollController.dispose();
    super.dispose();
  }

  Widget _buildToolbar(ThemeData theme) {
    final scheme = theme.colorScheme;
    final hasActiveFilters = _columnFilters.isNotEmpty;
    final filterDescription = _columnFilters.entries
        .map((entry) => '${entry.key}: ${entry.value}')
        .join(' • ');
    Agency? selectedAgency;
    if (widget.selectedAgencyId != null) {
      for (final agency in widget.agencies) {
        if (agency.id == widget.selectedAgencyId) {
          selectedAgency = agency;
          break;
        }
      }
    }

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
            '${_filteredAgencies.length} ${_filteredAgencies.length > 1 ? 'agences' : 'agence'}',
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
                  color: scheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.18),
                  ),
                ),
                child: Text(
                  filterDescription,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _columnFilters = {};
                  _refreshDataSource();
                });
              },
              icon: const Icon(Icons.filter_alt_off_outlined, size: 20),
              tooltip: 'Réinitialiser les filtres',
            ),
          ],
          if (selectedAgency != null) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.18),
                  ),
                ),
                child: Text(
                  'Sélection: ${selectedAgency.legalName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMobileList(ThemeData theme) {
    final scheme = theme.colorScheme;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      itemCount: _filteredAgencies.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final narrow = MediaQuery.of(context).size.width < 370;
        final agency = _filteredAgencies[index];
        final isSelected = agency.id == widget.selectedAgencyId;
        final brandColor = _parseBrandColor(agency.brandColor, scheme);
        final managerName = agency.managerName;
        final manager = managerName != null && managerName.trim().isNotEmpty
            ? managerName.trim()
            : AgencyDataSource._buildAdminName(agency);
        final agencyCity = agency.address.city;
        final city = agencyCity != null && agencyCity.trim().isNotEmpty
            ? agencyCity.trim()
            : 'Ville non renseignée';

        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => widget.onAgencyTap?.call(agency),
            child: Ink(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? scheme.primaryContainer.withValues(alpha: 0.35)
                    : scheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? scheme.primary : scheme.outlineVariant,
                  width: isSelected ? 1.4 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: brandColor,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      agency.legalName.isNotEmpty
                          ? agency.legalName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (narrow)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                agency.legalName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  agency.code.isEmpty ? '-' : agency.code,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  agency.legalName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  agency.code.isEmpty ? '-' : agency.code,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 6),
                        Text(
                          city,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          manager,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          agency.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          agency.phone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${agency.staffSize ?? 0}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSecondaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildMobileActionButton(
                            context,
                            Icons.edit_outlined,
                            'Modifier',
                            scheme.primary,
                            () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    AgencyEditLoader(agencyId: agency.id),
                                fullscreenDialog: true,
                              ),
                            ),
                          ),
                          _buildMobileActionButton(
                            context,
                            Icons.people_outline,
                            'Utilisateurs',
                            scheme.secondary,
                            () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => AgencyUsersPage(
                                  agencyId: agency.id,
                                  agencyName: agency.legalName,
                                ),
                                fullscreenDialog: true,
                              ),
                            ),
                          ),
                          _buildMobileActionButton(
                            context,
                            Icons.share_outlined,
                            'Réseaux sociaux',
                            scheme.tertiary,
                            () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => AgencySocialConfigPage(
                                  agencyId: agency.id,
                                  agencyName: agency.legalName,
                                ),
                                fullscreenDialog: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMobileActionButton(
    BuildContext context,
    IconData icon,
    String tooltip,
    Color color,
    VoidCallback onTap,
  ) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }

  Widget _buildHeaderCell(
    BuildContext context,
    String label,
    String columnName,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
      fontSize: 13,
      color: scheme.onSurface,
    );
    final filterValue = _columnFilters[columnName];
    final hasFilter = filterValue != null && filterValue.trim().isNotEmpty;

    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      color: scheme.surfaceContainerHighest,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: Text(label, style: style, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: () => _showColumnFilter(columnName, label),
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

  void _showColumnFilter(String columnName, String title) {
    final controller = TextEditingController(
      text: _columnFilters[columnName] ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Filtrer: $title'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Valeur',
            hintText: 'Saisir un filtre',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _columnFilters.remove(columnName);
                _refreshDataSource();
              });
              Navigator.pop(context);
            },
            child: const Text('Effacer'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                final value = controller.text.trim();
                if (value.isEmpty) {
                  _columnFilters.remove(columnName);
                } else {
                  _columnFilters[columnName] = value;
                }
                _refreshDataSource();
              });
              Navigator.pop(context);
            },
            child: const Text('Appliquer'),
          ),
        ],
      ),
    );
  }

  Color _parseBrandColor(String value, ColorScheme colorScheme) {
    try {
      final sanitized = value.replaceAll('#', '');
      return Color(int.parse('FF$sanitized', radix: 16));
    } catch (_) {
      return colorScheme.primary;
    }
  }
}

class AgencyDataSource extends DataGridSource {
  final List<Agency> agencies;
  final String? selectedAgencyId;
  final ColorScheme colorScheme;
  final ValueChanged<Agency> onEdit;
  final ValueChanged<Agency> onUsers;
  final ValueChanged<Agency> onSocial;

  late final List<DataGridRow> _rows;

  AgencyDataSource({
    required this.agencies,
    required this.selectedAgencyId,
    required this.colorScheme,
    required this.onEdit,
    required this.onUsers,
    required this.onSocial,
  }) {
    _rows = agencies.map((agency) {
      return DataGridRow(
        cells: [
          DataGridCell<Agency>(columnName: 'agency', value: agency),
          DataGridCell<String>(columnName: 'code', value: agency.code),
          DataGridCell<String>(
            columnName: 'city',
            value: agency.address.city ?? '-',
          ),
          DataGridCell<String>(
            columnName: 'manager',
            value: agency.managerName ?? _buildAdminName(agency),
          ),
          DataGridCell<String>(columnName: 'phone', value: agency.phone),
          DataGridCell<String>(columnName: 'email', value: agency.email),
          DataGridCell<int>(columnName: 'staff', value: agency.staffSize ?? 0),
          DataGridCell<Agency>(columnName: 'actions', value: agency),
        ],
      );
    }).toList();
  }

  static String _buildAdminName(Agency agency) {
    final firstName = agency.adminFirstName?.trim() ?? '';
    final lastName = agency.adminLastName?.trim() ?? '';
    final fullName = '$firstName $lastName'.trim();
    return fullName.isEmpty ? '-' : fullName;
  }

  @override
  List<DataGridRow> get rows => _rows;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    final agency =
        row.getCells().firstWhere((cell) => cell.columnName == 'agency').value
            as Agency;
    final isSelected = agency.id == selectedAgencyId;

    return DataGridRowAdapter(
      color: isSelected
          ? colorScheme.primary.withValues(alpha: 0.08)
          : colorScheme.surface,
      cells: row.getCells().map((cell) {
        switch (cell.columnName) {
          case 'agency':
            return _buildAgencyCell(agency, isSelected);
          case 'code':
            return _buildCodeCell(cell.value as String);
          case 'staff':
            return _buildTextCell(
              '${cell.value}',
              alignment: Alignment.centerRight,
              emphasized: true,
            );
          case 'actions':
            return _buildActionsCell(cell.value as Agency);
          default:
            return _buildTextCell(cell.value?.toString() ?? '-');
        }
      }).toList(),
    );
  }

  Widget _buildAgencyCell(Agency agency, bool isSelected) {
    final brandColor = _parseBrandColor(agency.brandColor);

    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: brandColor,
            ),
            child: Center(
              child: Text(
                agency.legalName.isNotEmpty
                    ? agency.legalName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  agency.legalName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ((agency.address.postalCode ?? '').isNotEmpty)
                      ? '${agency.address.postalCode} ${agency.address.city ?? ''}'
                            .trim()
                      : (agency.address.city ?? 'Ville non renseignée'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (isSelected)
            Icon(
              Icons.visibility_outlined,
              size: 18,
              color: colorScheme.primary,
            ),
        ],
      ),
    );
  }

  Widget _buildCodeCell(String code) {
    final display = code.isEmpty ? '-' : code;

    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          display,
          style: TextStyle(
            color: colorScheme.primary,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildActionsCell(Agency agency) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          _ActionIconButton(
            icon: Icons.edit_outlined,
            tooltip: 'Modifier',
            color: colorScheme.primary,
            onTap: () => onEdit(agency),
          ),
          _ActionIconButton(
            icon: Icons.people_outline,
            tooltip: 'Utilisateurs',
            color: colorScheme.secondary,
            onTap: () => onUsers(agency),
          ),
          _ActionIconButton(
            icon: Icons.share_outlined,
            tooltip: 'Réseaux sociaux',
            color: colorScheme.tertiary,
            onTap: () => onSocial(agency),
          ),
        ],
      ),
    );
  }

  Widget _buildTextCell(
    String value, {
    Alignment alignment = Alignment.centerLeft,
    bool emphasized = false,
  }) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        value.isEmpty ? '-' : value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: emphasized
              ? colorScheme.onSurface
              : colorScheme.onSurfaceVariant,
          fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }

  Color _parseBrandColor(String value) {
    try {
      final sanitized = value.replaceAll('#', '');
      return Color(int.parse('FF$sanitized', radix: 16));
    } catch (_) {
      return colorScheme.primary;
    }
  }
}

/// Petit bouton icône pour la colonne actions (StatefulWidget pour le hover)
class _ActionIconButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  const _ActionIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  @override
  State<_ActionIconButton> createState() => _ActionIconButtonState();
}

class _ActionIconButtonState extends State<_ActionIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 32,
            height: 32,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: _hovered
                  ? widget.color.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(widget.icon, size: 18, color: widget.color),
          ),
        ),
      ),
    );
  }
}
