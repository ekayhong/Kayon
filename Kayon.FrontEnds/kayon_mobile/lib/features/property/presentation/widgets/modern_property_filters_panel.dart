import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/property.dart';
import '../providers/property_table_settings_provider.dart';

class ModernPropertyFiltersPanel extends ConsumerStatefulWidget {
  final Set<TransactionType> selectedTransactions;
  final Set<String> selectedPropertyTypes;
  final VoidCallback onTransactionToggle;
  final Function(TransactionType) onTransactionTypeToggle;
  final Function(String) onPropertyTypeToggle;
  final VoidCallback onClearAll;
  final VoidCallback onShowAdvancedFilters;
  final ValueChanged<bool>? onExpandedChanged;
  final PropertyTableFilters advancedFilters;

  const ModernPropertyFiltersPanel({
    super.key,
    required this.selectedTransactions,
    required this.selectedPropertyTypes,
    required this.onTransactionToggle,
    required this.onTransactionTypeToggle,
    required this.onPropertyTypeToggle,
    required this.onClearAll,
    required this.onShowAdvancedFilters,
    this.onExpandedChanged,
    required this.advancedFilters,
  });

  @override
  ConsumerState<ModernPropertyFiltersPanel> createState() =>
      _ModernPropertyFiltersPanelState();
}

