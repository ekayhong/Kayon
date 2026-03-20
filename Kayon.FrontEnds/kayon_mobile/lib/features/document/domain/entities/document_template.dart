/// Document template entity - Domain layer
library;

class DocumentTemplate {
  final String id;
  final String name;
  final String? description;
  final DocumentTemplateCategory category;
  final String type;
  final String fileUrl;
  final int fileSize;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int version;
  final bool isActive;

  DocumentTemplate({
    required this.id,
    required this.name,
    this.description,
    required this.category,
    required this.type,
    required this.fileUrl,
    required this.fileSize,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
    required this.isActive,
  });
}

enum DocumentTemplateCategory {
  mandats,
  baux,
  locataireGarant,
  transaction,
  gestionFinanciere,
  conformiteAnnexes,
}

extension DocumentTemplateCategoryX on DocumentTemplateCategory {
  String get label {
    switch (this) {
      case DocumentTemplateCategory.mandats:
        return 'Mandats';
      case DocumentTemplateCategory.baux:
        return 'Baux';
      case DocumentTemplateCategory.locataireGarant:
        return 'Locataire / garant';
      case DocumentTemplateCategory.transaction:
        return 'Transaction';
      case DocumentTemplateCategory.gestionFinanciere:
        return 'Gestion financiere';
      case DocumentTemplateCategory.conformiteAnnexes:
        return 'Conformite / annexes';
    }
  }

  String get apiValue {
    switch (this) {
      case DocumentTemplateCategory.mandats:
        return 'Mandats';
      case DocumentTemplateCategory.baux:
        return 'Baux';
      case DocumentTemplateCategory.locataireGarant:
        return 'LocataireGarant';
      case DocumentTemplateCategory.transaction:
        return 'Transaction';
      case DocumentTemplateCategory.gestionFinanciere:
        return 'GestionFinanciere';
      case DocumentTemplateCategory.conformiteAnnexes:
        return 'ConformiteAnnexes';
    }
  }

  static DocumentTemplateCategory fromApi(String value) {
    switch (value) {
      case 'Mandats':
        return DocumentTemplateCategory.mandats;
      case 'Baux':
        return DocumentTemplateCategory.baux;
      case 'LocataireGarant':
        return DocumentTemplateCategory.locataireGarant;
      case 'Transaction':
        return DocumentTemplateCategory.transaction;
      case 'GestionFinanciere':
        return DocumentTemplateCategory.gestionFinanciere;
      case 'ConformiteAnnexes':
        return DocumentTemplateCategory.conformiteAnnexes;
      default:
        return DocumentTemplateCategory.mandats;
    }
  }

  bool get requiresProperty {
    switch (this) {
      case DocumentTemplateCategory.mandats:
      case DocumentTemplateCategory.baux:
      case DocumentTemplateCategory.locataireGarant:
      case DocumentTemplateCategory.transaction:
      case DocumentTemplateCategory.gestionFinanciere:
      case DocumentTemplateCategory.conformiteAnnexes:
        return true;
    }
  }
}
