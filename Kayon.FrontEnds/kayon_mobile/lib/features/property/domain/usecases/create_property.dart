library;

import '../entities/property.dart';
import '../repositories/property_repository.dart';

class CreateProperty {
  final PropertyRepository repository;

  CreateProperty(this.repository);

  Future<Property> call(Property property) {
    return repository.createProperty(property);
  }
}