class _ModernPropertyFiltersPanelState
    extends ConsumerState<ModernPropertyFiltersPanel>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = true;
  late AnimationController _animationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    if (_isExpanded) _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });

    widget.onExpandedChanged?.call(_isExpanded);
  }

  void _collapseIfExpanded() {
    if (_isExpanded) {
      _toggleExpanded();
    }
  }

  int get _activeFiltersCount {
    int count = 0;
    if (widget.selectedTransactions.isNotEmpty) {
      count += widget.selectedTransactions.length;
    }
    if (widget.selectedPropertyTypes.isNotEmpty) {
      count += widget.selectedPropertyTypes.length;
    }
    if (widget.advancedFilters.hasActiveFilters) {
      if (widget.advancedFilters.status != null) count++;
      if (widget.advancedFilters.city != null) count++;
      if (widget.advancedFilters.minPrice != null ||
          widget.advancedFilters.maxPrice != null) {
        count++;
      }
      if (widget.advancedFilters.minRooms != null) count++;
      if (widget.advancedFilters.minBedrooms != null) count++;
      if (widget.advancedFilters.minArea != null) count++;
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasActiveFilters = _activeFiltersCount > 0;

    return TapRegion(
      onTapOutside: (_) => _collapseIfExpanded(),
      child: Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: hasActiveFilters
                ? colorScheme.primary.withValues(alpha: 0.3)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            // Header avec toggle et badge
            InkWell(
              onTap: _toggleExpanded,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: hasActiveFilters
                      ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                      : colorScheme.surfaceContainerHighest.withValues(
                          alpha: 0.3,
                        ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 560;

                    final titleRow = Row(
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          color: hasActiveFilters
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Filtres',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: hasActiveFilters
                                  ? colorScheme.primary
                                  : colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (hasActiveFilters) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$_activeFiltersCount',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: 6),
                        RotationTransition(
                          turns: _rotationAnimation,
                          child: Icon(
                            Icons.expand_more,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    );

                    if (isCompact && hasActiveFilters) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          titleRow,
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: widget.onClearAll,
                              icon: const Icon(Icons.clear_all, size: 16),
                              label: const Text('Effacer tout'),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: titleRow),
                        if (!isCompact && hasActiveFilters)
                          TextButton.icon(
                            onPressed: widget.onClearAll,
                            icon: const Icon(Icons.clear_all, size: 16),
                            label: const Text('Effacer tout'),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
            // Contenu expandable
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: _isExpanded
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTransactionSection(theme),
                          const SizedBox(height: 20),
                          _buildPropertyTypeSection(theme),
                          const SizedBox(height: 16),
                          _buildAdvancedFiltersButton(theme),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionSection(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.real_estate_agent_outlined,
              size: 18,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'Type de transaction',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildHorizontalChipStrip(
          theme,
          children: [
            _TransactionFilterChip(
              label: 'Tous',
              icon: Icons.select_all,
              isSelected: widget.selectedTransactions.isEmpty,
              onTap: widget.onTransactionToggle,
            ),
            _TransactionFilterChip(
              label: 'Vente',
              icon: Icons.sell_outlined,
              isSelected: widget.selectedTransactions.contains(
                TransactionType.sale,
              ),
              onTap: () => widget.onTransactionTypeToggle(TransactionType.sale),
            ),
            _TransactionFilterChip(
              label: 'Location',
              icon: Icons.key_outlined,
              isSelected: widget.selectedTransactions.contains(
                TransactionType.rental,
              ),
              onTap: () =>
                  widget.onTransactionTypeToggle(TransactionType.rental),
            ),
            _TransactionFilterChip(
              label: 'Viager',
              icon: Icons.elderly_outlined,
              isSelected: widget.selectedTransactions.contains(
                TransactionType.lifeAnnuity,
              ),
              onTap: () =>
                  widget.onTransactionTypeToggle(TransactionType.lifeAnnuity),
            ),
            _TransactionFilterChip(
              label: 'Nue-propriété',
              icon: Icons.domain_outlined,
              isSelected: widget.selectedTransactions.contains(
                TransactionType.bareOwnership,
              ),
              onTap: () =>
                  widget.onTransactionTypeToggle(TransactionType.bareOwnership),
            ),
            _TransactionFilterChip(
              label: 'Usufruit',
              icon: Icons.account_balance_wallet_outlined,
              isSelected: widget.selectedTransactions.contains(
                TransactionType.usufructSale,
              ),
              onTap: () =>
                  widget.onTransactionTypeToggle(TransactionType.usufructSale),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPropertyTypeSection(ThemeData theme) {
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.home_work_outlined,
              size: 18,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'Type de bien',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildHorizontalChipStrip(
          theme,
          children: [
            _PropertyTypeFilterChip(
              label: 'Maison',
              icon: Icons.house_outlined,
              isSelected: widget.selectedPropertyTypes.contains('house'),
              onTap: () => widget.onPropertyTypeToggle('house'),
            ),
            _PropertyTypeFilterChip(
              label: 'Appartement',
              icon: Icons.apartment_outlined,
              isSelected: widget.selectedPropertyTypes.contains('apartment'),
              onTap: () => widget.onPropertyTypeToggle('apartment'),
            ),
            _PropertyTypeFilterChip(
              label: 'Terrain',
              icon: Icons.landscape_outlined,
              isSelected: widget.selectedPropertyTypes.contains('land'),
              onTap: () => widget.onPropertyTypeToggle('land'),
            ),
            _PropertyTypeFilterChip(
              label: 'Local',
              icon: Icons.store_outlined,
              isSelected: widget.selectedPropertyTypes.contains('commercial'),
              onTap: () => widget.onPropertyTypeToggle('commercial'),
            ),
            _PropertyTypeFilterChip(
              label: 'Parking',
              icon: Icons.local_parking_outlined,
              isSelected: widget.selectedPropertyTypes.contains('parking'),
              onTap: () => widget.onPropertyTypeToggle('parking'),
            ),
            _PropertyTypeFilterChip(
              label: 'Immeuble',
              icon: Icons.business_outlined,
              isSelected: widget.selectedPropertyTypes.contains('building'),
              onTap: () => widget.onPropertyTypeToggle('building'),
            ),
            _PropertyTypeFilterChip(
              label: 'Bureau',
              icon: Icons.meeting_room_outlined,
              isSelected: widget.selectedPropertyTypes.contains('office'),
              onTap: () => widget.onPropertyTypeToggle('office'),
            ),
            _PropertyTypeFilterChip(
              label: 'Autre',
              icon: Icons.more_horiz,
              isSelected: widget.selectedPropertyTypes.contains('other'),
              onTap: () => widget.onPropertyTypeToggle('other'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHorizontalChipStrip(
    ThemeData theme, {
    required List<Widget> children,
  }) {
    return _HorizontalChipStripWithIndicators(children: children);
  }

  Widget _buildAdvancedFiltersButton(ThemeData theme) {
    final hasAdvancedFilters = widget.advancedFilters.hasActiveFilters;

    return OutlinedButton.icon(
      onPressed: widget.onShowAdvancedFilters,
      icon: Icon(
        hasAdvancedFilters ? Icons.filter_alt : Icons.filter_alt_outlined,
        size: 18,
      ),
      label: Text(
        hasAdvancedFilters ? 'Filtres avancés (actifs)' : 'Plus de filtres',
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: hasAdvancedFilters
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurfaceVariant,
        side: BorderSide(
          color: hasAdvancedFilters
              ? theme.colorScheme.primary
              : theme.colorScheme.outline,
        ),
      ),
    );
  }
}

class _HorizontalChipStripWithIndicators extends StatefulWidget {
  const _HorizontalChipStripWithIndicators({required this.children});

  final List<Widget> children;

  @override
  State<_HorizontalChipStripWithIndicators> createState() =>
      _HorizontalChipStripWithIndicatorsState();
}

class _HorizontalChipStripWithIndicatorsState
    extends State<_HorizontalChipStripWithIndicators> {
  final ScrollController _scrollController = ScrollController();
  bool _showLeftIndicator = false;
  bool _showRightIndicator = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateIndicators);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicators());
  }

  @override
  void didUpdateWidget(covariant _HorizontalChipStripWithIndicators oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicators());
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateIndicators)
      ..dispose();
    super.dispose();
  }

  void _updateIndicators() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    final nextShowLeft = position.pixels > 4;
    final nextShowRight = position.pixels < position.maxScrollExtent - 4;

    if (nextShowLeft != _showLeftIndicator ||
        nextShowRight != _showRightIndicator) {
      setState(() {
        _showLeftIndicator = nextShowLeft;
        _showRightIndicator = nextShowRight;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 44,
      child: Stack(
        children: [
          ListView.separated(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(right: 44),
            itemBuilder: (context, index) => widget.children[index],
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemCount: widget.children.length,
          ),
          if (_showLeftIndicator)
            _ScrollIndicatorOverlay(
              alignment: Alignment.centerLeft,
              icon: Icons.chevron_left_rounded,
              colorScheme: colorScheme,
            ),
          if (_showRightIndicator)
            _ScrollIndicatorOverlay(
              alignment: Alignment.centerRight,
              icon: Icons.chevron_right_rounded,
              colorScheme: colorScheme,
            ),
        ],
      ),
    );
  }
}

class _ScrollIndicatorOverlay extends StatelessWidget {
  const _ScrollIndicatorOverlay({
    required this.alignment,
    required this.icon,
    required this.colorScheme,
  });

  final Alignment alignment;
  final IconData icon;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final isLeft = alignment == Alignment.centerLeft;

    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: Container(
          width: 48,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: isLeft ? Alignment.centerRight : Alignment.centerLeft,
              end: isLeft ? Alignment.centerLeft : Alignment.centerRight,
              colors: [
                colorScheme.surface.withValues(alpha: 0.0),
                colorScheme.surface,
              ],
            ),
          ),
          child: Align(
            alignment: alignment,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: colorScheme.surface.withValues(alpha: 0.96),
                shape: BoxShape.circle,
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Icon(icon, size: 18, color: colorScheme.primary),
            ),
          ),
        ),
      ),
    );
  }
}

class _TransactionFilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TransactionFilterChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isTiny = MediaQuery.of(context).size.width < 380;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isTiny ? 10 : 14,
          vertical: isTiny ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(isTiny ? 16 : 20),
          border: Border.all(
            color: isSelected ? colorScheme.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: isTiny ? 14 : 16,
              color: isSelected
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
            SizedBox(width: isTiny ? 4 : 6),
            Text(
              label,
              style:
                  (isTiny
                          ? theme.textTheme.labelMedium
                          : theme.textTheme.labelLarge)
                      ?.copyWith(
                        color: isSelected
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurfaceVariant,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PropertyTypeFilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _PropertyTypeFilterChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isTiny = MediaQuery.of(context).size.width < 380;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isTiny ? 10 : 14,
          vertical: isTiny ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.secondaryContainer
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(isTiny ? 16 : 20),
          border: Border.all(
            color: isSelected ? colorScheme.secondary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: isTiny ? 14 : 16,
              color: isSelected
                  ? colorScheme.onSecondaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
            SizedBox(width: isTiny ? 4 : 6),
            Text(
              label,
              style:
                  (isTiny
                          ? theme.textTheme.labelMedium
                          : theme.textTheme.labelLarge)
                      ?.copyWith(
                        color: isSelected
                            ? colorScheme.onSecondaryContainer
                            : colorScheme.onSurfaceVariant,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
