import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class GetContactByIdUseCase {
  final ContactRepository repository;

  GetContactByIdUseCase(this.repository);

  Future<Contact> call(String id) {
    return repository.getContactById(id);
  }
}
