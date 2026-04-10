/// Document generation result - Domain layer
library;

class DocumentGenerationResult {
  final String documentId;
  final String status;
  final String? fileUrl;
  final String? errorMessage;
  final String? fileName;
  final int fileSize;

  DocumentGenerationResult({
    required this.documentId,
    required this.status,
    this.fileUrl,
    this.errorMessage,
    this.fileName,
    required this.fileSize,
  });
}
