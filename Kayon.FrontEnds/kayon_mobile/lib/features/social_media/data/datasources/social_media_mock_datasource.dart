import '../../domain/entities/social_entities.dart';

class SocialMediaMockDataSource {
  Future<MultidiffusionSnapshot> getSnapshot(String propertyId) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));

    final property = PropertySocialSummary(
      propertyId: propertyId,
      title: 'Villa contemporaine 6 pieces',
      city: 'Nice',
      priceLabel: '1 290 000 EUR',
      coverUrl:
          'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?w=1200',
    );

    final now = DateTime.now();
    return MultidiffusionSnapshot(
      property: property,
      activeConnections: 4,
      posts: [
        SocialPreviewPost(
          id: 'fb-1',
          platform: SocialPlatform.facebook,
          text:
              'Nouvelle villa avec vue mer a Nice. Visite privee cette semaine.',
          mediaUrl: property.coverUrl,
          status: SocialPostStatus.scheduled,
          scheduledAt: now.add(const Duration(hours: 4)),
        ),
        SocialPreviewPost(
          id: 'ig-1',
          platform: SocialPlatform.instagram,
          text:
              'Coup de coeur du jour a Nice. Architecture lumineuse et jardin paysager.',
          mediaUrl: property.coverUrl,
          status: SocialPostStatus.draft,
          scheduledAt: now.add(const Duration(hours: 6)),
        ),
        SocialPreviewPost(
          id: 'li-1',
          platform: SocialPlatform.linkedin,
          text:
              'Opportunite premium pour residence principale ou investissement patrimonial.',
          mediaUrl: property.coverUrl,
          status: SocialPostStatus.published,
          scheduledAt: now.subtract(const Duration(hours: 2)),
        ),
        SocialPreviewPost(
          id: 'tt-1',
          platform: SocialPlatform.tiktok,
          text: 'Home tour express a Nice avec reveal vue terrasse.',
          mediaUrl: property.coverUrl,
          status: SocialPostStatus.failed,
          scheduledAt: now.add(const Duration(hours: 2)),
        ),
      ],
    );
  }

  Future<SocialEditorDraft> generateDraft(
    String propertyId,
    SocialPostType type,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    return SocialEditorDraft(
      propertyId: propertyId,
      type: type,
      text:
          'Villa d\'exception a Nice avec vue degagee, 4 chambres, piscine et finitions haut de gamme. Ideal residence principale ou secondaire.',
      hashtags: const [
        '#immobilier',
        '#nice',
        '#villadeluxe',
        '#investissement',
      ],
      ctaSuggestions: const [
        'Contactez-nous',
        'Visite demain',
        'Prix negociable',
      ],
      mediaUrls: const [
        'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?w=1200',
        'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=1200',
        'https://images.unsplash.com/photo-1600566753151-384129cf4e3e?w=1200',
      ],
    );
  }

  Future<void> schedulePosts(String propertyId, DateTime scheduledAt) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  Future<void> publishNow(String propertyId) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  Future<List<SocialCalendarItem>> getCalendarItems(
    DateTime from,
    DateTime to,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));

    final base = DateTime.now();
    return [
      SocialCalendarItem(
        id: 'cal-fb-1',
        title: 'Villa Nice - Post principal',
        imageUrl:
            'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?w=1200',
        platform: SocialPlatform.facebook,
        status: SocialPostStatus.scheduled,
        startAt: DateTime(base.year, base.month, base.day, 10, 30),
      ),
      SocialCalendarItem(
        id: 'cal-ig-1',
        title: 'Carrousel interieur',
        imageUrl:
            'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=1200',
        platform: SocialPlatform.instagram,
        status: SocialPostStatus.published,
        startAt: DateTime(base.year, base.month, base.day, 14, 0),
      ),
      SocialCalendarItem(
        id: 'cal-li-1',
        title: 'Post investissement',
        imageUrl:
            'https://images.unsplash.com/photo-1600566753151-384129cf4e3e?w=1200',
        platform: SocialPlatform.linkedin,
        status: SocialPostStatus.boosted,
        startAt: DateTime(base.year, base.month, base.day, 16, 30),
      ),
      SocialCalendarItem(
        id: 'cal-tt-1',
        title: 'Visite video 30 sec',
        imageUrl:
            'https://images.unsplash.com/photo-1600607687644-c7171b42498f?w=1200',
        platform: SocialPlatform.tiktok,
        status: SocialPostStatus.scheduled,
        startAt: DateTime(base.year, base.month, base.day, 18, 15),
      ),
    ];
  }

  Future<void> moveCalendarItem(
    String itemId,
    DateTime newDate,
    SocialPlatform platform,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
  }
}
