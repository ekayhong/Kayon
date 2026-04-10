import '../repositories/document_template_repository.dart';

class DeleteDocumentTemplateUseCase {
  final DocumentTemplateRepository repository;

  DeleteDocumentTemplateUseCase(this.repository);

  Future<void> call(String id) {
    return repository.deleteTemplate(id);
  }
}
