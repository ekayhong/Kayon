import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class CreateContactUseCase {
  final ContactRepository repository;

  CreateContactUseCase(this.repository);

  Future<Contact> call(Contact contact) {
    return repository.createContact(contact);
  }
}
