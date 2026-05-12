import 'package:flutter/material.dart';

class ContactReferenceBadge extends StatelessWidget {
  const ContactReferenceBadge({
    super.key,
    required this.reference,
    this.compact = false,
  });

  final String reference;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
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
        color: scheme.secondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(compact ? 999 : 12),
        border: Border.all(color: scheme.secondary.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.badge_outlined, size: iconSize, color: scheme.secondary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              reference,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: scheme.secondary,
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
