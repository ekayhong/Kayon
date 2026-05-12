import '../repositories/social_media_repository.dart';

class ScheduleSocialPlanUseCase {
  final SocialMediaRepository repository;

  ScheduleSocialPlanUseCase(this.repository);

  Future<void> call(String propertyId, DateTime scheduledAt) {
    return repository.schedulePosts(propertyId, scheduledAt);
  }
}
