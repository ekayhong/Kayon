import 'package:flutter/material.dart';

import '../../core/responsive/breakpoints.dart';

/// Grille responsive générique utilisée pour les listes de cartes.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.desktopColumns = 4,
    this.tabletColumns = 2,
    this.mobileColumns = 1,
    this.crossAxisSpacing = 16,
    this.mainAxisSpacing = 16,
    this.mainAxisExtent,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final int desktopColumns;
  final int tabletColumns;
  final int mobileColumns;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final double? mainAxisExtent;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Breakpoints.isDesktop(context);
    final isTablet = Breakpoints.isTablet(context);
    final columns = isDesktop
        ? desktopColumns
        : (isTablet ? tabletColumns : mobileColumns);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: crossAxisSpacing,
        mainAxisSpacing: mainAxisSpacing,
        mainAxisExtent: mainAxisExtent,
      ),
      itemBuilder: itemBuilder,
    );
  }
}
