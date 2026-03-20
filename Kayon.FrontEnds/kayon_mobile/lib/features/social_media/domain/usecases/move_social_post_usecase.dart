import '../entities/social_entities.dart';
import '../repositories/social_media_repository.dart';

class MoveSocialPostUseCase {
  final SocialMediaRepository repository;

  MoveSocialPostUseCase(this.repository);

  Future<void> call(String itemId, DateTime newDate, SocialPlatform platform) {
    return repository.moveCalendarItem(itemId, newDate, platform);
  }
}
