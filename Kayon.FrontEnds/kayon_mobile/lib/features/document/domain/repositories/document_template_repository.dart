import '../entities/document_template.dart';
import '../entities/template_upload_file.dart';
import '../../../property/domain/entities/property.dart';

abstract class DocumentTemplateRepository {
  Future<List<DocumentTemplate>> getTemplates();
  Future<DocumentTemplate> getTemplateById(String id);
  Future<String> uploadTemplate({
    required String name,
    required DocumentTemplateCategory category,
    required TemplateUploadFile file,
    String? description,
    String type = 'poster',
    PropertyType? propertyType,
    TransactionType? transactionType,
  });
  Future<DocumentTemplate> updateTemplate({
    required String id,
    required String name,
    required DocumentTemplateCategory category,
    String? description,
    String type = 'poster',
    PropertyType? propertyType,
    TransactionType? transactionType,
  });
  Future<DocumentTemplate> updateTemplateHtmlContent({
    required String templateId,
    required TemplateUploadFile file,
  });
  Future<void> deleteTemplate(String id);
}
