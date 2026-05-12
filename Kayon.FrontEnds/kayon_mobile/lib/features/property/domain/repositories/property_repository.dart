import '../entities/property.dart';

abstract class PropertyRepository {
  Future<Map<String, dynamic>> getProperties({
    int page = 1,
    int pageSize = 20,
    String? search,
    PropertyStatus? status,
    TransactionType? transactionType,
    List<PropertyType>? propertyTypes,
    String? agentId,
    String? agencyId,
    double? minPrice,
    double? maxPrice,
    String? city,
    int? minRooms,
    int? minBedrooms,
    double? minArea,
    PropertyType? propertyType,
  });

  Future<Property> getPropertyById(String id);
  Future<Property> createProperty(Property property);
  Future<Property> updateProperty(String id, Property property);
  Future<void> deleteProperty(String id);
}
