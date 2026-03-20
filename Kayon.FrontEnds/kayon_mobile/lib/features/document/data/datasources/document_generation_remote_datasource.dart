import '../../../../core/services/dio_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/document_generation_result_model.dart';

class DocumentGenerationRemoteDatasource {
  final DioService dioService;

  DocumentGenerationRemoteDatasource(this.dioService);

  Future<DocumentGenerationResultModel> generateDocument({
    required String templateId,
    required Map<String, dynamic> data,
    String? propertyId,
    String? ownerId,
    String? outputFileName,
  }) async {
    try {
      final payload = {
        'templateId': templateId,
        'data': data,
        if (propertyId != null && propertyId.isNotEmpty)
          'propertyId': propertyId,
        if (ownerId != null && ownerId.isNotEmpty) 'ownerId': ownerId,
        if (outputFileName != null && outputFileName.isNotEmpty)
          'outputFileName': outputFileName,
      };

      final response = await dioService.documentsClient.post(
        ApiConstants.documentGenerateEndpoint,
        data: payload,
      );

      final dataPayload = _unwrapData(response.data);
      if (dataPayload is Map<String, dynamic>) {
        return DocumentGenerationResultModel.fromJson(dataPayload);
      }

      throw Exception('Invalid generation response');
    } catch (e) {
      throw Exception('Error generating document: $e');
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
}
