/// Entité Property - Domain layer
/// Représente une propriété immobilière
library;

import 'package:intl/intl.dart';
import 'property_list_item.dart';

class Property {
  final String id;
  final PropertyType propertyType;
  final TransactionType transactionType;
  final PropertyStatus status;
  final String title;
  final String? description;
  final double? netSellerPrice;
  final double? agencyFeesIncludedPrice;
  final double? monthlyRent;
  final double? monthlyCharges;
  final double? propertyTax;
  final double? housingTax;
  final double? agencyCommission;
  final double? securityDeposit;
  final double? rentalAgencyFees;
  final double? minRent;
  final double? maxRent;
  final String? rentalType;
  final int? rentalDuration;
  final double? averageAnnualCharges;
  final bool zoneTendue;
  final bool interdictionLouer;
  final String? chargeDetails;
  final String? hotWaterType;
  final int? beddingsCount;
  final int? minOccupants;
  final int? maxOccupants;
  final double? tenantPercentageRent;
  final double? tenantSelectionFees;
  final double? leaseWritingFees;
  final double? fileFees;
  final double? inventoryFees;
  final double? otherAgencyFees;
  final bool autoCalculateTenantFees;
  final bool percentageBasedCalculation;
  final double? landlordPercentageRent;
  final double? landlordSelectionFees;
  final double? landlordLeaseWritingFees;
  final double? landlordFileFees;
  final double? landlordInventoryFees;
  final double? landlordOtherAgencyFees;
  final double? landlordTotalFees;
  final bool autoCalculateLandlordFees;
  final bool landlordPercentageBasedCalculation;
  final double? livingArea;
  final double? landArea;
  final int? roomsCount;
  final int? bedroomsCount;
  final int? bathroomsCount;
  final int? showerRoomsCount;
  final int? toiletsCount;
  final String? orientation;
  final int? floor;
  final int? buildingFloorsCount;
  final int? constructionYear;
  final String? constructionType;
  final String? heatingType;
  final String? kitchenType;
  final double? livingRoomArea;
  final double? terraceArea;
  final double? gardenArea;
  final double? cadastralArea;
  final double? totalArea;
  final double? totalFloorArea;
  final double? groundFootprintArea;
  final double? groundFootprint;
  final double? maxHeight;
  final double? setbackDistance;
  final double? zoneAArea;
  final String? floorAlias;
  final String? view;
  final String? exposure;
  final String? generalCondition;
  final bool isCoProperty;
  final int? lotsCount;
  final double? coproAnnualChargesQuota;
  final int? coproTotalLots;
  final String? ongoingProcedures;
  final String? nominationType;
  final bool hasBackupPlan;
  final bool isCarrezLaw;
  final String energyLabel;
  final String climateLabel;
  final double? energyCostMinMax;
  final int? energyReferenceYear;
  final String? authorizedActivity;
  final String? legalForm;
  final String? leaseType;
  final String? chargePeriodicity;
  final String? rentPeriodicity;
  final String? paymentFrequency;
  final bool? propertyTaxChargedToTenant;
  final String? sector;
  final String? publicTown;
  final String? publicPostalCode;
  final String? propertyNature;
  final DateTime? availableDate;
  final DateTime? reducedFeesDate;
  final DateTime? listedDate;
  final DateTime? soldDate;
  final String? mandateType;
  final String? mandateNumber;
  final DateTime? mandateStartDate;
  final DateTime? mandateEndDate;
  final String? internalCode;
  final String? propertyCode;
  final String? keyNumber;
  final String? landRegistryReference;
  final String? lotNumber;
  final String? privateComment;
  final bool isSignboardDisplayed;
  final bool isWindowDisplayEnabled;
  final String? owner;
  final String? ownerDisplayName;
  final String? buyerContact;
  final String? ownerContactId;
  final String? notaryContactId;
  final String? syndicContactId;
  final String? salesOrigin;
  final String? saleReason;
  final PropertyAddress address;
  final String negotiatorUserId;
  final String? agencyId;
  final int? potentialProspectsCount;
  final List<PropertyMedia> medias;
  final List<PropertyRoom> roomDetails;
  final DateTime createdAt;
  final PropertyDemembrementDetails? demembrement;

