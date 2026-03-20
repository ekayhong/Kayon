library;

import '../entities/property.dart';
import '../repositories/property_repository.dart';

class GetProperties {
  final PropertyRepository repository;

  GetProperties(this.repository);

  Future<Map<String, dynamic>> call({
    int page = 1,
    int pageSize = 12,
    String? search,
    PropertyStatus? status,
    TransactionType? transactionType,
    String? agentId,
    String? agencyId,
    double? minPrice,
    double? maxPrice,
    String? city,
    int? minRooms,
    int? minBedrooms,
    double? minArea,
    List<PropertyType>? propertyTypes,
    PropertyType? propertyType,
  }) {
    return repository.getProperties(
      page: page,
      pageSize: pageSize,
      search: search,
      status: status,
      transactionType: transactionType,
      agentId: agentId,
      agencyId: agencyId,
      minPrice: minPrice,
      maxPrice: maxPrice,
      city: city,
      minRooms: minRooms,
      minBedrooms: minBedrooms,
      minArea: minArea,
      propertyTypes: propertyTypes,
      propertyType: propertyType,
    );
  }
}
