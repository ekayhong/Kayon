import '../entities/social_entities.dart';
import '../repositories/social_media_repository.dart';

class GetMultidiffusionSnapshotUseCase {
  final SocialMediaRepository repository;

  GetMultidiffusionSnapshotUseCase(this.repository);

  Future<MultidiffusionSnapshot> call(String propertyId) {
    return repository.getMultidiffusionSnapshot(propertyId);
  }
}
