import '../entities/document_template.dart';
import '../entities/template_upload_file.dart';
import '../repositories/document_template_repository.dart';

/// Use case pour mettre à jour le contenu HTML d'un template existant
class UpdateTemplateHtmlContentUseCase {
  final DocumentTemplateRepository repository;

  UpdateTemplateHtmlContentUseCase(this.repository);

  /// Met à jour le contenu HTML d'un template
  ///
  /// [templateId] - ID du template à mettre à jour
  /// [file] - Nouveau fichier HTML
  ///
  /// Returns le template mis à jour
  Future<DocumentTemplate> call({
    required String templateId,
    required TemplateUploadFile file,
  }) {
    return repository.updateTemplateHtmlContent(
      templateId: templateId,
      file: file,
    );
  }
}
