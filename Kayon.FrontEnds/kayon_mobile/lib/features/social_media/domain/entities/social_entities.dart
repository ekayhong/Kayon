enum SocialPlatform { facebook, instagram, linkedin, tiktok }

enum SocialPostType { story, reel, carousel, post }

enum SocialPostStatus { draft, scheduled, published, boosted, failed }

class PropertySocialSummary {
  final String propertyId;
  final String title;
  final String city;
  final String priceLabel;
  final String coverUrl;

  const PropertySocialSummary({
    required this.propertyId,
    required this.title,
    required this.city,
    required this.priceLabel,
    required this.coverUrl,
  });
}

class SocialPreviewPost {
  final String id;
  final SocialPlatform platform;
  final String text;
  final String mediaUrl;
  final SocialPostStatus status;
  final DateTime scheduledAt;

  const SocialPreviewPost({
    required this.id,
    required this.platform,
    required this.text,
    required this.mediaUrl,
    required this.status,
    required this.scheduledAt,
  });
}

class MultidiffusionSnapshot {
  final PropertySocialSummary property;
  final List<SocialPreviewPost> posts;
  final int activeConnections;

  const MultidiffusionSnapshot({
    required this.property,
    required this.posts,
    required this.activeConnections,
  });
}

class SocialEditorDraft {
  final String propertyId;
  final SocialPostType type;
  final String text;
  final List<String> hashtags;
  final List<String> ctaSuggestions;
  final List<String> mediaUrls;

  const SocialEditorDraft({
    required this.propertyId,
    required this.type,
    required this.text,
    required this.hashtags,
    required this.ctaSuggestions,
    required this.mediaUrls,
  });

  SocialEditorDraft copyWith({
    SocialPostType? type,
    String? text,
    List<String>? hashtags,
    List<String>? ctaSuggestions,
    List<String>? mediaUrls,
  }) {
    return SocialEditorDraft(
      propertyId: propertyId,
      type: type ?? this.type,
      text: text ?? this.text,
      hashtags: hashtags ?? this.hashtags,
      ctaSuggestions: ctaSuggestions ?? this.ctaSuggestions,
      mediaUrls: mediaUrls ?? this.mediaUrls,
    );
  }
}

class SocialCalendarItem {
  final String id;
  final String title;
  final String imageUrl;
  final SocialPlatform platform;
  final SocialPostStatus status;
  final DateTime startAt;

  const SocialCalendarItem({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.platform,
    required this.status,
    required this.startAt,
  });

  SocialCalendarItem copyWith({
    DateTime? startAt,
    SocialPlatform? platform,
    SocialPostStatus? status,
  }) {
    return SocialCalendarItem(
      id: id,
      title: title,
      imageUrl: imageUrl,
      platform: platform ?? this.platform,
      status: status ?? this.status,
      startAt: startAt ?? this.startAt,
    );
  }
}

// ─── Facebook Config entities ─────────────────────────────────────────────────

class FacebookConfig {
  final String? pageId;
  final String? pageName;
  final String? postTemplate;
  final bool hasPageToken;
  final bool isActive;

  const FacebookConfig({
    this.pageId,
    this.pageName,
    this.postTemplate,
    required this.hasPageToken,
    required this.isActive,
  });

  bool get isConfigured => pageId != null && hasPageToken;
}

class FacebookPermissions {
  final bool appValid;
  final bool pageConnected;
  final bool managePosts;
  final bool readEngagement;

  const FacebookPermissions({
    required this.appValid,
    required this.pageConnected,
    required this.managePosts,
    required this.readEngagement,
  });
}

class FacebookPage {
  final String id;
  final String name;
  final String? category;
  final String? pageAccessToken;

  const FacebookPage({
    required this.id,
    required this.name,
    this.category,
    this.pageAccessToken,
  });
}

class FacebookPostTemplate {
  final String textTemplate;
  final String defaultCta;
  final List<String> hashtags;

  const FacebookPostTemplate({
    required this.textTemplate,
    required this.defaultCta,
    required this.hashtags,
  });

  static const FacebookPostTemplate defaultTemplate = FacebookPostTemplate(
    textTemplate:
        '🏠 {nom_bien} à {ville}\n{surface} m² - {prix} €\n\n{description_courte}\n\nVoir: {url_bien}',
    defaultCta: 'Contactez-nous',
    hashtags: ['immobilier', 'bienimmobilier'],
  );
}
