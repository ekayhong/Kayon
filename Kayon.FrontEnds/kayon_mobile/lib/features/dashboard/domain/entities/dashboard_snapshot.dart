import '../../../property/domain/entities/property.dart';
import '../../../contact/domain/entities/contact.dart';

class DashboardSnapshot {
  final int totalProperties;
  final int totalContacts;
  final int availableProperties;
  final int soldProperties;
  final int rentedProperties;
  final List<Property> recentProperties;
  final List<Contact> recentContacts;
  final DateTime generatedAt;

  DashboardSnapshot({
    required this.totalProperties,
    required this.totalContacts,
    required this.availableProperties,
    required this.soldProperties,
    required this.rentedProperties,
    required this.recentProperties,
    required this.recentContacts,
    required this.generatedAt,
  });
}
