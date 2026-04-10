import '../entities/social_entities.dart';
import '../repositories/social_media_repository.dart';

class GetSocialCalendarUseCase {
  final SocialMediaRepository repository;

  GetSocialCalendarUseCase(this.repository);

  Future<List<SocialCalendarItem>> call(DateTime from, DateTime to) {
    return repository.getCalendarItems(from, to);
  }
}
