import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'app_nav_items.dart';
import '../../features/agency/presentation/widgets/agency_card_widget.dart';

class AppSidebar extends StatefulWidget {
  const AppSidebar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.isDesktop,
    this.isCollapsed = false,
    this.isRight = false,
    this.onToggleCollapse,
    this.onDestinationSelected,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final bool isDesktop;
  final bool isCollapsed;
  final bool isRight;
  final VoidCallback? onToggleCollapse;
  final ValueChanged<int>? onDestinationSelected;

  @override
  State<AppSidebar> createState() => _AppSidebarState();
}

class _AppSidebarState extends State<AppSidebar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final showLabels = widget.isDesktop && !widget.isCollapsed;
    final collapseIcon = widget.isCollapsed
        ? (widget.isRight
              ? Icons.chevron_left_rounded
              : Icons.chevron_right_rounded)
        : (widget.isRight
              ? Icons.chevron_right_rounded
              : Icons.chevron_left_rounded);

    final compactWidth = 96.0;
    final sidebarBackground = LinearGradient(
      colors: [
        scheme.surface,
        scheme.surfaceContainerHighest.withValues(alpha: 0.35),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    return SizedBox(
      width: showLabels ? 256 : compactWidth,
      child: Container(
        decoration: BoxDecoration(
          gradient: sidebarBackground,
          border: Border(
            right: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: showLabels ? 20 : 8,
                vertical: showLabels ? 20 : 16,
              ),
              child: showLabels
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surface.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: scheme.outlineVariant.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/images/logo.png',
                            height: 32,
                            width: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.appTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                Text(
                                  'Backoffice',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          height: 28,
                          width: 28,
                        ),
                      ],
                    ),
            ),
            // Carte d'agence
            if (showLabels) const AgencyCardWidget(),
            if (showLabels)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Navigation',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: showLabels ? 12 : 10,
                ),
                itemCount: widget.items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final item = widget.items[index];
                  final selected = index == widget.selectedIndex;
                  final start = (0.06 * index).clamp(0.0, 0.65);
                  final end = (start + 0.35).clamp(0.2, 1.0);
                  final entranceAnimation = CurvedAnimation(
                    parent: _entranceController,
                    curve: Interval(start, end, curve: Curves.easeOutCubic),
                  );

                  return _SidebarDestination(
                    item: item,
                    isSelected: selected,
                    showLabel: showLabels,
                    compactWidth: compactWidth,
                    entranceAnimation: entranceAnimation,
                    onTap: widget.onDestinationSelected == null
                        ? null
                        : () => widget.onDestinationSelected!(index),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.isDesktop && widget.onToggleCollapse != null)
                    showLabels
                        ? FilledButton.tonalIcon(
                            onPressed: widget.onToggleCollapse,
                            icon: Icon(collapseIcon, size: 18),
                            label: const Text('Réduire'),
                          )
                        : Tooltip(
                            message: 'Étendre la sidebar',
                            child: IconButton.filledTonal(
                              onPressed: widget.onToggleCollapse,
                              icon: Icon(collapseIcon, size: 20),
                              constraints: const BoxConstraints.tightFor(
                                width: 40,
                                height: 40,
                              ),
                              style: IconButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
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

class _SidebarDestination extends StatelessWidget {
  const _SidebarDestination({
    required this.item,
    required this.isSelected,
    required this.showLabel,
    required this.compactWidth,
    required this.entranceAnimation,
    this.onTap,
  });

  final AppNavItem item;
  final bool isSelected;
  final bool showLabel;
  final double compactWidth;
  final Animation<double> entranceAnimation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final labelColor = isSelected ? scheme.primary : scheme.onSurface;
    final iconColor = isSelected ? scheme.primary : scheme.onSurfaceVariant;
    final background = isSelected
        ? scheme.primary.withValues(alpha: 0.14)
        : scheme.surface.withValues(alpha: 0.62);

    Widget child;
    if (showLabel) {
      child = Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isSelected
                  ? scheme.primary.withValues(alpha: 0.16)
                  : scheme.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _sidebarNavLabelForKey(l10n, item.key),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: labelColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
          if (isSelected)
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
              ),
            ),
        ],
      );
    } else {
      child = Center(
        child: Icon(item.icon, color: isSelected ? scheme.primary : iconColor),
      );
    }

    return AnimatedBuilder(
      animation: entranceAnimation,
      builder: (context, _) {
        final t = entranceAnimation.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 10),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: showLabel ? double.infinity : compactWidth,
                  padding: EdgeInsets.symmetric(
                    horizontal: showLabel ? 16 : 0,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? scheme.primary.withValues(alpha: 0.35)
                          : scheme.outlineVariant.withValues(alpha: 0.22),
                    ),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

String _sidebarNavLabelForKey(AppLocalizations l10n, AppNavKey key) {
  switch (key) {
    case AppNavKey.dashboard:
      return l10n.navDashboard;
    case AppNavKey.properties:
      return 'Biens';
    case AppNavKey.contacts:
      return 'Contacts';
    case AppNavKey.transactions:
      return l10n.navTransactions;
    case AppNavKey.agency:
      return 'Agence';
    case AppNavKey.documents:
      return 'Documents';
    case AppNavKey.tools:
      return 'Outils';
  }
}
