import '../entities/document_template.dart';
import '../entities/template_upload_file.dart';
import '../repositories/document_template_repository.dart';
import '../../../property/domain/entities/property.dart';

class UploadDocumentTemplateUseCase {
  final DocumentTemplateRepository repository;

  UploadDocumentTemplateUseCase(this.repository);

  Future<String> call({
    required String name,
    required DocumentTemplateCategory category,
    required TemplateUploadFile file,
    String? description,
    String type = 'poster',
    PropertyType? propertyType,
    TransactionType? transactionType,
  }) {
    return repository.uploadTemplate(
      name: name,
      category: category,
      file: file,
      description: description,
      type: type,
      propertyType: propertyType,
      transactionType: transactionType,
    );
  }
}
