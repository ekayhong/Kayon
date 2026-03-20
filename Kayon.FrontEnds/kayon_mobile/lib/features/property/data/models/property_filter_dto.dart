import '../../domain/entities/property.dart';

class PropertyFilterDto {
  final int page;
  final int pageSize;
  final String? search;
  final PropertyStatus? status;
  final TransactionType? transactionType;
  final String? agencyId;
  final String? city;

  // Flags pour les types de propriétés
  final bool apartment;
  final bool house;
  final bool land;
  final bool commercial;
  final bool parking;
  final bool building;
  final bool office;
  final bool other;

  // Caractéristiques
  final int? minBedrooms;
  final int? maxBedrooms;
  final int? minBathrooms;
  final int? maxBathrooms;
  final int? minParking;
  final int? minGarages;
  final int? minRooms;

  // Équipements
  final bool? hasPool;
  final bool? hasElevator;
  final bool? isAccessible;
  final bool? isWaterfront;

  // Prix
  final double? minPrice;
  final double? maxPrice;

  // Surface
  final double? minLivingArea;
  final double? maxLivingArea;

  PropertyFilterDto({
    this.page = 1,
    this.pageSize = 20,
    this.search,
    this.status,
    this.transactionType,
    this.agencyId,
    this.city,
    this.apartment = false,
    this.house = false,
    this.land = false,
    this.commercial = false,
    this.parking = false,
    this.building = false,
    this.office = false,
    this.other = false,
    this.minBedrooms,
    this.maxBedrooms,
    this.minBathrooms,
    this.maxBathrooms,
    this.minParking,
    this.minGarages,
    this.minRooms,
    this.hasPool,
    this.hasElevator,
    this.isAccessible,
    this.isWaterfront,
    this.minPrice,
    this.maxPrice,
    this.minLivingArea,
    this.maxLivingArea,
  });

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{'page': page, 'pageSize': pageSize};

    if (search != null && search!.isNotEmpty) params['search'] = search;
    if (status != null) params['status'] = _mapPropertyStatus(status!);
    if (transactionType != null) {
      params['transactionType'] = _mapTransactionType(transactionType!);
    }
    if (agencyId != null && agencyId!.isNotEmpty) params['agencyId'] = agencyId;
    if (city != null && city!.isNotEmpty) params['city'] = city;

    // Flags de types
    if (apartment) params['apartment'] = 'true';
    if (house) params['house'] = 'true';
    if (land) params['land'] = 'true';
    if (commercial) params['commercial'] = 'true';
    if (parking) params['parking'] = 'true';
    if (building) params['building'] = 'true';
    if (office) params['office'] = 'true';
    if (other) params['other'] = 'true';

    // Caractéristiques
    if (minBedrooms != null) params['minBedrooms'] = minBedrooms;
    if (maxBedrooms != null) params['maxBedrooms'] = maxBedrooms;
    if (minBathrooms != null) params['minBathrooms'] = minBathrooms;
    if (maxBathrooms != null) params['maxBathrooms'] = maxBathrooms;
    if (minParking != null) params['minParking'] = minParking;
    if (minGarages != null) params['minGarages'] = minGarages;
    if (minRooms != null) params['minRooms'] = minRooms;

    // Équipements
    if (hasPool != null) params['hasPool'] = hasPool.toString();
    if (hasElevator != null) params['hasElevator'] = hasElevator.toString();
    if (isAccessible != null) params['isAccessible'] = isAccessible.toString();
    if (isWaterfront != null) params['isWaterfront'] = isWaterfront.toString();

    // Prix
    if (minPrice != null) params['minPrice'] = minPrice;
    if (maxPrice != null) params['maxPrice'] = maxPrice;

    // Surface
    if (minLivingArea != null) params['minLivingArea'] = minLivingArea;
    if (maxLivingArea != null) params['maxLivingArea'] = maxLivingArea;

    return params;
  }

  static PropertyFilterDto fromPropertyTypes({
    required int page,
    required int pageSize,
    String? search,
    PropertyStatus? status,
    TransactionType? transactionType,
    List<PropertyType>? propertyTypes,
    String? agencyId,
    double? minPrice,
    double? maxPrice,
    String? city,
    int? minRooms,
    int? minBedrooms,
    double? minArea,
    PropertyType? propertyType,
  }) {
    // Si propertyType est fourni, l'ajouter à la liste
    final types = propertyTypes ?? [];
    if (propertyType != null && !types.contains(propertyType)) {
      types.add(propertyType);
    }

    return PropertyFilterDto(
      page: page,
      pageSize: pageSize,
      search: search,
      status: status,
      transactionType: transactionType,
      agencyId: agencyId,
      city: city,
      minPrice: minPrice,
      maxPrice: maxPrice,
      minBedrooms: minBedrooms,
      minRooms: minRooms,
      minLivingArea: minArea,
      apartment: types.contains(PropertyType.apartment),
      house: types.contains(PropertyType.house),
      land: types.contains(PropertyType.land),
      commercial: types.contains(PropertyType.commercial),
      parking: types.contains(PropertyType.parking),
      building: types.contains(PropertyType.building),
      office: types.contains(PropertyType.office),
      other: types.contains(PropertyType.other),
    );
  }

  /// Mappe les valeurs TransactionType du frontend vers celles attendues par le backend C#
  String _mapTransactionType(TransactionType type) {
    switch (type) {
      case TransactionType.sale:
        return 'Sale';
      case TransactionType.rental:
        return 'Rental';
      case TransactionType.lifeAnnuity:
        return 'LifeAnnuity';
      case TransactionType.bareOwnership:
        return 'BareOwnership';
      case TransactionType.usufructSale:
        return 'UsufructSale';
    }
  }

  /// Mappe les valeurs PropertyStatus du frontend vers celles attendues par le backend C#
  String _mapPropertyStatus(PropertyStatus status) {
    switch (status) {
      case PropertyStatus.available:
        return 'Available';
      case PropertyStatus.underOffer:
        return 'UnderOffer';
      case PropertyStatus.sold:
        return 'Sold';
      case PropertyStatus.rented:
        return 'Rented';
      case PropertyStatus.archived:
        return 'Archived';
      case PropertyStatus.withdrawn:
        return 'Withdrawn';
    }
  }
}
