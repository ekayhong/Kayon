import 'package:dio/dio.dart';

class AddressSuggestion {
  final String label;
  final String? streetNumber;
  final String? street;
  final String? postalCode;
  final String? city;
  final String? cityCode;
  final String? region;
  final String country;
  final String countryCode;
  final double? latitude;
  final double? longitude;

  const AddressSuggestion({
    required this.label,
    this.streetNumber,
    this.street,
    this.postalCode,
    this.city,
    this.cityCode,
    this.region,
    required this.country,
    required this.countryCode,
    this.latitude,
    this.longitude,
  });

  factory AddressSuggestion.fromJson(Map<String, dynamic> json) {
    double? asDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    return AddressSuggestion(
      label: (json['label'] as String?) ?? '',
      streetNumber: json['streetNumber'] as String?,
      street: json['street'] as String?,
      postalCode: json['postalCode'] as String?,
      city: json['city'] as String?,
      cityCode: json['cityCode'] as String?,
      region: json['region'] as String?,
      country: (json['country'] as String?) ?? 'France',
      countryCode: (json['countryCode'] as String?) ?? 'FR',
      latitude: asDouble(json['latitude']),
      longitude: asDouble(json['longitude']),
    );
  }
}

class AddressLookupRemoteDatasource {
  final Dio dio;

  AddressLookupRemoteDatasource(this.dio);

  Future<List<AddressSuggestion>> autocomplete(
    String query, {
    String? city,
    String? postalCode,
    int limit = 8,
  }) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.length < 3) {
      return const [];
    }

    final response = await dio.get(
      '/address/autocomplete',
      queryParameters: {
        'q': trimmedQuery,
        'limit': limit,
        if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
        if (postalCode != null && postalCode.trim().isNotEmpty)
          'postalCode': postalCode.trim(),
      },
    );

    final data = response.data;
    if (data is! Map<String, dynamic>) {
      return const [];
    }

    final rawSuggestions = data['suggestions'];
    if (rawSuggestions is! List) {
      return const [];
    }

    return rawSuggestions
        .whereType<Map<String, dynamic>>()
        .map(AddressSuggestion.fromJson)
        .toList();
  }
}
