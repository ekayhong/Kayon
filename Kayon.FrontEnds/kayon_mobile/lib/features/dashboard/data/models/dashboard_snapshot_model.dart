import '../../domain/entities/dashboard_snapshot.dart';
import '../../../property/domain/entities/property.dart';
import '../../../property/data/models/property_model.dart';
import '../../../contact/data/models/contact_model.dart';

class DashboardSnapshotModel extends DashboardSnapshot {
  DashboardSnapshotModel({
    required super.totalProperties,
    required super.totalContacts,
    required super.availableProperties,
    required super.soldProperties,
    required super.rentedProperties,
    required super.recentProperties,
    required super.recentContacts,
    required super.generatedAt,
  });

  factory DashboardSnapshotModel.fromData({
    required int totalProperties,
    required int totalContacts,
    required int availableProperties,
    required int soldProperties,
    required int rentedProperties,
    required List<PropertyModel> recentProperties,
    required List<ContactModel> recentContacts,
    required DateTime generatedAt,
  }) {
    return DashboardSnapshotModel(
      totalProperties: totalProperties,
      totalContacts: totalContacts,
      availableProperties: availableProperties,
      soldProperties: soldProperties,
      rentedProperties: rentedProperties,
      recentProperties: recentProperties.cast<Property>(),
      recentContacts: recentContacts.map((c) => c.toEntity()).toList(),
      generatedAt: generatedAt,
    );
  }
}
