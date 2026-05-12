import 'package:flutter/material.dart';

class DealRoleOption {
  const DealRoleOption({
    required this.label,
    required this.selected,
    required this.selectable,
    required this.onSelect,
    this.tooltip,
  });

  final String label;
  final bool selected;
  final bool selectable;
  final VoidCallback onSelect;
  final String? tooltip;
}

class DealRoleSelector extends StatelessWidget {
  const DealRoleSelector({
    super.key,
    required this.title,
    required this.options,
    required this.hint,
    this.disabledSummary,
    this.contactFlowInfo,
  });

  final String title;
  final List<DealRoleOption> options;
  final String hint;
  final String? disabledSummary;
  final String? contactFlowInfo;

  Widget _buildRoleChip(BuildContext context, DealRoleOption option) {
    final disabledBackground = Theme.of(
      context,
    ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.65);

    final chip = ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            option.label,
            style: TextStyle(
              color: option.selectable
                  ? null
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (!option.selectable) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.lock_outline,
              size: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ],
      ),
      backgroundColor: option.selectable ? null : disabledBackground,
      disabledColor: disabledBackground,
      selected: option.selected,
      onSelected: option.selectable ? (_) => option.onSelect() : null,
    );

    if (option.selectable || (option.tooltip ?? '').trim().isEmpty) {
      return chip;
    }

    return Tooltip(message: option.tooltip!.trim(), child: chip);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options
              .map((option) => _buildRoleChip(context, option))
              .toList(),
        ),
        if ((disabledSummary ?? '').trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              disabledSummary!.trim(),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        const SizedBox(height: 8),
        if ((contactFlowInfo ?? '').trim().isNotEmpty)
          Text(
            contactFlowInfo!.trim(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        Text(
          hint,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
