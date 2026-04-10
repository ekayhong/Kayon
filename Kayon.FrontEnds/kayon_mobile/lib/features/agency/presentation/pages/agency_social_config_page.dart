import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../social_media/presentation/pages/facebook_config_page.dart';
import '../../../social_media/presentation/providers/social_media_providers.dart';

class AgencySocialConfigPage extends ConsumerWidget {
  final String agencyId;
  final String agencyName;

  const AgencySocialConfigPage({
    super.key,
    required this.agencyId,
    required this.agencyName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final fbConfigAsync = ref.watch(facebookConfigProvider(agencyId));

    void openFacebook() => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FacebookConfigPage(
              agencyId: agencyId,
              agencyName: agencyName,
            ),
          ),
        ).then((_) => ref.invalidate(facebookConfigProvider(agencyId)));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Réseaux sociaux', style: TextStyle(fontSize: 16)),
            Text(agencyName,
                style:
                    TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Facebook — toujours cliquable, le statut est indicatif
          _PlatformTile(
            icon: Icons.facebook,
            color: const Color(0xFF1877F2),
            label: 'Facebook',
            statusLabel: fbConfigAsync.when(
              data: (c) => c.isConfigured
                  ? (c.isActive ? 'Connecté' : 'Configuré')
                  : 'Non configuré',
              loading: () => '...',
              error: (_, _) => 'Non configuré',
            ),
            statusOk: fbConfigAsync.value?.isConfigured == true &&
                fbConfigAsync.value?.isActive == true,
            subtitle: fbConfigAsync.value?.pageName ??
                fbConfigAsync.value?.pageId,
            onTap: openFacebook,
          ),
          const SizedBox(height: 8),
          _PlatformTile(
            icon: Icons.camera_alt_outlined,
            color: const Color(0xFFE4405F),
            label: 'Instagram',
            statusLabel: 'Bientôt disponible',
            statusOk: false,
            onTap: null,
          ),
          const SizedBox(height: 8),
          _PlatformTile(
            icon: Icons.work_outline,
            color: const Color(0xFF0A66C2),
            label: 'LinkedIn',
            statusLabel: 'Bientôt disponible',
            statusOk: false,
            onTap: null,
          ),
        ],
      ),
    );
  }
}

class _PlatformTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String statusLabel;
  final bool statusOk;
  final String? subtitle;
  final VoidCallback? onTap;

  const _PlatformTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.statusLabel,
    required this.statusOk,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(label,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle != null
            ? Text(subtitle!, style: TextStyle(color: scheme.onSurfaceVariant))
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusOk
                    ? const Color(0xFF1E9E64).withValues(alpha: 0.1)
                    : scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                statusLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: statusOk
                      ? const Color(0xFF1E9E64)
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right),
            ],
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
