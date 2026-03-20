import 'package:kayon_mobile/features/agency/data/agency_remote_datasource.dart';
import 'package:kayon_mobile/features/agency/domain/entities/address.dart';
import 'package:kayon_mobile/core/pagination/pagination_models.dart';

/// Classe simple pour pagination (ne dérive pas de domain Agency)
class PaginationAgency {
  final String id;
  final String name;
  final String? description;
  final String? phone;
  final String? email;
  final String? website;
  final String? logo;
  final Address? address;
  final int? propertiesCount;
  final DateTime createdAt;

  PaginationAgency({
    required this.id,
    required this.name,
    this.description,
    this.phone,
    this.email,
    this.website,
    this.logo,
    this.address,
    this.propertiesCount,
    required this.createdAt,
  });
}

/// Datasource for paginated agency requests
class AgencyPaginatedDatasource
    implements PaginatedDatasource<PaginationAgency> {
  final AgencyRemoteDatasource _remoteDatasource;

  AgencyPaginatedDatasource(this._remoteDatasource);

  @override
  Future<PaginatedResponse<PaginationAgency>> getPage(
    PaginationParams params,
  ) async {
    try {
      // Appeler la datasource distante
      final response = await _remoteDatasource.fetchAgencies(
        page: params.page,
        pageSize: params.pageSize,
        search: params.search,
      );

      // Parser la réponse (peut être une liste ou un objet avec pagination)
      List<dynamic> agencyList = [];
      int totalItems = 0;
      int totalPages = 1;

      if (response is List) {
        agencyList = response;
        totalItems = response.length;
        totalPages = (totalItems / params.pageSize).ceil();
      } else if (response is Map && response.containsKey('data')) {
        agencyList = response['data'] as List? ?? [];
        totalItems = response['totalItems'] as int? ?? agencyList.length;
        totalPages =
            response['totalPages'] as int? ??
            (totalItems / params.pageSize).ceil();
      }

      final hasNextPage = params.page < totalPages;

      // Mapper les agences
      final mappedAgencies = agencyList
          .map((a) => _mapToAgency(a))
          .whereType<PaginationAgency>()
          .toList();

      return PaginatedResponse<PaginationAgency>(
        data: mappedAgencies,
        currentPage: params.page,
        totalPages: totalPages,
        pageSize: params.pageSize,
        totalItems: totalItems,
        hasNextPage: hasNextPage,
      );
    } catch (e, st) {
      throw Exception('Failed to get paginated agencies: $e\n$st');
    }
  }

  /// Mappe un objet agency à PaginationAgency
  PaginationAgency? _mapToAgency(dynamic item) {
    try {
      if (item is Map<String, dynamic>) {
        return PaginationAgency(
          id: item['id'] ?? '',
          name: item['name'] ?? item['legalName'] ?? 'Agence sans nom',
          description: item['description'],
          phone: item['phone'],
          email: item['email'],
          website: item['website'],
          logo: item['logo'],
          address: _mapToAddress(item['address'] ?? {}),
          propertiesCount: _toInt(item['propertiesCount']),
          createdAt: _parseDateTime(item['createdAt']),
        );
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  /// Mappe adresse en Address
  Address? _mapToAddress(dynamic address) {
    if (address is Map<String, dynamic>) {
      return Address(
        street: address['street'],
        postalCode: address['postalCode'],
        city: address['city'],
        country: address['country'],
        streetNumber: address['streetNumber'],
        streetType: address['streetType'],
        region: address['region'],
        countryCode: address['countryCode'],
      );
    }
    return null;
  }

  // Utilitaires
  int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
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
}
