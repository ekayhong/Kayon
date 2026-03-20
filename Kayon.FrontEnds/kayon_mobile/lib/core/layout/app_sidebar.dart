import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'app_nav_items.dart';
import '../../features/agency/presentation/widgets/agency_card_widget.dart';

class AppSidebar extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final showLabels = isDesktop && !isCollapsed;
    final collapseIcon = isCollapsed
        ? (isRight ? Icons.chevron_left_rounded : Icons.chevron_right_rounded)
        : (isRight ? Icons.chevron_right_rounded : Icons.chevron_left_rounded);

    final compactWidth = 96.0;

    return SizedBox(
      width: showLabels ? 256 : compactWidth,
      child: Container(
        color: scheme.surface,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: showLabels ? 20 : 8,
                vertical: showLabels ? 20 : 16,
              ),
              child: showLabels
                  ? Row(
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          height: 32,
                          width: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.appTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ],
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
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final selected = index == selectedIndex;

                  return _SidebarDestination(
                    item: item,
                    isSelected: selected,
                    showLabel: showLabels,
                    compactWidth: compactWidth,
                    onTap: onDestinationSelected == null
                        ? null
                        : () => onDestinationSelected!(index),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isDesktop && onToggleCollapse != null)
                    IconButton(
                      tooltip: isCollapsed
                          ? 'Expand sidebar'
                          : 'Collapse sidebar',
                      onPressed: onToggleCollapse,
                      icon: Icon(collapseIcon, color: scheme.onSurface),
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
    this.onTap,
  });

  final AppNavItem item;
  final bool isSelected;
  final bool showLabel;
  final double compactWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final color = isSelected ? scheme.primary : scheme.onSurface;
    final background = isSelected
        ? scheme.primary.withValues(alpha: 0.12)
        : Colors.transparent;

    Widget child;
    if (showLabel) {
      child = Row(
        children: [
          Icon(item.icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _sidebarNavLabelForKey(l10n, item.key),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ],
      );
    } else {
      child = Center(child: Icon(item.icon, color: color));
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: showLabel ? double.infinity : compactWidth,
          padding: EdgeInsets.symmetric(
            horizontal: showLabel ? 16 : 0,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: child,
        ),
      ),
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
