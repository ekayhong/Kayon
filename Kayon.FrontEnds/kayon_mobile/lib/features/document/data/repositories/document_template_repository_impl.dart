import '../../domain/entities/document_template.dart';
import '../../domain/entities/template_upload_file.dart';
import '../../domain/repositories/document_template_repository.dart';
import '../../../property/domain/entities/property.dart';
import '../datasources/document_template_remote_datasource.dart';

class DocumentTemplateRepositoryImpl implements DocumentTemplateRepository {
  final DocumentTemplateRemoteDatasource remoteDatasource;

  DocumentTemplateRepositoryImpl(this.remoteDatasource);

  @override
  Future<List<DocumentTemplate>> getTemplates() async {
    return await remoteDatasource.getTemplates();
  }

  @override
  Future<DocumentTemplate> getTemplateById(String id) async {
    return await remoteDatasource.getTemplateById(id);
  }

  @override
  Future<String> uploadTemplate({
    required String name,
    required DocumentTemplateCategory category,
    required TemplateUploadFile file,
    String? description,
    String type = 'poster',
    PropertyType? propertyType,
    TransactionType? transactionType,
  }) async {
    return await remoteDatasource.uploadTemplate(
      name: name,
      category: category,
      file: file,
      description: description,
      type: type,
      propertyType: propertyType,
      transactionType: transactionType,
    );
  }

  @override
  Future<DocumentTemplate> updateTemplate({
    required String id,
    required String name,
    required DocumentTemplateCategory category,
    String? description,
    String type = 'poster',
    PropertyType? propertyType,
    TransactionType? transactionType,
  }) async {
    return await remoteDatasource.updateTemplate(
      id: id,
      name: name,
      category: category,
      description: description,
      type: type,
      propertyType: propertyType,
      transactionType: transactionType,
    );
  }

  @override
  Future<DocumentTemplate> updateTemplateHtmlContent({
    required String templateId,
    required TemplateUploadFile file,
  }) async {
    return await remoteDatasource.updateTemplateHtmlContent(
      templateId: templateId,
      file: file,
    );
  }

  @override
  Future<void> deleteTemplate(String id) async {
    await remoteDatasource.deleteTemplate(id);
  }
}
