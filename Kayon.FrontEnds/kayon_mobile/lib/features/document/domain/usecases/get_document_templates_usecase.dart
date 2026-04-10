import '../entities/document_template.dart';
import '../repositories/document_template_repository.dart';

class GetDocumentTemplatesUseCase {
  final DocumentTemplateRepository repository;

  GetDocumentTemplatesUseCase(this.repository);

  Future<List<DocumentTemplate>> call() {
    return repository.getTemplates();
  }
}
