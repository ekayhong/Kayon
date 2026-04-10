import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/contact_providers.dart';

class ModernContactFiltersPanel extends ConsumerStatefulWidget {
  final Set<ContactTypeFilter> selectedTypes;
  final VoidCallback onSetAll;
  final void Function(ContactTypeFilter type) onToggleType;
  final VoidCallback onClearAll;
  final ValueChanged<bool>? onExpandedChanged;

  const ModernContactFiltersPanel({
    super.key,
    required this.selectedTypes,
    required this.onSetAll,
    required this.onToggleType,
    required this.onClearAll,
    this.onExpandedChanged,
  });

  @override
  ConsumerState<ModernContactFiltersPanel> createState() =>
      _ModernContactFiltersPanelState();
}

class _ModernContactFiltersPanelState
    extends ConsumerState<ModernContactFiltersPanel>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = true;
  late final AnimationController _animationController;
  late final Animation<double> _rotationAnimation;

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
    _animationController.forward();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasActive = widget.selectedTypes.isNotEmpty;
    final activeCount = widget.selectedTypes.length;

    return TapRegion(
      onTapOutside: (_) => _collapseIfExpanded(),
      child: Card(
        elevation: 2,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: hasActive
                ? colorScheme.primary.withValues(alpha: 0.3)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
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
                  color: hasActive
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
                    final compact = constraints.maxWidth < 520;
                    final title = Row(
                      children: [
                        Icon(
                          Icons.people_alt_outlined,
                          size: 20,
                          color: hasActive
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Filtres contacts',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (hasActive)
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$activeCount',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        RotationTransition(
                          turns: _rotationAnimation,
                          child: Icon(
                            Icons.expand_more,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    );

                    if (compact && hasActive) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          title,
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: widget.onClearAll,
                              icon: const Icon(Icons.clear_all, size: 16),
                              label: const Text('Effacer tout'),
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: title),
                        if (hasActive && !compact)
                          TextButton.icon(
                            onPressed: widget.onClearAll,
                            icon: const Icon(Icons.clear_all, size: 16),
                            label: const Text('Effacer tout'),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: _isExpanded
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHorizontalChipStrip(
                            theme,
                            children: [
                              _TypeChip(
                                label: 'Tous',
                                icon: Icons.select_all,
                                selected: widget.selectedTypes.isEmpty,
                                onTap: widget.onSetAll,
                              ),
                              _TypeChip(
                                label: 'Propriétaire',
                                icon: Icons.home_outlined,
                                selected: widget.selectedTypes.contains(
                                  ContactTypeFilter.owner,
                                ),
                                onTap: () => widget.onToggleType(
                                  ContactTypeFilter.owner,
                                ),
                              ),
                              _TypeChip(
                                label: 'Acheteur',
                                icon: Icons.shopping_bag_outlined,
                                selected: widget.selectedTypes.contains(
                                  ContactTypeFilter.buyer,
                                ),
                                onTap: () => widget.onToggleType(
                                  ContactTypeFilter.buyer,
                                ),
                              ),
                              _TypeChip(
                                label: 'Locataire',
                                icon: Icons.key_outlined,
                                selected: widget.selectedTypes.contains(
                                  ContactTypeFilter.tenant,
                                ),
                                onTap: () => widget.onToggleType(
                                  ContactTypeFilter.tenant,
                                ),
                              ),
                              _TypeChip(
                                label: 'Vendeur',
                                icon: Icons.sell_outlined,
                                selected: widget.selectedTypes.contains(
                                  ContactTypeFilter.seller,
                                ),
                                onTap: () => widget.onToggleType(
                                  ContactTypeFilter.seller,
                                ),
                              ),
                              _TypeChip(
                                label: 'Investisseur',
                                icon: Icons.trending_up_outlined,
                                selected: widget.selectedTypes.contains(
                                  ContactTypeFilter.investor,
                                ),
                                onTap: () => widget.onToggleType(
                                  ContactTypeFilter.investor,
                                ),
                              ),
                              _TypeChip(
                                label: 'Notaire',
                                icon: Icons.gavel_outlined,
                                selected: widget.selectedTypes.contains(
                                  ContactTypeFilter.notary,
                                ),
                                onTap: () => widget.onToggleType(
                                  ContactTypeFilter.notary,
                                ),
                              ),
                              _TypeChip(
                                label: 'Syndic',
                                icon: Icons.apartment_outlined,
                                selected: widget.selectedTypes.contains(
                                  ContactTypeFilter.propertyManager,
                                ),
                                onTap: () => widget.onToggleType(
                                  ContactTypeFilter.propertyManager,
                                ),
                              ),
                            ],
                          ),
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

  Widget _buildHorizontalChipStrip(
    ThemeData theme, {
    required List<Widget> children,
  }) {
    return _HorizontalChipStripWithIndicators(children: children);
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

class _TypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final tiny = MediaQuery.of(context).size.width < 380;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: tiny ? 10 : 14,
          vertical: tiny ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(tiny ? 16 : 20),
          border: Border.all(
            color: selected ? colorScheme.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: tiny ? 14 : 16,
              color: selected
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
            SizedBox(width: tiny ? 4 : 6),
            Text(
              label,
              style:
                  (tiny
                          ? theme.textTheme.labelMedium
                          : theme.textTheme.labelLarge)
                      ?.copyWith(
                        color: selected
                            ? colorScheme.onPrimaryContainer
                            : colorScheme.onSurfaceVariant,
                        fontWeight: selected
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
