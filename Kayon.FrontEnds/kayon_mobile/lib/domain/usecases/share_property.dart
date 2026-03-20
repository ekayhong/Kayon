import '../entities/property.dart';
import '../repositories/property_action_repository.dart';

class ShareProperty {
  const ShareProperty(this._repository);

  final PropertyActionRepository _repository;

  Future<void> call(Property property) {
    return _repository.shareProperty(property);
  }
}
