import '../entities/document_template.dart';
import '../repositories/document_template_repository.dart';
import '../../../property/domain/entities/property.dart';

class UpdateDocumentTemplateUseCase {
  final DocumentTemplateRepository repository;

  UpdateDocumentTemplateUseCase(this.repository);

  Future<DocumentTemplate> call({
    required String id,
    required String name,
    required DocumentTemplateCategory category,
    String? description,
    String type = 'poster',
    PropertyType? propertyType,
    TransactionType? transactionType,
  }) {
    return repository.updateTemplate(
      id: id,
      name: name,
      category: category,
      description: description,
      type: type,
      propertyType: propertyType,
      transactionType: transactionType,
    );
  }
}
