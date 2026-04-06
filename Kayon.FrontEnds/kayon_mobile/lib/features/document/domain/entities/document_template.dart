/// Document template entity - Domain layer
library;

import '../../../property/domain/entities/property.dart';

class DocumentTemplate {
  final String id;
  final String name;
  final String? description;
  final DocumentTemplateCategory category;
  final String type;
  final PropertyType? propertyType;
  final TransactionType? transactionType;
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
    this.propertyType,
    this.transactionType,
    required this.fileUrl,
    required this.fileSize,
    required this.createdAt,
    required this.updatedAt,
    required this.version,
    required this.isActive,
  });
}

PropertyType? propertyTypeFromApi(String? value) {
  if (value == null || value.trim().isEmpty) {
    return null;
  }

  switch (value.trim().toLowerCase()) {
    case 'apartment':
      return PropertyType.apartment;
    case 'house':
      return PropertyType.house;
    case 'land':
      return PropertyType.land;
    case 'commercial':
      return PropertyType.commercial;
    case 'parking':
      return PropertyType.parking;
    case 'building':
      return PropertyType.building;
    case 'office':
      return PropertyType.office;
    case 'other':
      return PropertyType.other;
    default:
      return null;
  }
}

TransactionType? transactionTypeFromApi(String? value) {
  if (value == null || value.trim().isEmpty) {
    return null;
  }

  switch (value.trim().toLowerCase()) {
    case 'sale':
      return TransactionType.sale;
    case 'rental':
      return TransactionType.rental;
    case 'lifeannuity':
      return TransactionType.lifeAnnuity;
    case 'bareownership':
      return TransactionType.bareOwnership;
    case 'usufructsale':
      return TransactionType.usufructSale;
    default:
      return null;
  }
}

String? propertyTypeToApi(PropertyType? value) {
  switch (value) {
    case PropertyType.apartment:
      return 'Apartment';
    case PropertyType.house:
      return 'House';
    case PropertyType.land:
      return 'Land';
    case PropertyType.commercial:
      return 'Commercial';
    case PropertyType.parking:
      return 'Parking';
    case PropertyType.building:
      return 'Building';
    case PropertyType.office:
      return 'Office';
    case PropertyType.other:
      return 'Other';
    case null:
      return null;
  }
}

String? transactionTypeToApi(TransactionType? value) {
  switch (value) {
    case TransactionType.sale:
      return 'Sale';
    case TransactionType.rental:
      return 'Rental';
    case TransactionType.lifeAnnuity:
      return 'LifeAnnuity';
    case TransactionType.bareOwnership:
      return 'BareOwnership';
    case TransactionType.usufructSale:
      return 'UsufructSale';
    case null:
      return null;
  }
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
