import '../../../../core/services/dio_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/document_template.dart';
import '../../domain/entities/template_upload_file.dart';
import '../../../property/domain/entities/property.dart';
import '../models/document_template_model.dart';
import 'package:dio/dio.dart';

class DocumentTemplateRemoteDatasource {
  final DioService dioService;

  DocumentTemplateRemoteDatasource(this.dioService);

  Future<List<DocumentTemplateModel>> getTemplates() async {
    try {
      final response = await dioService.documentsClient.get(
        ApiConstants.documentTemplatesEndpoint,
      );
      final data = _unwrapData(response.data);
      if (data is List) {
        return data.map((t) => DocumentTemplateModel.fromJson(t)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error loading templates: $e');
    }
  }

  Future<DocumentTemplateModel> getTemplateById(String id) async {
    try {
      final response = await dioService.documentsClient.get(
        '${ApiConstants.documentTemplatesEndpoint}/$id',
      );
      final data = _unwrapData(response.data);
      if (data is Map<String, dynamic>) {
        return DocumentTemplateModel.fromJson(data);
      }
      throw Exception('Template not found');
    } catch (e) {
      throw Exception('Error loading template: $e');
    }
  }

  Future<String> uploadTemplate({
    required String name,
    required DocumentTemplateCategory category,
    required TemplateUploadFile file,
    String? description,
    String type = 'poster',
    PropertyType? propertyType,
    TransactionType? transactionType,
  }) async {
    try {
      final multipartFile = await _toMultipartFile(file);
      final formData = FormData.fromMap({
        'name': name,
        'type': type,
        'category': category.apiValue,
        if (propertyTypeToApi(propertyType) != null)
          'propertyType': propertyTypeToApi(propertyType),
        if (transactionTypeToApi(transactionType) != null)
          'transactionType': transactionTypeToApi(transactionType),
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        'htmlFile': multipartFile,
      });

      final response = await dioService.documentsClient.post(
        '${ApiConstants.documentTemplatesEndpoint}/upload',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      final data = _unwrapData(response.data);
      if (data is Map<String, dynamic>) {
        final templateId = data['templateId']?.toString();
        if (templateId != null && templateId.isNotEmpty) {
          return templateId;
        }
      }

      throw Exception('Failed to upload template');
    } on DioException catch (e) {
      // 📋 Extrait l'erreur détaillée du serveur
      final errorMessage = e.response?.data is Map
          ? (e.response?.data['message'] ??
                e.response?.data['errors']?.toString() ??
                e.message)
          : e.message;
      throw Exception(
        'Error uploading template: $errorMessage (Status: ${e.response?.statusCode})',
      );
    } catch (e) {
      throw Exception('Error uploading template: $e');
    }
  }

  Future<DocumentTemplateModel> updateTemplate({
    required String id,
    required String name,
    required DocumentTemplateCategory category,
    String? description,
    String type = 'poster',
    PropertyType? propertyType,
    TransactionType? transactionType,
  }) async {
    try {
      final response = await dioService.documentsClient.put(
        '${ApiConstants.documentTemplatesEndpoint}/$id',
        data: {
          'name': name,
          'description': description,
          'type': type,
          'category': category.apiValue,
          'propertyType': propertyTypeToApi(propertyType),
          'transactionType': transactionTypeToApi(transactionType),
        },
      );

      final data = _unwrapData(response.data);
      if (data is Map<String, dynamic>) {
        return DocumentTemplateModel.fromJson(data);
      }
      throw Exception('Failed to update template');
    } catch (e) {
      throw Exception('Error updating template: $e');
    }
  }

  /// Met à jour le contenu HTML d'un template existant
  Future<DocumentTemplateModel> updateTemplateHtmlContent({
    required String templateId,
    required TemplateUploadFile file,
  }) async {
    try {
      final multipartFile = await _toMultipartFile(file);
      final formData = FormData.fromMap({'htmlFile': multipartFile});

      final response = await dioService.documentsClient.put(
        '${ApiConstants.documentTemplatesEndpoint}/$templateId/html',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      final data = _unwrapData(response.data);
      if (data is Map<String, dynamic>) {
        return DocumentTemplateModel.fromJson(data);
      }

      throw Exception('Failed to update template HTML content');
    } on DioException catch (e) {
      // Extrait l'erreur détaillée du serveur
      final errorMessage = e.response?.data is Map
          ? (e.response?.data['message'] ??
                e.response?.data['errors']?.toString() ??
                e.message)
          : e.message;
      throw Exception(
        'Error updating template HTML: $errorMessage (Status: ${e.response?.statusCode})',
      );
    } catch (e) {
      throw Exception('Error updating template HTML: $e');
    }
  }

  Future<void> deleteTemplate(String id) async {
    try {
      await dioService.documentsClient.delete(
        '${ApiConstants.documentTemplatesEndpoint}/$id',
      );
    } catch (e) {
      throw Exception('Error deleting template: $e');
    }
  }

  dynamic _unwrapData(dynamic payload) {
    if (payload is Map && payload['data'] != null) {
      return payload['data'];
    }
    if (payload is Map && payload['Data'] != null) {
      return payload['Data'];
    }
    return payload;
  }

  Future<MultipartFile> _toMultipartFile(TemplateUploadFile file) async {
    if (file.bytes != null) {
      return MultipartFile.fromBytes(file.bytes!, filename: file.name);
    }

    if (file.path == null || file.path!.isEmpty) {
      throw Exception('File path or bytes is required');
    }

    return MultipartFile.fromFile(file.path!, filename: file.name);
  }
}
