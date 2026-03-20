import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/dio_service.dart';
import '../../domain/entities/social_entities.dart';

const _kPlaceholderImage =
    'https://placehold.co/1200x800/EEF0F4/9CA3AF/png?text=Image';

class SocialMediaRemoteDataSource {
  final Dio _dio;

  SocialMediaRemoteDataSource({Dio? dio}) : _dio = dio ?? DioService().client;

  Future<MultidiffusionSnapshot> getSnapshot(String propertyId) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.socialBaseUrl}${ApiConstants.socialSnapshotEndpoint}/$propertyId',
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return _snapshotFromJson(data, propertyId);
      }
    } catch (_) {
      // Fallback de compatibilite pendant le rollout backend.
    }

    final fallbackResponse = await _dio.get(
      '${ApiConstants.socialBaseUrl}${ApiConstants.socialFeedEndpoint}',
    );
    final fallbackData = fallbackResponse.data;
    if (fallbackData is Map<String, dynamic>) {
      return _snapshotFromFeedJson(fallbackData, propertyId);
    }

    throw StateError('Unexpected social payload format');
  }

  Future<SocialEditorDraft> generateDraft(
    String propertyId,
    SocialPostType type,
  ) async {
    final response = await _dio.post(
      '${ApiConstants.socialBaseUrl}${ApiConstants.socialGenerateContentEndpoint}',
      data: {'propertyId': propertyId, 'type': type.name},
    );

    final data = response.data as Map<String, dynamic>;
    return _draftFromJson(data, propertyId, type);
  }

  Future<void> schedulePosts(String propertyId, DateTime scheduledAt) async {
    await _dio.post(
      '${ApiConstants.socialBaseUrl}${ApiConstants.socialScheduleEndpoint}',
      data: {
        'propertyId': propertyId,
        'scheduledAt': scheduledAt.toUtc().toIso8601String(),
      },
    );
  }

  Future<void> publishNow(String propertyId) async {
    await _dio.post(
      '${ApiConstants.socialBaseUrl}${ApiConstants.socialPublishNowEndpoint}',
      data: {'propertyId': propertyId},
    );
  }

  Future<List<SocialCalendarItem>> getCalendarItems(
    DateTime from,
    DateTime to,
  ) async {
    final response = await _dio.get(
      '${ApiConstants.socialBaseUrl}${ApiConstants.socialCalendarEndpoint}',
      queryParameters: {
        'from': from.toUtc().toIso8601String(),
        'to': to.toUtc().toIso8601String(),
      },
    );

    final data = response.data;
    if (data is! List) {
      return const [];
    }

    return data
        .whereType<Map<String, dynamic>>()
        .map(_calendarItemFromJson)
        .toList();
  }

  Future<void> moveCalendarItem(
    String itemId,
    DateTime newDate,
    SocialPlatform platform,
  ) async {
    await _dio.patch(
      '${ApiConstants.socialBaseUrl}${ApiConstants.socialCalendarEndpoint}/$itemId/move',
      data: {
        'newDate': newDate.toUtc().toIso8601String(),
        'platform': platform.name,
      },
    );
  }

  MultidiffusionSnapshot _snapshotFromFeedJson(
    Map<String, dynamic> json,
    String propertyId,
  ) {
    final message = json['message']?.toString() ?? 'Social feed';
    final timestampRaw = json['timestamp']?.toString();
    final timestamp = timestampRaw == null
        ? DateTime.now()
        : DateTime.tryParse(timestampRaw) ?? DateTime.now();

    return MultidiffusionSnapshot(
      property: PropertySocialSummary(
        propertyId: propertyId,
        title: message,
        city: 'Agence',
        priceLabel: 'N/A',
        coverUrl: _kPlaceholderImage,
      ),
      posts: [
        SocialPreviewPost(
          id: 'feed-$propertyId',
          platform: SocialPlatform.facebook,
          text: message,
          mediaUrl: _kPlaceholderImage,
          status: SocialPostStatus.published,
          scheduledAt: timestamp,
        ),
      ],
      activeConnections: 1,
    );
  }

  MultidiffusionSnapshot _snapshotFromJson(
    Map<String, dynamic> json,
    String propertyId,
  ) {
    final propertyJson =
        (json['property'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final postsJson = (json['posts'] as List?) ?? const [];

    return MultidiffusionSnapshot(
      property: PropertySocialSummary(
        propertyId: propertyJson['propertyId']?.toString() ?? propertyId,
        title: propertyJson['title']?.toString() ?? 'Bien',
        city: propertyJson['city']?.toString() ?? '-',
        priceLabel: propertyJson['priceLabel']?.toString() ?? '-',
        coverUrl: propertyJson['coverUrl']?.toString().trim().isNotEmpty == true
            ? propertyJson['coverUrl']!.toString()
            : _kPlaceholderImage,
      ),
      posts: postsJson
          .whereType<Map>()
          .map((p) => _previewPostFromJson(p.cast<String, dynamic>()))
          .toList(),
      activeConnections: (json['activeConnections'] as num?)?.toInt() ?? 0,
    );
  }

  SocialEditorDraft _draftFromJson(
    Map<String, dynamic> json,
    String propertyId,
    SocialPostType fallbackType,
  ) {
    return SocialEditorDraft(
      propertyId: json['propertyId']?.toString() ?? propertyId,
      type: _postTypeFromString(json['type']?.toString()) ?? fallbackType,
      text: json['text']?.toString() ?? '',
      hashtags: ((json['hashtags'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      ctaSuggestions: ((json['ctaSuggestions'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      mediaUrls: ((json['mediaUrls'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  SocialCalendarItem _calendarItemFromJson(Map<String, dynamic> json) {
    final dateValue = json['startAt']?.toString();
    final parsedDate = dateValue == null
        ? DateTime.now()
        : DateTime.tryParse(dateValue) ?? DateTime.now();

    return SocialCalendarItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Post',
      imageUrl: json['imageUrl']?.toString().trim().isNotEmpty == true
          ? json['imageUrl']!.toString()
          : _kPlaceholderImage,
      platform:
          _platformFromString(json['platform']?.toString()) ??
          SocialPlatform.facebook,
      status:
          _statusFromString(json['status']?.toString()) ??
          SocialPostStatus.draft,
      startAt: parsedDate,
    );
  }

  SocialPreviewPost _previewPostFromJson(Map<String, dynamic> json) {
    final dateValue = json['scheduledAt']?.toString();
    final parsedDate = dateValue == null
        ? DateTime.now()
        : DateTime.tryParse(dateValue) ?? DateTime.now();

    return SocialPreviewPost(
      id: json['id']?.toString() ?? '',
      platform:
          _platformFromString(json['platform']?.toString()) ??
          SocialPlatform.facebook,
      text: json['text']?.toString() ?? '',
      mediaUrl: json['mediaUrl']?.toString().trim().isNotEmpty == true
          ? json['mediaUrl']!.toString()
          : _kPlaceholderImage,
      status:
          _statusFromString(json['status']?.toString()) ??
          SocialPostStatus.draft,
      scheduledAt: parsedDate,
    );
  }

  SocialPostType? _postTypeFromString(String? value) {
    if (value == null) {
      return null;
    }
    final normalized = value.toLowerCase();
    for (final postType in SocialPostType.values) {
      if (postType.name == normalized) {
        return postType;
      }
    }
    return null;
  }

  SocialPlatform? _platformFromString(String? value) {
    if (value == null) {
      return null;
    }
    final normalized = value.toLowerCase();
    for (final platform in SocialPlatform.values) {
      if (platform.name == normalized) {
        return platform;
      }
    }
    return null;
  }

  SocialPostStatus? _statusFromString(String? value) {
    if (value == null) {
      return null;
    }
    final normalized = value.toLowerCase();
    for (final status in SocialPostStatus.values) {
      if (status.name == normalized) {
        return status;
      }
    }
    return null;
  }
}
