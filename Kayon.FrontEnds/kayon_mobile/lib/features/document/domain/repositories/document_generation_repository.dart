import '../entities/document_generation_result.dart';

abstract class DocumentGenerationRepository {
  Future<DocumentGenerationResult> generateDocument({
    required String templateId,
    required Map<String, dynamic> data,
    String? propertyId,
    String? ownerId,
    String? outputFileName,
  });
}
