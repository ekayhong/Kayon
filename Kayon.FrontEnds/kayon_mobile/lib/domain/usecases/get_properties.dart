import '../entities/property.dart';
import '../repositories/property_repository.dart';

class GetProperties {
  GetProperties(this._repository);

  final PropertyRepository _repository;

  Future<List<Property>> call() => _repository.fetchProperties();
  Future<List<Property>> featured() => _repository.fetchFeaturedProperties();
}
