library;

import '../entities/property.dart';
import '../repositories/property_repository.dart';

class UpdateProperty {
  final PropertyRepository repository;

  UpdateProperty(this.repository);

  Future<Property> call(String id, Property property) {
    return repository.updateProperty(id, property);
  }
}
