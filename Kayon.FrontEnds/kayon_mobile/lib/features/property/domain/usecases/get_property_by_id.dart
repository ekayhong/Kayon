library;

import '../entities/property.dart';
import '../repositories/property_repository.dart';

class GetPropertyById {
  final PropertyRepository repository;

  GetPropertyById(this.repository);

  Future<Property> call(String id) {
    return repository.getPropertyById(id);
  }
}
