import '../../domain/entities/social_entities.dart';
import '../../domain/repositories/social_media_repository.dart';
import '../datasources/social_media_mock_datasource.dart';
import '../datasources/social_media_remote_datasource.dart';

class SocialMediaRepositoryImpl implements SocialMediaRepository {
  final SocialMediaRemoteDataSource remoteDataSource;
  final SocialMediaMockDataSource mockDataSource;
  final bool preferRemote;

  SocialMediaRepositoryImpl({
    required this.remoteDataSource,
    required this.mockDataSource,
    this.preferRemote = true,
  });

  @override
  Future<MultidiffusionSnapshot> getMultidiffusionSnapshot(
    String propertyId,
  ) async {
    if (!preferRemote) {
      return mockDataSource.getSnapshot(propertyId);
    }
    try {
      return await remoteDataSource.getSnapshot(propertyId);
    } catch (_) {
      return mockDataSource.getSnapshot(propertyId);
    }
  }

  @override
  Future<SocialEditorDraft> generateAiDraft(
    String propertyId,
    SocialPostType type,
  ) async {
    if (!preferRemote) {
      return mockDataSource.generateDraft(propertyId, type);
    }
    try {
      return await remoteDataSource.generateDraft(propertyId, type);
    } catch (_) {
      return mockDataSource.generateDraft(propertyId, type);
    }
  }

  @override
  Future<void> publishNow(String propertyId) async {
    if (!preferRemote) {
      return mockDataSource.publishNow(propertyId);
    }
    try {
      await remoteDataSource.publishNow(propertyId);
    } catch (_) {
      await mockDataSource.publishNow(propertyId);
    }
  }

  @override
  Future<void> schedulePosts(String propertyId, DateTime scheduledAt) async {
    if (!preferRemote) {
      return mockDataSource.schedulePosts(propertyId, scheduledAt);
    }
    try {
      await remoteDataSource.schedulePosts(propertyId, scheduledAt);
    } catch (_) {
      await mockDataSource.schedulePosts(propertyId, scheduledAt);
    }
  }

  @override
  Future<List<SocialCalendarItem>> getCalendarItems(
    DateTime from,
    DateTime to,
  ) async {
    if (!preferRemote) {
      return mockDataSource.getCalendarItems(from, to);
    }
    try {
      return await remoteDataSource.getCalendarItems(from, to);
    } catch (_) {
      return mockDataSource.getCalendarItems(from, to);
    }
  }

  @override
  Future<void> moveCalendarItem(
    String itemId,
    DateTime newDate,
    SocialPlatform platform,
  ) async {
    if (!preferRemote) {
      return mockDataSource.moveCalendarItem(itemId, newDate, platform);
    }
    try {
      await remoteDataSource.moveCalendarItem(itemId, newDate, platform);
    } catch (_) {
      await mockDataSource.moveCalendarItem(itemId, newDate, platform);
    }
  }
}
