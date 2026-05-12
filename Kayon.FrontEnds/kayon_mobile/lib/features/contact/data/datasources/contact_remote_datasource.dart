import 'package:dio/dio.dart';
import '../models/contact_model.dart';

class ContactRemoteDataSource {
  final Dio dio;

  ContactRemoteDataSource(this.dio);

  static final RegExp _mongoObjectIdPattern = RegExp(r'^[a-fA-F0-9]{24}$');

  Future<String> reserveContactReference({required String agencyId}) async {
    try {
      final response = await dio.get(
        '/contacts/preview-reference',
        queryParameters: {'agencyId': agencyId},
      );

      final data = response.data;
      if (data is Map && data['contactCode'] is String) {
        return data['contactCode'] as String;
      }

      throw Exception(
        'Réponse API invalide pour la prévisualisation de référence',
      );
    } catch (e) {
      throw Exception('Erreur prévisualisation référence contact: $e');
    }
  }

  Future<Map<String, dynamic>> getContacts({
    String? contactType,
    List<String>? roles,
    String? relationStatus,
    List<String>? tags,
    String? search,
    String? agencyId, // Ajout du paramètre agencyId
    int page = 1,
    int pageSize = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'pageSize': pageSize,
      'compact': true,
    };

    if (contactType != null && contactType.isNotEmpty) {
      queryParams['contactType'] = contactType;
    } else if (roles != null && roles.isNotEmpty) {
      queryParams['roles'] = roles;
    }
    if (relationStatus != null) {
      queryParams['relationStatus'] = relationStatus;
    }
    if (tags != null && tags.isNotEmpty) {
      queryParams['tags'] = tags;
    }
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    if (agencyId != null && agencyId.isNotEmpty) {
      queryParams['agencyId'] = agencyId; // Ajout du filtre agencyId
    }

    final response = await dio.get('/contacts', queryParameters: queryParams);

    // Si la réponse est une liste directement
    if (response.data is List) {
      return {
        'items': response.data,
        'totalCount': (response.data as List).length,
      };
    }

    // Si c'est un objet avec items
    if (response.data is Map) {
      final data = response.data as Map<String, dynamic>;

      // Vérifier différentes structures possibles
      if (data.containsKey('items')) {
        return data;
      } else if (data.containsKey('Items')) {
        return {
          'items': data['Items'],
          'totalCount': data['TotalCount'] ?? (data['Items'] as List).length,
        };
      } else if (data.containsKey('data')) {
        return {
          'items': data['data'],
          'totalCount': data['totalCount'] ?? (data['data'] as List).length,
        };
      }
    }

    return response.data;
  }

  Future<ContactModel> getContactById(String id) async {
    final response = await dio.get('/contacts/$id');
    return ContactModel.fromJson(response.data);
  }

  Future<ContactModel> createContact(Map<String, dynamic> data) async {
    try {
      final response = await dio.post('/contacts', data: data);
      return ContactModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ContactModel> updateContact(
    String id,
    Map<String, dynamic> data,
  ) async {
    if (!_mongoObjectIdPattern.hasMatch(id)) {
      throw Exception('Id contact invalide.');
    }

    try {
      final response = await dio.put('/contacts/$id', data: data);

      if (response.data is Map<String, dynamic>) {
        return ContactModel.fromJson(response.data as Map<String, dynamic>);
      }

      throw Exception(
        'Réponse API invalide lors de la modification du contact.',
      );
    } catch (e) {
      if (e is DioException && e.response != null) {}
      rethrow;
    }
  }

  Future<void> deleteContact(String id) async {
    await dio.delete('/contacts/$id');
  }

  Future<void> addInteraction(String id, Map<String, dynamic> data) async {
    await dio.post('/contacts/$id/interactions', data: data);
  }

  Future<void> deleteInteraction(String id, int interactionIndex) async {
    await dio.delete('/contacts/$id/interactions/$interactionIndex');
  }
}
