import 'package:flutter/material.dart';

/// Widget réutilisable pour la colonne d'actions dans les DataGrid
/// Affiche des boutons compacts pour Modifier et Archiver
/// Compatible Web et Mobile avec design responsive
class ActionsColumnWidget extends StatelessWidget {
  final Widget? leadingWidget;
  final VoidCallback? onSocial;
  final VoidCallback? onEdit;
  final VoidCallback? onArchive;
  final bool isCompact;
  final Color? iconColor;

  const ActionsColumnWidget({
    super.key,
    this.leadingWidget,
    this.onSocial,
    this.onEdit,
    this.onArchive,
    this.isCompact = false,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final effectiveIconColor = iconColor ?? scheme.primary;

    // Si aucun callback n'est fourni, retourner un widget vide
    if (leadingWidget == null &&
        onSocial == null &&
        onEdit == null &&
        onArchive == null) {
      return const SizedBox.shrink();
    }

    if (isCompact) {
      // Version compacte pour mobile/petits écrans
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingWidget case final widget?) ...[
            widget,
            if (onEdit != null) const SizedBox(width: 4),
          ],
          if (onEdit != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18),
              color: effectiveIconColor,
              onPressed: onEdit,
              tooltip: 'Modifier',
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
              splashRadius: 20,
            ),
          if (onEdit != null && onSocial != null) const SizedBox(width: 4),
          if (onSocial != null)
            IconButton(
              icon: const Icon(Icons.campaign_outlined, size: 18),
              color: Colors.indigo,
              onPressed: onSocial,
              tooltip: 'Multidiffusion',
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
              splashRadius: 20,
            ),
          if (onSocial != null && onArchive != null) const SizedBox(width: 4),
          if (onArchive != null)
            IconButton(
              icon: const Icon(Icons.archive_outlined, size: 18),
              color: scheme.error,
              onPressed: onArchive,
              tooltip: 'Archiver',
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
              splashRadius: 20,
            ),
        ],
      );
    }

    // Version standard pour desktop
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingWidget != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: leadingWidget!,
            ),
          if (onEdit != null)
            SizedBox(
              height: 28,
              width: 40,
              child: Tooltip(
                message: 'Modifier',
                child: IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  isSelected: false,
                ),
              ),
            ),
          if (onSocial != null)
            SizedBox(
              height: 28,
              width: 40,
              child: Tooltip(
                message: 'Multidiffusion',
                child: IconButton(
                  onPressed: onSocial,
                  icon: const Icon(Icons.campaign_outlined, size: 16),
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  color: Colors.indigo,
                  isSelected: false,
                ),
              ),
            ),
          if (onArchive != null)
            SizedBox(
              height: 28,
              width: 40,
              child: Tooltip(
                message: 'Archiver',
                child: IconButton(
                  onPressed: onArchive,
                  icon: const Icon(Icons.archive_outlined, size: 16),
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  color: Theme.of(context).colorScheme.error,
                  isSelected: false,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Builder pour intégrer ActionsColumnWidget dans un DataGrid
/// Permet une utilisation homogène dans tous les DataSource
class ActionsColumnBuilder {
  static Widget buildCell({
    Widget? leadingWidget,
    VoidCallback? onSocial,
    VoidCallback? onEdit,
    VoidCallback? onArchive,
    bool isCompact = false,
    Color? iconColor,
  }) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: ActionsColumnWidget(
        leadingWidget: leadingWidget,
        onSocial: onSocial,
        onEdit: onEdit,
        onArchive: onArchive,
        isCompact: isCompact,
        iconColor: iconColor,
      ),
    );
  }
}