  Property({
    required this.id,
    required this.propertyType,
    required this.transactionType,
    required this.status,
    required this.title,
    this.description,
    this.netSellerPrice,
    this.agencyFeesIncludedPrice,
    this.monthlyRent,
    this.monthlyCharges,
    this.propertyTax,
    this.housingTax,
    this.agencyCommission,
    this.securityDeposit,
    this.rentalAgencyFees,
    this.minRent,
    this.maxRent,
    this.rentalType,
    this.rentalDuration,
    this.averageAnnualCharges,
    this.zoneTendue = false,
    this.interdictionLouer = false,
    this.chargeDetails,
    this.hotWaterType,
    this.beddingsCount,
    this.minOccupants,
    this.maxOccupants,
    this.tenantPercentageRent,
    this.tenantSelectionFees,
    this.leaseWritingFees,
    this.fileFees,
    this.inventoryFees,
    this.otherAgencyFees,
    this.autoCalculateTenantFees = false,
    this.percentageBasedCalculation = false,
    this.landlordPercentageRent,
    this.landlordSelectionFees,
    this.landlordLeaseWritingFees,
    this.landlordFileFees,
    this.landlordInventoryFees,
    this.landlordOtherAgencyFees,
    this.landlordTotalFees,
    this.autoCalculateLandlordFees = false,
    this.landlordPercentageBasedCalculation = false,
    this.livingArea,
    this.landArea,
    this.roomsCount,
    this.bedroomsCount,
    this.bathroomsCount,
    this.showerRoomsCount,
    this.toiletsCount,
    this.orientation,
    this.floor,
    this.buildingFloorsCount,
    this.constructionYear,
    this.constructionType,
    this.heatingType,
    this.kitchenType,
    this.livingRoomArea,
    this.terraceArea,
    this.gardenArea,
    this.cadastralArea,
    this.totalArea,
    this.totalFloorArea,
    this.groundFootprintArea,
    this.groundFootprint,
    this.maxHeight,
    this.setbackDistance,
    this.zoneAArea,
    this.floorAlias,
    this.view,
    this.exposure,
    this.generalCondition,
    this.isCoProperty = false,
    this.lotsCount,
    this.coproAnnualChargesQuota,
    this.coproTotalLots,
    this.ongoingProcedures,
    this.nominationType,
    this.hasBackupPlan = false,
    this.isCarrezLaw = false,
    this.energyLabel = '',
    this.climateLabel = '',
    this.energyCostMinMax,
    this.energyReferenceYear,
    this.authorizedActivity,
    this.legalForm,
    this.leaseType,
    this.chargePeriodicity,
    this.rentPeriodicity,
    this.paymentFrequency,
    this.propertyTaxChargedToTenant,
    this.sector,
    this.publicTown,
    this.publicPostalCode,
    this.propertyNature,
    this.availableDate,
    this.reducedFeesDate,
    this.listedDate,
    this.soldDate,
    this.mandateType,
    this.mandateNumber,
    this.mandateStartDate,
    this.mandateEndDate,
    this.internalCode,
    this.propertyCode,
    this.keyNumber,
    this.landRegistryReference,
    this.lotNumber,
    this.privateComment,
    this.isSignboardDisplayed = false,
    this.isWindowDisplayEnabled = false,
    this.owner,
    this.ownerDisplayName,
    this.buyerContact,
    this.ownerContactId,
    this.notaryContactId,
    this.syndicContactId,
    this.salesOrigin,
    this.saleReason,
    required this.address,
    required this.negotiatorUserId,
    this.agencyId,
    this.potentialProspectsCount,
    required this.medias,
    this.roomDetails = const [],
    required this.createdAt,
    this.demembrement,
  });

  String get displayPrice {
    if ((transactionType == TransactionType.sale ||
            transactionType == TransactionType.lifeAnnuity ||
            transactionType == TransactionType.bareOwnership ||
            transactionType == TransactionType.usufructSale) &&
        netSellerPrice != null) {
      return _formatCurrency(netSellerPrice!);
    } else if (transactionType == TransactionType.rental &&
        monthlyRent != null) {
      return '${_formatCurrency(monthlyRent!)} /mois';
    }
    return 'Prix non renseigné';
  }

  static String _formatCurrency(double value) {
    final formatter = NumberFormat.currency(
      locale: 'fr_FR',
      symbol: '€',
      decimalDigits: 0,
    );
    return formatter.format(value);
  }

  String get displayLocation =>
      '${address.city ?? ''} ${address.postalCode ?? ''}'.trim();
}

