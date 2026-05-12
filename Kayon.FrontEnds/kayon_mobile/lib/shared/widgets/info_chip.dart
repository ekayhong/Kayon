import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class InfoChip extends StatelessWidget {
  const InfoChip({super.key, required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      backgroundColor: color?.withValues(alpha: 0.18) ?? AppColors.surface,
      labelStyle: Theme.of(
        context,
      ).textTheme.labelMedium?.copyWith(color: AppColors.slate),
      shape: StadiumBorder(side: BorderSide(color: color ?? AppColors.border)),
    );
  }
}
