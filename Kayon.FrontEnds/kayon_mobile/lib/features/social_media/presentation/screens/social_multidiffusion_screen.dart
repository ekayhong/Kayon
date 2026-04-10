import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../shared/widgets/property_reference_badge.dart';
import '../../domain/entities/social_entities.dart';
import '../providers/social_media_providers.dart';
import '../widgets/social_ui_kit.dart';

// agencyId is required to check Facebook connection status in the action panel

class SocialMultidiffusionScreen extends ConsumerWidget {
  final String propertyId;
  final String? propertyReference;
  final String? agencyId;

  const SocialMultidiffusionScreen({
    super.key,
    required this.propertyId,
    this.propertyReference,
    this.agencyId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(multidiffusionSnapshotProvider(propertyId));
    final effectiveReference = propertyReference?.trim().isNotEmpty == true
        ? propertyReference!.trim()
        : propertyId.trim();

    return Scaffold(
      backgroundColor: SocialPalette.coldBackground,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Multidiffusion'),
            if (effectiveReference.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: PropertyReferenceBadge(
                  reference: effectiveReference,
                  compact: true,
                  foregroundColor: Theme.of(
                    context,
                  ).appBarTheme.foregroundColor,
                  backgroundColor: Theme.of(
                    context,
                  ).appBarTheme.foregroundColor?.withValues(alpha: 0.12),
                  borderColor: Theme.of(
                    context,
                  ).appBarTheme.foregroundColor?.withValues(alpha: 0.18),
                ),
              ),
          ],
        ),
        backgroundColor: SocialPalette.coldBackground,
      ),
      body: snapshotAsync.when(
        data: (snapshot) =>
            _MultidiffusionBody(snapshot: snapshot, agencyId: agencyId),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Erreur: $error')),
      ),
    );
  }
}

class _MultidiffusionBody extends ConsumerWidget {
  final MultidiffusionSnapshot snapshot;
  final String? agencyId;

  const _MultidiffusionBody({required this.snapshot, this.agencyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = Breakpoints.isDesktop(context);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          FrostedBoard(
            child: Row(
              children: [
                const Icon(Icons.campaign_rounded, color: SocialPalette.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Multidiffusion active: ${snapshot.activeConnections} comptes connectes',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: SocialPalette.title,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: _MainPanel(snapshot: snapshot)),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: _ActionPanel(
                          propertyId: snapshot.property.propertyId,
                          agencyId: agencyId,
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Expanded(child: _MainPanel(snapshot: snapshot)),
                      const SizedBox(height: 12),
                      _ActionPanel(
                        propertyId: snapshot.property.propertyId,
                        agencyId: agencyId,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _MainPanel extends StatelessWidget {
  final MultidiffusionSnapshot snapshot;

  const _MainPanel({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final isDesktop = Breakpoints.isDesktop(context);

    return SingleChildScrollView(
      child: Column(
        children: [
          FrostedBoard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    snapshot.property.coverUrl,
                    width: 150,
                    height: 110,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 150,
                      height: 110,
                      color: const Color(0xFFEEF0F4),
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        snapshot.property.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: SocialPalette.title,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${snapshot.property.priceLabel} - ${snapshot.property.city}',
                        style: const TextStyle(color: SocialPalette.subtitle),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isDesktop ? 4 : 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.82,
            children: snapshot.posts
                .map((post) => _NetworkPreviewCard(post: post))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _NetworkPreviewCard extends StatelessWidget {
  final SocialPreviewPost post;

  const _NetworkPreviewCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return FrostedBoard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SocialHeaderChip(platform: post.platform),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              post.mediaUrl,
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                height: 120,
                color: const Color(0xFFEEF0F4),
                child: const Center(
                  child: Icon(
                    Icons.image_not_supported_outlined,
                    color: Color(0xFF9CA3AF),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            post.text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: SocialPalette.title),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor(post.status).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              statusLabel(post.status),
              style: TextStyle(
                color: statusColor(post.status),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionPanel extends ConsumerWidget {
  final String propertyId;
  final String? agencyId;

  const _ActionPanel({required this.propertyId, this.agencyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fbConfigAsync = agencyId != null
        ? ref.watch(facebookConfigProvider(agencyId!))
        : null;

    return FrostedBoard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/social/editor',
                arguments: {'propertyId': propertyId},
              );
            },
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Generer contenu IA'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              final useCase = ref.read(scheduleSocialPlanUseCaseProvider);
              await useCase(
                propertyId,
                DateTime.now().add(const Duration(hours: 3)),
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Planification enregistree')),
                );
              }
            },
            icon: const Icon(Icons.event_available_rounded),
            label: const Text('Planifier'),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () async {
              final useCase = ref.read(publishSocialPlanNowUseCaseProvider);
              await useCase(propertyId);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Publication lancee')),
                );
              }
            },
            icon: const Icon(Icons.send_rounded),
            label: const Text('Publier maintenant'),
          ),
          const SizedBox(height: 10),
          // Facebook publish button — visible si agencyId fourni
          if (agencyId != null) ...[
            _FacebookPublishButton(
              propertyId: propertyId,
              agencyId: agencyId!,
              configAsync: fbConfigAsync,
            ),
            const SizedBox(height: 10),
          ],
          OutlinedButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/social/calendar'),
            icon: const Icon(Icons.calendar_month_rounded),
            label: const Text('Ouvrir le calendrier'),
          ),
        ],
      ),
    );
  }
}

class _FacebookPublishButton extends ConsumerStatefulWidget {
  final String propertyId;
  final String agencyId;
  final AsyncValue<FacebookConfig>? configAsync;

  const _FacebookPublishButton({
    required this.propertyId,
    required this.agencyId,
    required this.configAsync,
  });

  @override
  ConsumerState<_FacebookPublishButton> createState() =>
      _FacebookPublishButtonState();
}

class _FacebookPublishButtonState
    extends ConsumerState<_FacebookPublishButton> {
  bool _publishing = false;

  Future<void> _publish() async {
    setState(() => _publishing = true);
    try {
      final useCase = ref.read(testFacebookPublishUseCaseProvider);
      final result = await useCase(widget.agencyId);
      if (!mounted) return;
      final ok = result['success'] == true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok
              ? '✅ Publié sur Facebook'
              : '❌ ${result['message'] ?? 'Erreur'}'),
          backgroundColor: ok ? const Color(0xFF1E9E64) : null,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const fbBlue = Color(0xFF1877F2);
    final config = widget.configAsync?.value;
    final isReady = config?.isConfigured == true && config?.isActive == true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isReady
                    ? const Color(0xFF1E9E64)
                    : const Color(0xFF9CA3AF),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              isReady ? 'Facebook connecté' : 'Facebook non configuré',
              style: TextStyle(
                fontSize: 12,
                color: isReady
                    ? const Color(0xFF1E9E64)
                    : const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: isReady && !_publishing ? _publish : null,
          icon: _publishing
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: fbBlue))
              : const Icon(Icons.facebook, color: fbBlue),
          label: const Text('Publier sur Facebook',
              style: TextStyle(color: fbBlue)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: fbBlue),
          ),
        ),
      ],
    );
  }
}
