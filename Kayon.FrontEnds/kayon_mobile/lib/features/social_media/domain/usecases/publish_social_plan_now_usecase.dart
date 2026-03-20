import '../repositories/social_media_repository.dart';

class PublishSocialPlanNowUseCase {
  final SocialMediaRepository repository;

  PublishSocialPlanNowUseCase(this.repository);

  Future<void> call(String propertyId) {
    return repository.publishNow(propertyId);
  }
}
