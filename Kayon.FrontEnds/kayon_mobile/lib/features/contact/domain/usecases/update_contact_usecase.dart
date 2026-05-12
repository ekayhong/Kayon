import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class UpdateContactUseCase {
  final ContactRepository repository;

  UpdateContactUseCase(this.repository);

  Future<Contact> call(String id, Contact contact) {
    return repository.updateContact(id, contact);
  }
}
