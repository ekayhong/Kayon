/// Template upload file - Domain layer
library;

class TemplateUploadFile {
  final String name;
  final List<int>? bytes;
  final String? path;

  TemplateUploadFile({required this.name, this.bytes, this.path});
}
