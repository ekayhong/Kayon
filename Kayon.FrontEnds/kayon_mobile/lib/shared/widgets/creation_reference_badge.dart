import 'package:flutter/material.dart';

class CreationReferenceBadge extends StatelessWidget {
  const CreationReferenceBadge({
    super.key,
    required this.reference,
    this.label = 'Reference',
    this.icon = Icons.numbers_rounded,
    this.foregroundColor,
    this.borderColor,
  });

  final String reference;
  final String label;
  final IconData icon;
  final Color? foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = foregroundColor ?? scheme.primary;
    final outlineColor = borderColor ?? textColor.withValues(alpha: 0.18);

    return Container(
      padding: const EdgeInsets.only(top: 2, bottom: 5),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: outlineColor, width: 1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: textColor.withValues(alpha: 0.75)),
          const SizedBox(width: 5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor.withValues(alpha: 0.7),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.25,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            reference,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.15,
            ),
          ),
        ],
      ),
    );
  }
}
