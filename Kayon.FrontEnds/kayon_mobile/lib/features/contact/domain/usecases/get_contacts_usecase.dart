import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class GetContactsUseCase {
  final ContactRepository repository;

  GetContactsUseCase(this.repository);

  Future<Map<String, dynamic>> call({
    int page = 1,
    int pageSize = 20,
    String? search,
    List<ContactRole>? roles,
    String? contactType,
    RelationStatus? relationStatus,
    List<String>? tags,
    String? agencyId,
  }) {
    return repository.getContacts(
      page: page,
      pageSize: pageSize,
      search: search,
      roles: roles,
      contactType: contactType,
      relationStatus: relationStatus,
      tags: tags,
      agencyId: agencyId,
    );
  }
}
