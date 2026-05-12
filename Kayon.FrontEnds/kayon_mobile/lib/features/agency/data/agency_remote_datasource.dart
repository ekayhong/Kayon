import 'package:dio/dio.dart';
import '../domain/entities/address.dart';

class AgencyRemoteDatasource {
  final Dio dio;
  AgencyRemoteDatasource(this.dio);

  Map<String, dynamic> _extractAgencyPayload(dynamic data) {
    if (data is Map) {
      final normalized = <String, dynamic>{};
      data.forEach((key, value) {
        normalized[key.toString()] = value;
      });

      final nested = normalized['data'];
      if (nested is Map) {
        final nestedNormalized = <String, dynamic>{};
        nested.forEach((key, value) {
          nestedNormalized[key.toString()] = value;
        });
        return nestedNormalized;
      }

      return normalized;
    }

    throw Exception('Invalid agency response format');
  }

  Future<dynamic> fetchAgencies({
    int page = 1,
    int pageSize = 20,
    String? search,
  }) async {
    final response = await dio.get(
      '/agencies',
      queryParameters: {
        'page': page.toString(),
        'pageSize': pageSize.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to load agencies');
    }
    return response.data;
  }

  Future<Agency> fetchAgency(String id) async {
    final response = await dio.get('/agencies/$id');
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to load agency');
    }
    return Agency.fromJson(_extractAgencyPayload(response.data));
  }

  Future<String> reserveNextAgencyCode() async {
    final response = await dio.post('/agencies/reserve-code');
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to reserve agency code');
    }

    final payload = _extractAgencyPayload(response.data);
    final code = payload['code'] as String?;
    if (code == null || code.trim().isEmpty) {
      throw Exception('Agency code missing from response');
    }

    return code;
  }

  Future<Agency> createAgency(Agency agency) async {
    final response = await dio.post('/agencies', data: agency.toJson());
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to create agency');
    }
    // Retourner l'agence créée (avec le code généré par le backend)
    final createdAgency = Agency.fromJson(_extractAgencyPayload(response.data));

    // Fallback robuste: si le code n'est pas présent dans la réponse POST,
    // recharger l'agence créée depuis l'API.
    if (createdAgency.code.trim().isEmpty && createdAgency.id.isNotEmpty) {
      try {
        return await fetchAgency(createdAgency.id);
      } catch (_) {
        return createdAgency;
      }
    }

    return createdAgency;
  }

  Future<void> updateAgency(Agency agency) async {
    final response = await dio.put(
      '/agencies/${agency.id}',
      data: agency.toJson(),
    );
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Failed to update agency');
    }
  }

  Future<void> deleteAgency(String id) async {
    final response = await dio.delete('/agencies/$id');
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Failed to delete agency');
    }
  }
}
