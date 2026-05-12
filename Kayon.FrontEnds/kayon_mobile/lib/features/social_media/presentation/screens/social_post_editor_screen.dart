import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../domain/entities/social_entities.dart';
import '../providers/social_media_providers.dart';
import '../widgets/social_ui_kit.dart';

class SocialPostEditorScreen extends ConsumerWidget {
  final String propertyId;

  const SocialPostEditorScreen({super.key, required this.propertyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(socialEditorDraftProvider(propertyId));

    return Scaffold(
      backgroundColor: SocialPalette.coldBackground,
      appBar: AppBar(
        title: const Text('Editeur multi-reseaux'),
        backgroundColor: SocialPalette.coldBackground,
      ),
      body: draft == null
          ? const Center(child: CircularProgressIndicator())
          : _EditorBody(propertyId: propertyId, draft: draft),
    );
  }
}

class _EditorBody extends ConsumerWidget {
  final String propertyId;
  final SocialEditorDraft draft;

  const _EditorBody({required this.propertyId, required this.draft});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = Breakpoints.isDesktop(context);
    final notifier = ref.read(socialEditorDraftProvider(propertyId).notifier);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: SocialPostType.values.map((type) {
                final selected = draft.type == type;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(type.name),
                    selected: selected,
                    onSelected: (_) => notifier.regenerate(type),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: isDesktop
                ? Row(
                    children: [
                      Expanded(
                        child: _EditorPanel(
                          propertyId: propertyId,
                          draft: draft,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(child: _LivePreviews(draft: draft)),
                    ],
                  )
                : ListView(
                    children: [
                      _EditorPanel(propertyId: propertyId, draft: draft),
                      const SizedBox(height: 12),
                      _LivePreviews(draft: draft),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _EditorPanel extends ConsumerWidget {
  final String propertyId;
  final SocialEditorDraft draft;

  const _EditorPanel({required this.propertyId, required this.draft});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(socialEditorDraftProvider(propertyId).notifier);
    final controller = TextEditingController(text: draft.text);

    return FrostedBoard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Contenu IA',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: SocialPalette.title,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            maxLines: 8,
            onChanged: notifier.updateText,
            decoration: const InputDecoration(
              hintText: 'Le texte du post est genere ici...',
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Suggestions hashtags',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: SocialPalette.title,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: draft.hashtags
                .map(
                  (tag) => FilterChip(
                    label: Text(tag),
                    selected: true,
                    onSelected: (_) => notifier.toggleHashtag(tag),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          const Text(
            'CTA suggeres',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: SocialPalette.title,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: draft.ctaSuggestions
                .map((cta) => Chip(label: Text(cta)))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _LivePreviews extends StatelessWidget {
  final SocialEditorDraft draft;

  const _LivePreviews({required this.draft});

  @override
  Widget build(BuildContext context) {
    return FrostedBoard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Previews live',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: SocialPalette.title,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: [
                _PreviewCard(
                  platform: SocialPlatform.facebook,
                  draft: draft,
                  vertical: false,
                ),
                const SizedBox(height: 10),
                _PreviewCard(
                  platform: SocialPlatform.instagram,
                  draft: draft,
                  vertical: false,
                ),
                const SizedBox(height: 10),
                _PreviewCard(
                  platform: SocialPlatform.instagram,
                  draft: draft,
                  vertical: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final SocialPlatform platform;
  final SocialEditorDraft draft;
  final bool vertical;

  const _PreviewCard({
    required this.platform,
    required this.draft,
    required this.vertical,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SocialPalette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SocialHeaderChip(platform: platform),
          const SizedBox(height: 8),
          if (draft.mediaUrls.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                draft.mediaUrls.first,
                height: vertical ? 220 : 120,
                width: vertical ? 120 : double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  height: vertical ? 220 : 120,
                  width: vertical ? 120 : double.infinity,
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
          const SizedBox(height: 8),
          Text(draft.text, maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
