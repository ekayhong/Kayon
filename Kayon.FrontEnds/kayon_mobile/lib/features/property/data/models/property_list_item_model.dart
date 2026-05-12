import '../../domain/entities/property_list_item.dart';
import 'package:kayon_mobile/core/utils/media_url_utils.dart';

class PropertyListItemModel extends PropertyListItem {
  PropertyListItemModel({
    required super.id,
    super.propertyCode,
    required super.title,
    super.city,
    super.postalCode,
    super.price,
    super.imageUrl,
    super.bedroomsCount,
    super.roomsCount,
    super.livingArea,
    super.landArea,
    super.potentialProspectsCount,
    required super.transactionType,
    super.propertyType,
    super.status,
    super.agencyId,
    super.createdAt,
    super.updatedAt,
  });

  factory PropertyListItemModel.fromJson(Map<String, dynamic> json) {
    // Fonction helper pour convertir en double de manière sûre
    double? parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    // Fonction helper pour parser les dates
    DateTime? parseDateTime(dynamic value) {
      if (value == null) return null;
      if (value is String) return DateTime.tryParse(value);
      return null;
    }

    final transactionType = _parseTransactionType(json['transactionType']);
    final propertyType = _parsePropertyType(json['propertyType']);
    final status = _parseStatus(json['status']);

    // Déterminer le prix selon le type de transaction
    double? price;
    final transactionTypeLower = transactionType.toString().toLowerCase();

    if (transactionTypeLower == 'sale' ||
        transactionTypeLower == 'lifeannuity' ||
        transactionTypeLower == 'bareownership' ||
        transactionTypeLower == 'usufructsale') {
      price = parseDouble(json['netSellerPrice']);
    } else if (transactionTypeLower == 'rental') {
      price = parseDouble(json['monthlyRent']);
    }

    return PropertyListItemModel(
      id: json['id'] ?? '',
      propertyCode: json['propertyCode'],
      title: json['title'] ?? '',
      city: json['address']?['city'],
      postalCode: json['address']?['postalCode'],
      price: price,
      imageUrl: (json['medias'] as List?)?.isNotEmpty == true
          ? MediaUrlUtils.normalizeForDisplay(
              json['medias'][0]['url']?.toString(),
            )
          : null,
      bedroomsCount: json['bedroomsCount'],
      roomsCount: json['roomsCount'],
      livingArea: parseDouble(json['livingArea']),
      landArea: parseDouble(json['landArea']),
      potentialProspectsCount: json['potentialProspectsCount'] is num
          ? (json['potentialProspectsCount'] as num).toInt()
          : json['potentialMatchesCount'] is num
          ? (json['potentialMatchesCount'] as num).toInt()
          : null,
      transactionType: transactionType,
      propertyType: propertyType,
      status: status,
      agencyId: json['agencyId'],
      createdAt: parseDateTime(json['createdAt']),
      updatedAt: parseDateTime(json['updatedAt']),
    );
  }

  static String _parseTransactionType(dynamic value) {
    if (value == null) return 'sale';

    if (value is int) {
      switch (value) {
        case 0:
          return 'sale';
        case 1:
          return 'rental';
        case 2:
          return 'lifeAnnuity';
        case 3:
          return 'bareOwnership';
        case 4:
          return 'usufructSale';
        default:
          return 'sale';
      }
    }

    return value.toString();
  }

  static String? _parsePropertyType(dynamic value) {
    if (value == null) return null;

    if (value is int) {
      switch (value) {
        case 0:
          return 'apartment';
        case 1:
          return 'house';
        case 2:
          return 'land';
        case 3:
          return 'commercial';
        case 4:
          return 'parking';
        case 5:
          return 'building';
        case 6:
          return 'office';
        case 7:
          return 'other';
        default:
          return 'other';
      }
    }

    return value.toString();
  }

  static String? _parseStatus(dynamic value) {
    if (value == null) return null;

    if (value is int) {
      switch (value) {
        case 0:
          return 'available';
        case 1:
          return 'underOffer';
        case 2:
          return 'sold';
        case 3:
          return 'rented';
        case 4:
          return 'archived';
        case 5:
          return 'withdrawn';
        default:
          return 'available';
      }
    }

    return value.toString();
  }
}
