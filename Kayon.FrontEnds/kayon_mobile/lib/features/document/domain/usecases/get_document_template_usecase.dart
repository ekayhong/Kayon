import '../entities/document_template.dart';
import '../repositories/document_template_repository.dart';

class GetDocumentTemplateUseCase {
  final DocumentTemplateRepository repository;

  GetDocumentTemplateUseCase(this.repository);

  Future<DocumentTemplate> call(String id) {
    return repository.getTemplateById(id);
  }
}
