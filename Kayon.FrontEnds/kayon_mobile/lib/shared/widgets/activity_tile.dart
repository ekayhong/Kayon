import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class ActivityTile extends StatelessWidget {
  const ActivityTile({
    super.key,
    required this.title,
    required this.time,
    required this.category,
  });

  final String title;
  final String time;
  final String category;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.deepBlue.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.flash_on, color: AppColors.deepBlue),
      ),
      title: Text(title),
      subtitle: Text(category),
      trailing: Text(time),
    );
  }
}
