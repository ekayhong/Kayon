import 'package:kayon_mobile/features/property/data/datasources/property_remote_datasource.dart';
import 'package:kayon_mobile/features/property/data/models/property_filter_dto.dart';
import 'package:kayon_mobile/features/property/data/models/property_list_item_model.dart';
import 'package:kayon_mobile/features/property/domain/entities/property.dart';
import 'package:kayon_mobile/core/pagination/pagination_models.dart';
import 'package:kayon_mobile/core/utils/media_url_utils.dart';

/// Datasource for paginated property requests
/// Adapts PropertyRemoteDatasource to PaginatedDatasource interface
class PropertyPaginatedDatasource implements PaginatedDatasource<Property> {
  final PropertyRemoteDatasource _remoteDatasource;

  PropertyPaginatedDatasource(this._remoteDatasource);

  @override
  Future<PaginatedResponse<Property>> getPage(PaginationParams params) async {
    try {
      // Créer un PropertyFilterDto à partir des paramètres de pagination
      final filter = PropertyFilterDto(
        page: params.page,
        pageSize: params.pageSize,
        search: params.search,
        status: _extractStatus(params.filters, 'status'),
        transactionType: _extractTransactionType(
          params.filters,
          'transactionType',
        ),
        agencyId: _extractString(params.filters, 'agencyId'),
        city: _extractString(params.filters, 'city'),
        minPrice: _extractFilterAsDouble(params.filters, 'minPrice'),
        maxPrice: _extractFilterAsDouble(params.filters, 'maxPrice'),
        minLivingArea: _extractFilterAsDouble(params.filters, 'minLivingArea'),
        minRooms: _extractFilterAsInt(params.filters, 'minRooms'),
        minBedrooms: _extractFilterAsInt(params.filters, 'minBedrooms'),
      );

      // Appeler la datasource distante
      final result = await _remoteDatasource.getProperties(filter);

      // Extraire les propriétés
      final properties = (result['properties'] as List?)?.cast() ?? [];
      final totalItems = result['totalCount'] as int? ?? properties.length;

      // Calculer le nombre total de pages
      final totalPages = (totalItems / params.pageSize).ceil();
      final hasNextPage = params.page < totalPages;

      // Mapper PropertyListItemModel en Property
      final mappedProperties = properties
          .map((p) => _mapToProperty(p))
          .whereType<Property>()
          .toList();

      return PaginatedResponse<Property>(
        data: mappedProperties,
        currentPage: params.page,
        totalPages: totalPages,
        pageSize: params.pageSize,
        totalItems: totalItems,
        hasNextPage: hasNextPage,
      );
    } catch (e, st) {
      throw Exception('Failed to get paginated properties: $e\n$st');
    }
  }

