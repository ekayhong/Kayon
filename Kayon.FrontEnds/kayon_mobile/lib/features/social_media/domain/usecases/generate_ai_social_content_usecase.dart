import '../entities/social_entities.dart';
import '../repositories/social_media_repository.dart';

class GenerateAiSocialContentUseCase {
  final SocialMediaRepository repository;

  GenerateAiSocialContentUseCase(this.repository);

  Future<SocialEditorDraft> call(String propertyId, SocialPostType type) {
    return repository.generateAiDraft(propertyId, type);
  }
}
