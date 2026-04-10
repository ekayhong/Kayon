import '../../domain/entities/document_generation_result.dart';
import '../../domain/repositories/document_generation_repository.dart';
import '../datasources/document_generation_remote_datasource.dart';

class DocumentGenerationRepositoryImpl implements DocumentGenerationRepository {
  final DocumentGenerationRemoteDatasource remoteDatasource;

  DocumentGenerationRepositoryImpl(this.remoteDatasource);

  @override
  Future<DocumentGenerationResult> generateDocument({
    required String templateId,
    required Map<String, dynamic> data,
    String? propertyId,
    String? ownerId,
    String? outputFileName,
  }) async {
    return await remoteDatasource.generateDocument(
      templateId: templateId,
      data: data,
      propertyId: propertyId,
      ownerId: ownerId,
      outputFileName: outputFileName,
    );
  }
}
