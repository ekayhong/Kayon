import '../../domain/entities/document_template.dart';

class DocumentTemplateModel extends DocumentTemplate {
  DocumentTemplateModel({
    required super.id,
    required super.name,
    super.description,
    required super.category,
    required super.type,
    super.propertyType,
    super.transactionType,
    required super.fileUrl,
    required super.fileSize,
    required super.createdAt,
    required super.updatedAt,
    required super.version,
    required super.isActive,
  });

  factory DocumentTemplateModel.fromJson(Map<String, dynamic> json) {
    final categoryRaw = json['category']?.toString() ?? 'Mandats';
    return DocumentTemplateModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      category: DocumentTemplateCategoryX.fromApi(categoryRaw),
      type: json['type']?.toString() ?? 'poster',
      propertyType: propertyTypeFromApi(json['propertyType']?.toString()),
      transactionType: transactionTypeFromApi(
        json['transactionType']?.toString(),
      ),
      fileUrl: json['fileUrl']?.toString() ?? json['htmlUrl']?.toString() ?? '',
      fileSize: (json['fileSize'] as num?)?.toInt() ?? 0,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
      version: (json['version'] as num?)?.toInt() ?? 1,
      isActive: json['isActive'] == null ? true : json['isActive'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'type': type,
      'category': category.apiValue,
      'propertyType': propertyTypeToApi(propertyType),
      'transactionType': transactionTypeToApi(transactionType),
    };
  }
}
