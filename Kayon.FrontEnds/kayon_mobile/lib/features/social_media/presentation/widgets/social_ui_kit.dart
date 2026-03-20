import 'package:flutter/material.dart';

import '../../domain/entities/social_entities.dart';

class SocialPalette {
  static const Color coldBackground = Color(0xFFEDF3FA);
  static const Color boardSurface = Color(0xFFF8FBFF);
  static const Color cardSurface = Colors.white;
  static const Color border = Color(0xFFD8E2EE);
  static const Color title = Color(0xFF112C47);
  static const Color subtitle = Color(0xFF5A7390);
  static const Color accent = Color(0xFF2F6FEE);
  static const Color success = Color(0xFF1E9E64);
  static const Color warning = Color(0xFFE5A100);
  static const Color danger = Color(0xFFD64545);
}

Color statusColor(SocialPostStatus status) {
  switch (status) {
    case SocialPostStatus.published:
      return SocialPalette.success;
    case SocialPostStatus.boosted:
      return SocialPalette.accent;
    case SocialPostStatus.scheduled:
      return SocialPalette.warning;
    case SocialPostStatus.failed:
      return SocialPalette.danger;
    case SocialPostStatus.draft:
      return SocialPalette.subtitle;
  }
}

String statusLabel(SocialPostStatus status) {
  switch (status) {
    case SocialPostStatus.published:
      return 'Publie';
    case SocialPostStatus.boosted:
      return 'Booste';
    case SocialPostStatus.scheduled:
      return 'Planifie';
    case SocialPostStatus.failed:
      return 'Echec';
    case SocialPostStatus.draft:
      return 'Brouillon';
  }
}

Color platformColor(SocialPlatform platform) {
  switch (platform) {
    case SocialPlatform.facebook:
      return const Color(0xFF1877F2);
    case SocialPlatform.instagram:
      return const Color(0xFFE4405F);
    case SocialPlatform.linkedin:
      return const Color(0xFF0A66C2);
    case SocialPlatform.tiktok:
      return const Color(0xFF111111);
  }
}

String platformLabel(SocialPlatform platform) {
  switch (platform) {
    case SocialPlatform.facebook:
      return 'Facebook';
    case SocialPlatform.instagram:
      return 'Instagram';
    case SocialPlatform.linkedin:
      return 'LinkedIn';
    case SocialPlatform.tiktok:
      return 'TikTok';
  }
}

IconData platformIcon(SocialPlatform platform) {
  switch (platform) {
    case SocialPlatform.facebook:
      return Icons.facebook;
    case SocialPlatform.instagram:
      return Icons.camera_alt_rounded;
    case SocialPlatform.linkedin:
      return Icons.business_center_rounded;
    case SocialPlatform.tiktok:
      return Icons.music_note_rounded;
  }
}

class FrostedBoard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const FrostedBoard({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SocialPalette.boardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SocialPalette.border),
      ),
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
  }
}

class SocialHeaderChip extends StatelessWidget {
  final SocialPlatform platform;

  const SocialHeaderChip({super.key, required this.platform});

  @override
  Widget build(BuildContext context) {
    final color = platformColor(platform);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(platformIcon(platform), size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            platformLabel(platform),
            style: TextStyle(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
