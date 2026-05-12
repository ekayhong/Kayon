import '../repositories/contact_repository.dart';

class DeleteContactUseCase {
  final ContactRepository repository;

  DeleteContactUseCase(this.repository);

  Future<void> call(String id) {
    return repository.deleteContact(id);
  }
}
