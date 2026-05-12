import 'package:flutter/material.dart';

class PropertyReferenceBadge extends StatelessWidget {
  const PropertyReferenceBadge({
    super.key,
    required this.reference,
    this.icon = Icons.tag,
    this.compact = false,
    this.foregroundColor,
    this.backgroundColor,
    this.borderColor,
  });

  final String reference;
  final IconData icon;
  final bool compact;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = foregroundColor ?? scheme.primary;
    final fillColor = backgroundColor ?? scheme.primary.withValues(alpha: 0.08);
    final outlineColor = borderColor ?? scheme.primary.withValues(alpha: 0.22);
    final horizontalPadding = compact ? 8.0 : 12.0;
    final verticalPadding = compact ? 4.0 : 8.0;
    final iconSize = compact ? 14.0 : 16.0;
    final fontSize = compact ? 11.0 : 12.0;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(compact ? 999 : 12),
        border: Border.all(color: outlineColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: textColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              reference,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: textColor,
                fontWeight: FontWeight.w700,
                fontSize: fontSize,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
