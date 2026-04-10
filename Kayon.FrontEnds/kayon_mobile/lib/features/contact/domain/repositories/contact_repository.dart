import '../entities/contact.dart';

abstract class ContactRepository {
  Future<String> reserveContactReference({required String agencyId});

  Future<Map<String, dynamic>> getContacts({
    List<ContactRole>? roles,
    String? contactType,
    RelationStatus? relationStatus,
    List<String>? tags,
    String? search,
    String? agencyId,
    int page = 1,
    int pageSize = 20,
  });

  Future<Contact> getContactById(String id);
  Future<Contact> createContact(Contact contact);
  Future<Contact> updateContact(String id, Contact contact);
  Future<void> deleteContact(String id);
  Future<void> addInteraction(String id, ContactInteraction interaction);
  Future<void> deleteInteraction(String id, int interactionIndex);
}