  /// Mappe un objet PropertyListItemModel en Property
  Property? _mapToProperty(dynamic item) {
    try {
      if (item is PropertyListItemModel) {
        final transactionType = _parseTransactionType(item.transactionType);
        final price = item.price;

        return Property(
          id: item.id,
          propertyType: _parsePropertyType(item.propertyType),
          transactionType: transactionType,
          status: _parsePropertyStatus(item.status),
          title: item.title,
          description: null,
          netSellerPrice: transactionType == TransactionType.rental
              ? null
              : price,
          monthlyRent: transactionType == TransactionType.rental ? price : null,
          livingArea: item.livingArea,
          landArea: item.landArea,
          roomsCount: item.roomsCount,
          bedroomsCount: item.bedroomsCount,
          potentialProspectsCount: item.potentialProspectsCount,
          address: PropertyAddress(
            street: null,
            postalCode: item.postalCode,
            city: item.city,
            district: null,
            country: null,
          ),
          negotiatorUserId: item.agencyId ?? '',
          agencyId: item.agencyId,
          medias: const [],
          roomDetails: const [],
          createdAt: item.createdAt ?? DateTime.now(),
        );
      }

      if (item is Map<String, dynamic>) {
        return Property(
          id: item['id'] ?? '',
          propertyType: _parsePropertyType(item['type']),
          transactionType: _parseTransactionType(item['transactionType']),
          status: _parsePropertyStatus(item['status']),
          title: item['title'] ?? 'Sans titre',
          description: item['description'],
          netSellerPrice: _toDouble(item['price'] ?? item['netSellerPrice']),
          monthlyRent: _toDouble(item['monthlyRent']),
          livingArea: _toDouble(item['livingArea'] ?? item['area']),
          landArea: _toDouble(item['landArea']),
          roomsCount: _toInt(item['roomsCount'] ?? item['rooms']),
          bedroomsCount: _toInt(item['bedroomsCount']),
          potentialProspectsCount: _toInt(
            item['potentialProspectsCount'] ?? item['potentialMatchesCount'],
          ),
          orientation: item['orientation'],
          floor: _toInt(item['floor']),
          address: _mapToPropertyAddress(item['address'] ?? {}),
          negotiatorUserId:
              item['negotiatorUserId'] ??
              item['agent'] ??
              item['agentName'] ??
              '',
          agencyId: item['agencyId'],
          medias: _mapToPropertyMedias(item['medias'] ?? []),
          roomDetails: [],
          createdAt: _parseDateTime(item['createdAt']),
        );
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// Mappe adresse en PropertyAddress
  PropertyAddress _mapToPropertyAddress(dynamic address) {
    if (address is Map<String, dynamic>) {
      return PropertyAddress(
        street: address['street'],
        postalCode: address['postalCode'],
        city: address['city'],
        district: address['district'],
        country: address['country'],
      );
    }
    return PropertyAddress(
      street: null,
      postalCode: null,
      city: null,
      district: null,
      country: null,
    );
  }

  /// Mappe medias en PropertyMedia list
  List<PropertyMedia> _mapToPropertyMedias(List medias) {
    return medias
        .whereType<Map<String, dynamic>>()
        .map(
          (m) => PropertyMedia(
            id: m['id'],
            url: MediaUrlUtils.normalizeForDisplay(m['url']?.toString()),
            type: _parseMediaType(m['type']),
            description: m['description'],
            order: _toInt(m['order']),
          ),
        )
        .toList();
  }

  /// Parse le type de média
  MediaType _parseMediaType(dynamic type) {
    if (type == null) return MediaType.photo;
    final typeStr = type.toString().toLowerCase();
    return MediaType.values.firstWhere(
      (e) => e.name.toLowerCase() == typeStr,
      orElse: () => MediaType.photo,
    );
  }

  // Utilitaires de parsing
  double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  PropertyType _parsePropertyType(dynamic type) {
    if (type == null) return PropertyType.apartment;
    final typeStr = type.toString().toLowerCase();
    return PropertyType.values.firstWhere(
      (e) => e.name.toLowerCase() == typeStr,
      orElse: () => PropertyType.apartment,
    );
  }

  TransactionType _parseTransactionType(dynamic type) {
    if (type == null) return TransactionType.sale;
    final typeStr = type.toString().toLowerCase();
    return TransactionType.values.firstWhere(
      (e) => e.name.toLowerCase() == typeStr,
      orElse: () => TransactionType.sale,
    );
  }

  PropertyStatus _parsePropertyStatus(dynamic status) {
    if (status == null) return PropertyStatus.available;
    final statusStr = status.toString().toLowerCase();
    return PropertyStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == statusStr,
      orElse: () => PropertyStatus.available,
    );
  }

  DateTime _parseDateTime(dynamic date) {
    if (date == null) return DateTime.now();
    if (date is DateTime) return date;
    if (date is String) {
      try {
        return DateTime.parse(date);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  // Utilitaires d'extraction de filtres
  String? _extractString(Map<String, dynamic> filters, String key) {
    final value = filters[key];
    return value is String ? value : null;
  }

  PropertyStatus? _extractStatus(Map<String, dynamic> filters, String key) {
    final value = filters[key];
    if (value == null) return null;
    if (value is PropertyStatus) return value;
    if (value is String) {
      return PropertyStatus.values.firstWhere(
        (e) => e.name.toLowerCase() == value.toLowerCase(),
        orElse: () => PropertyStatus.available,
      );
    }
    return null;
  }

  TransactionType? _extractTransactionType(
    Map<String, dynamic> filters,
    String key,
  ) {
    final value = filters[key];
    if (value == null) return null;
    if (value is TransactionType) return value;
    if (value is String) {
      return TransactionType.values.firstWhere(
        (e) => e.name.toLowerCase() == value.toLowerCase(),
        orElse: () => TransactionType.sale,
      );
    }
    return null;
  }

  double? _extractFilterAsDouble(Map<String, dynamic> filters, String key) {
    final value = filters[key];
    if (value == null) return null;
    return _toDouble(value);
  }

  int? _extractFilterAsInt(Map<String, dynamic> filters, String key) {
    final value = filters[key];
    if (value == null) return null;
    return _toInt(value);
  }
}

/// Extension pour accéder facilement à la première image
extension PropertyImageExtension on Property {
  String? get imageUrl {
    if (medias.isNotEmpty) {
      return medias
          .firstWhere(
            (m) => m.type == MediaType.photo,
            orElse: () => medias.first,
          )
          .url;
    }
    return null;
  }
}
