import '../../domain/entities/document_generation_result.dart';

class DocumentGenerationResultModel extends DocumentGenerationResult {
  DocumentGenerationResultModel({
    required super.documentId,
    required super.status,
    super.fileUrl,
    super.errorMessage,
    super.fileName,
    required super.fileSize,
  });

  factory DocumentGenerationResultModel.fromJson(Map<String, dynamic> json) {
    return DocumentGenerationResultModel(
      documentId: json['documentId']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      fileUrl: json['fileUrl']?.toString(),
      errorMessage: json['errorMessage']?.toString(),
      fileName: json['fileName']?.toString(),
      fileSize: (json['fileSize'] as num?)?.toInt() ?? 0,
    );
  }
}
