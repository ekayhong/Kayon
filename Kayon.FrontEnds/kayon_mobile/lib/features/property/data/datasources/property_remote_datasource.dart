import 'package:dio/dio.dart';
import '../models/property_model.dart';
import '../models/property_list_item_model.dart';
import '../models/property_filter_dto.dart';

class PropertyRemoteDatasource {
  final Dio dio;

  PropertyRemoteDatasource(this.dio);

  Future<Map<String, dynamic>> getProperties(PropertyFilterDto filter) async {
    try {
      final queryParams = _normalizeQueryParams(filter.toQueryParams());
      queryParams['compact'] = true;

      final response = await dio.get(
        '/properties',
        queryParameters: queryParams,
      );

      final data = response.data;
      List<PropertyListItemModel> properties = [];
      int totalCount = 0;

      if (data is List) {
        properties = data
            .map((p) => PropertyListItemModel.fromJson(p))
            .toList();
        totalCount = properties.length;
      } else if (data is Map && data.containsKey('data')) {
        final dataField = data['data'];
        if (dataField is List) {
          properties = dataField
              .map((p) => PropertyListItemModel.fromJson(p))
              .toList();
          totalCount = properties.length;
        } else if (dataField is Map && dataField.containsKey('items')) {
          properties = ((dataField['items'] ?? []) as List)
              .map((p) => PropertyListItemModel.fromJson(p))
              .toList();
          totalCount = dataField['totalCount'] ?? properties.length;
        }
      } else if (data is Map &&
          (data.containsKey('items') || data.containsKey('Items'))) {
        final itemsKey = data.containsKey('items') ? 'items' : 'Items';
        final totalCountKey = data.containsKey('totalCount')
            ? 'totalCount'
            : 'TotalCount';
        properties = ((data[itemsKey] ?? []) as List)
            .map((p) => PropertyListItemModel.fromJson(p))
            .toList();
        totalCount = data[totalCountKey] ?? properties.length;
      }

      return {'properties': properties, 'totalCount': totalCount};
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final details = e.response?.data;
      throw Exception(
        'Erreur API propriétés (status: ${status ?? 'n/a'}): ${details ?? e.message}',
      );
    } catch (e) {
      throw Exception('Erreur chargement propriétés: $e');
    }
  }

  Map<String, dynamic> _normalizeQueryParams(Map<String, dynamic> params) {
    final normalized = Map<String, dynamic>.from(params);

    if (normalized.containsKey('transactionType')) {
      normalized['transactionType'] = _normalizeTransactionType(
        normalized['transactionType'],
      );
    }

    if (normalized.containsKey('status')) {
      normalized['status'] = _normalizeStatus(normalized['status']);
    }

    return normalized;
  }

  String? _normalizeTransactionType(dynamic value) {
    if (value == null) return null;

    String? mapIndexToTransactionType(int index) {
      switch (index) {
        case 0:
          return 'Sale';
        case 1:
          return 'Rental';
        case 2:
          return 'LifeAnnuity';
        case 3:
          return 'BareOwnership';
        case 4:
          return 'UsufructSale';
        default:
          return null;
      }
    }

    if (value is int) {
      return mapIndexToTransactionType(value);
    }

    final text = value.toString().trim();
    final numeric = int.tryParse(text);
    if (numeric != null) {
      return mapIndexToTransactionType(numeric);
    }

    final lower = text.toLowerCase();

    if (lower == 'sale' || lower == 'transactiontype.sale') return 'Sale';
    if (lower == 'rental' ||
        lower == 'rent' ||
        lower == 'transactiontype.rental') {
      return 'Rental';
    }
    if (lower == 'lifeannuity' || lower == 'transactiontype.lifeannuity') {
      return 'LifeAnnuity';
    }
    if (lower == 'bareownership' || lower == 'transactiontype.bareownership') {
      return 'BareOwnership';
    }
    if (lower == 'usufructsale' || lower == 'transactiontype.usufructsale') {
      return 'UsufructSale';
    }

    return text;
  }

  String? _normalizeStatus(dynamic value) {
    if (value == null) return null;

    if (value is int) {
      switch (value) {
        case 0:
          return 'Available';
        case 1:
          return 'UnderOffer';
        case 2:
          return 'Sold';
        case 3:
          return 'Rented';
        case 4:
          return 'Archived';
        case 5:
          return 'Withdrawn';
        default:
          return null;
      }
    }

    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return text;
  }

  Future<PropertyModel> getPropertyById(String id) async {
    try {
      final response = await dio.get('/properties/$id');
      if (response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data.containsKey('data')) {
          return PropertyModel.fromJson(data['data']);
        }
        return PropertyModel.fromJson(data);
      } else {
        throw Exception('Failed to load property: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading property: $e');
    }
  }

  Future<PropertyModel> createProperty(PropertyModel property) async {
    try {
      final response = await dio.post('/properties', data: property.toJson());
      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data;
        if (data is Map && data.containsKey('data')) {
          return PropertyModel.fromJson(data['data']);
        }
        return PropertyModel.fromJson(data);
      } else {
        throw Exception('Failed to create property: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception(_extractApiError(e));
    }
  }

  Future<String> reservePropertyReference({
    required String agencyId,
    required int propertyType,
    required int transactionType,
  }) async {
    try {
      final response = await dio.get(
        '/properties/preview-reference',
        queryParameters: {
          'agencyId': agencyId,
          'propertyType': propertyType,
          'transactionType': transactionType,
        },
      );

      final data = response.data;
      if (data is Map && data['propertyCode'] is String) {
        return data['propertyCode'] as String;
      }

      throw Exception(
        'Réponse API invalide pour la prévisualisation de référence',
      );
    } catch (e) {
      throw Exception('Erreur prévisualisation référence bien: $e');
    }
  }

  Future<PropertyModel> updateProperty(
    String id,
    PropertyModel property,
  ) async {
    try {
      final response = await dio.put(
        '/properties/$id',
        data: property.toJson(),
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        if (response.statusCode == 204) {
          final refreshed = await dio.get('/properties/$id');
          final data = refreshed.data;
          if (data is Map && data.containsKey('data')) {
            return PropertyModel.fromJson(data['data']);
          }
          return PropertyModel.fromJson(data);
        }
        final data = response.data;
        if (data is Map && data.containsKey('data')) {
          return PropertyModel.fromJson(data['data']);
        }
        return PropertyModel.fromJson(data);
      } else {
        throw Exception('Failed to update property: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception(_extractApiError(e));
    }
  }

  Future<void> deleteProperty(String id) async {
    try {
      final response = await dio.delete('/properties/$id');
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete property: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting property: $e');
    }
  }

  static String _extractApiError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      if (data['errors'] is Map) {
        final errors = data['errors'] as Map;
        final messages = errors.values
            .expand((v) => v is List ? v : [v])
            .map((v) => v.toString())
            .join('\n');
        if (messages.isNotEmpty) return messages;
      }
      final msg = data['message'] ?? data['title'];
      if (msg != null) return msg.toString();
    }
    return e.message ?? 'Erreur réseau (${e.response?.statusCode})';
  }
}
