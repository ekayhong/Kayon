import '../entities/document_generation_result.dart';
import '../repositories/document_generation_repository.dart';

class GenerateDocumentUseCase {
  final DocumentGenerationRepository repository;

  GenerateDocumentUseCase(this.repository);

  Future<DocumentGenerationResult> call({
    required String templateId,
    required Map<String, dynamic> data,
    String? propertyId,
    String? ownerId,
    String? outputFileName,
  }) {
    return repository.generateDocument(
      templateId: templateId,
      data: data,
      propertyId: propertyId,
      ownerId: ownerId,
      outputFileName: outputFileName,
    );
  }
}
