library;

import '../repositories/property_repository.dart';

class DeleteProperty {
  final PropertyRepository repository;

  DeleteProperty(this.repository);

  Future<void> call(String id) {
    return repository.deleteProperty(id);
  }
}