class PropertyDemembrementDetails {
  final String usufructType;
  final bool useAutomaticBareme;
  final DateTime? usufructHolderBirthDate;
  final DateTime? usufructEndDate;
  final double? usufructPercentage;
  final double? bareOwnershipPercentage;
  final double? fullOwnershipValue;
  final double? usufructValue;
  final double? bareOwnershipValue;
  final double? bouquetAmount;
  final double? monthlyAnnuity;
  final String? annuityIndexationRule;
  final int? numberOfHeads;
  final DateTime? head1BirthDate;
  final DateTime? head2BirthDate;
  final String? lifeAnnuityType;
  final bool isAnnuityIndexed;
  final String? annuityIndexReference;
  final String? annuityIndexPeriodicity;
  final bool isAnnuityReversible;
  final double? reversibilityRate;
  final String? occupantChargesResponsibility;
  final double? estimatedLifeExpectancyYears;
  final int? referenceAge;
  final String? demembrementType;
  final int? usufructDurationYears;
  final DateTime? plannedUsufructEndDate;
  final String? usufructBeneficiaryContactId;
  final String? bareOwnershipBeneficiaryContactId;
  final double? usufructShare;
  final double? bareOwnershipShare;
  final String? usufructRightType;
  final bool? canRentProperty;

  const PropertyDemembrementDetails({
    this.usufructType = 'Life',
    this.useAutomaticBareme = true,
    this.usufructHolderBirthDate,
    this.usufructEndDate,
    this.usufructPercentage,
    this.bareOwnershipPercentage,
    this.fullOwnershipValue,
    this.usufructValue,
    this.bareOwnershipValue,
    this.bouquetAmount,
    this.monthlyAnnuity,
    this.annuityIndexationRule,
    this.numberOfHeads,
    this.head1BirthDate,
    this.head2BirthDate,
    this.lifeAnnuityType,
    this.isAnnuityIndexed = false,
    this.annuityIndexReference,
    this.annuityIndexPeriodicity,
    this.isAnnuityReversible = false,
    this.reversibilityRate,
    this.occupantChargesResponsibility,
    this.estimatedLifeExpectancyYears,
    this.referenceAge,
    this.demembrementType,
    this.usufructDurationYears,
    this.plannedUsufructEndDate,
    this.usufructBeneficiaryContactId,
    this.bareOwnershipBeneficiaryContactId,
    this.usufructShare,
    this.bareOwnershipShare,
    this.usufructRightType,
    this.canRentProperty,
  });
}

enum PropertyType {
  apartment,
  house,
  land,
  commercial,
  parking,
  building,
  office,
  other,
}

enum TransactionType {
  sale,
  rental,
  lifeAnnuity, // Viager
  bareOwnership, // Nue-propriété
  usufructSale, // Vente d'usufruit
}

enum PropertyStatus { available, underOffer, sold, rented, archived, withdrawn }

class PropertyAddress {
  final String? street;
  final String? postalCode;
  final String? city;
  final String? district;
  final String? country;

  PropertyAddress({
    this.street,
    this.postalCode,
    this.city,
    this.district,
    this.country,
  });
}

class PropertyMedia {
  final String? id;
  final String url;
  final MediaType type;
  final String? description;
  final int? order;

  PropertyMedia({
    this.id,
    required this.url,
    required this.type,
    this.description,
    this.order,
  });
}

class PropertyRoom {
  final String name;
  final double surface;
  final String? description;
  final Map<String, dynamic> features;

  PropertyRoom({
    required this.name,
    required this.surface,
    this.description,
    this.features = const {},
  });
}

enum MediaType { photo, video }

/// Extension to convert Property to PropertyListItem for UI display
extension PropertyToListItem on Property {
  PropertyListItem toListItem() {
    // Get the first image URL from medias
    final imageUrl = medias.isEmpty
        ? null
        : medias
              .firstWhere(
                (m) => m.type == MediaType.photo,
                orElse: () => medias.first,
              )
              .url;

    // Get price based on transaction type
    final price = transactionType == TransactionType.rental
        ? monthlyRent
        : netSellerPrice;

    return PropertyListItem(
      id: id,
      propertyCode: propertyCode,
      title: title,
      city: address.city,
      postalCode: address.postalCode,
      price: price,
      imageUrl: imageUrl,
      bedroomsCount: bedroomsCount,
      roomsCount: roomsCount,
      livingArea: livingArea,
      landArea: landArea,
      potentialProspectsCount: potentialProspectsCount,
      transactionType: transactionType.toString().split('.').last,
      propertyType: propertyType.toString().split('.').last,
      status: status.toString().split('.').last,
      agencyId: agencyId,
      createdAt: createdAt,
      updatedAt: createdAt,
    );
  }
}
