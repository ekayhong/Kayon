import '../entities/social_entities.dart';

abstract class SocialMediaRepository {
  Future<MultidiffusionSnapshot> getMultidiffusionSnapshot(String propertyId);
  Future<SocialEditorDraft> generateAiDraft(
    String propertyId,
    SocialPostType type,
  );
  Future<void> schedulePosts(String propertyId, DateTime scheduledAt);
  Future<void> publishNow(String propertyId);
  Future<List<SocialCalendarItem>> getCalendarItems(DateTime from, DateTime to);
  Future<void> moveCalendarItem(
    String itemId,
    DateTime newDate,
    SocialPlatform platform,
  );
}
