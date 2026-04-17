import 'package:intl/intl.dart';

class PropertyListItem {
  final String id;
  final String? propertyCode;
  final String title;
  final String? city;
  final String? postalCode;
  final double? price;
  final String? imageUrl;
  final int? bedroomsCount;
  final int? roomsCount;
  final double? livingArea;
  final double? landArea;
  final int? potentialProspectsCount;
  final String transactionType;
  final String? propertyType;
  final String? status;
  final String? agencyId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PropertyListItem({
    required this.id,
    this.propertyCode,
    required this.title,
    this.city,
    this.postalCode,
    this.price,
    this.imageUrl,
    this.bedroomsCount,
    this.roomsCount,
    this.livingArea,
    this.landArea,
    this.potentialProspectsCount,
    required this.transactionType,
    this.propertyType,
    this.status,
    this.agencyId,
    this.createdAt,
    this.updatedAt,
  });

  String get displayPrice {
    if (price == null) return 'Prix non renseigné';
    final formatter = NumberFormat.currency(
      locale: 'fr_FR',
      symbol: '€',
      decimalDigits: 0,
    );
    return formatter.format(price!);
  }

  String get displayLocation => '${city ?? ''} ${postalCode ?? ''}'.trim();

  String get displayReference =>
      propertyCode != null && propertyCode!.trim().isNotEmpty
      ? propertyCode!.trim()
      : id;

  String get displayPropertyType {
    switch (propertyType?.toLowerCase()) {
      case 'house':
        return 'Maison';
      case 'apartment':
        return 'Appartement';
      case 'land':
        return 'Terrain';
      case 'commercial':
        return 'Local commercial';
      case 'lifeannuity':
        return 'Viager';
      default:
        return propertyType ?? 'Non spécifié';
    }
  }

  String get displayStatus {
    switch (status?.toLowerCase()) {
      case 'available':
        return 'Disponible';
      case 'sold':
        return 'Vendu';
      case 'rented':
        return 'Loué';
      case 'undercontract':
        return 'Sous compromis';
      default:
        return status ?? 'Non spécifié';
    }
  }

  String get displayPotentialProspects {
    final count = potentialProspectsCount ?? 0;
    return '$count prospect${count == 1 ? '' : 's'}';
  }
}
