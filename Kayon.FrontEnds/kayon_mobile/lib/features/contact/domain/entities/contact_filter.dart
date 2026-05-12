import 'contact.dart';

class ContactFilter {
  final List<ContactRole>? roles;
  final RelationStatus? relationStatus;
  final List<String>? tags;

  ContactFilter({this.roles, this.relationStatus, this.tags});
}
