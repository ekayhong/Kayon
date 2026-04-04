import '../../domain/entities/property.dart';
import 'package:kayon_mobile/core/constants/api_constants.dart';

class PropertyModel extends Property {
  PropertyModel({
    required super.id,
    required super.propertyType,
    required super.transactionType,
    required super.status,
    required super.title,
    super.description,
    super.netSellerPrice,
    super.agencyFeesIncludedPrice,
    super.monthlyRent,
    super.monthlyCharges,
    super.propertyTax,
    super.housingTax,
    super.agencyCommission,
    super.securityDeposit,
    super.rentalAgencyFees,
    super.minRent,
    super.maxRent,
    super.rentalType,
    super.rentalDuration,
    super.averageAnnualCharges,
    super.zoneTendue,
    super.interdictionLouer,
    super.chargeDetails,
    super.hotWaterType,
    super.beddingsCount,
    super.minOccupants,
    super.maxOccupants,
    super.tenantPercentageRent,
    super.tenantSelectionFees,
    super.leaseWritingFees,
    super.fileFees,
    super.inventoryFees,
    super.otherAgencyFees,
    super.autoCalculateTenantFees,
    super.percentageBasedCalculation,
    super.landlordPercentageRent,
    super.landlordSelectionFees,
    super.landlordLeaseWritingFees,
    super.landlordFileFees,
    super.landlordInventoryFees,
    super.landlordOtherAgencyFees,
    super.landlordTotalFees,
    super.autoCalculateLandlordFees,
    super.landlordPercentageBasedCalculation,
    super.livingArea,
    super.landArea,
    super.roomsCount,
    super.bedroomsCount,
    super.bathroomsCount,
    super.showerRoomsCount,
    super.toiletsCount,
    super.orientation,
    super.floor,
    super.buildingFloorsCount,
    super.constructionYear,
    super.constructionType,
    super.heatingType,
    super.kitchenType,
    super.livingRoomArea,
    super.terraceArea,
    super.gardenArea,
    super.cadastralArea,
    super.totalArea,
    super.totalFloorArea,
    super.groundFootprintArea,
    super.groundFootprint,
    super.maxHeight,
    super.setbackDistance,
    super.zoneAArea,
    super.floorAlias,
    super.view,
    super.exposure,
    super.generalCondition,
    super.isCoProperty,
    super.lotsCount,
    super.coproAnnualChargesQuota,
    super.coproTotalLots,
    super.ongoingProcedures,
    super.nominationType,
    super.hasBackupPlan,
    super.isCarrezLaw,
    super.energyLabel,
    super.climateLabel,
    super.energyCostMinMax,
    super.energyReferenceYear,
    super.authorizedActivity,
    super.legalForm,
    super.leaseType,
    super.chargePeriodicity,
    super.rentPeriodicity,
    super.paymentFrequency,
    super.propertyTaxChargedToTenant,
    super.sector,
    super.publicTown,
    super.publicPostalCode,
    super.propertyNature,
    super.availableDate,
    super.reducedFeesDate,
    super.listedDate,
    super.soldDate,
    super.mandateType,
    super.mandateNumber,
    super.mandateStartDate,
    super.mandateEndDate,
    super.internalCode,
    super.propertyCode,
    super.keyNumber,
    super.landRegistryReference,
    super.lotNumber,
    super.privateComment,
    super.isSignboardDisplayed,
    super.isWindowDisplayEnabled,
    super.owner,
    super.buyerContact,
    super.ownerContactId,
    super.notaryContactId,
    super.syndicContactId,
    super.salesOrigin,
    super.saleReason,
    required super.address,
    required super.negotiatorUserId,
    super.agencyId,
    required super.medias,
    super.roomDetails,
    required super.createdAt,
    super.demembrement,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    return PropertyModel(
      id: json['id'] ?? '',
      propertyType: _parsePropertyType(json['propertyType']),
      transactionType: _parseTransactionType(json['transactionType']),
      status: _parseStatus(json['status']),
      title: json['title'] ?? '',
      description: json['description'],
      netSellerPrice: json['netSellerPrice']?.toDouble(),
      agencyFeesIncludedPrice: json['agencyFeesIncludedPrice']?.toDouble(),
      monthlyRent: json['monthlyRent']?.toDouble(),
      monthlyCharges: json['monthlyCharges']?.toDouble(),
      propertyTax: json['propertyTax']?.toDouble(),
      housingTax: json['housingTax']?.toDouble(),
      agencyCommission: json['agencyCommission']?.toDouble(),
      securityDeposit: json['securityDeposit']?.toDouble(),
      rentalAgencyFees: json['rentalAgencyFees']?.toDouble(),
      minRent: json['minRent']?.toDouble(),
      maxRent: json['maxRent']?.toDouble(),
      rentalType: json['rentalType']?.toString(),
      rentalDuration: json['rentalDuration'],
      averageAnnualCharges: json['averageAnnualCharges']?.toDouble(),
      zoneTendue: json['zoneTendue'] == true,
      interdictionLouer: json['interdictionLouer'] == true,
      chargeDetails: json['chargeDetails'],
      hotWaterType: json['hotWaterType']?.toString(),
      beddingsCount: json['beddingsCount'],
      minOccupants: json['minOccupants'],
      maxOccupants: json['maxOccupants'],
      tenantPercentageRent: json['tenantPercentageRent']?.toDouble(),
      tenantSelectionFees: json['tenantSelectionFees']?.toDouble(),
      leaseWritingFees: json['leaseWritingFees']?.toDouble(),
      fileFees: json['fileFees']?.toDouble(),
      inventoryFees: json['inventoryFees']?.toDouble(),
      otherAgencyFees: json['otherAgencyFees']?.toDouble(),
      autoCalculateTenantFees: json['autoCalculateTenantFees'] == true,
      percentageBasedCalculation: json['percentageBasedCalculation'] == true,
      landlordPercentageRent: json['landlordPercentageRent']?.toDouble(),
      landlordSelectionFees: json['landlordSelectionFees']?.toDouble(),
      landlordLeaseWritingFees: json['landlordLeaseWritingFees']?.toDouble(),
      landlordFileFees: json['landlordFileFees']?.toDouble(),
      landlordInventoryFees: json['landlordInventoryFees']?.toDouble(),
      landlordOtherAgencyFees: json['landlordOtherAgencyFees']?.toDouble(),
      landlordTotalFees: json['landlordTotalFees']?.toDouble(),
      autoCalculateLandlordFees: json['autoCalculateLandlordFees'] == true,
      landlordPercentageBasedCalculation:
          json['landlordPercentageBasedCalculation'] == true,
      livingArea: json['livingArea']?.toDouble(),
      landArea: json['landArea']?.toDouble(),
      roomsCount: json['roomsCount'],
      bedroomsCount: json['bedroomsCount'],
      bathroomsCount: json['bathroomsCount'],
      showerRoomsCount: json['showerRoomsCount'],
      toiletsCount: json['toiletsCount'],
      orientation: json['orientation'],
      floor: json['floor'],
      buildingFloorsCount: json['buildingFloorsCount'],
      constructionYear: json['constructionYear'],
      constructionType: json['constructionType'],
      heatingType: json['heatingType']?.toString(),
      kitchenType: json['kitchenType']?.toString(),
      livingRoomArea: json['livingRoomArea']?.toDouble(),
      terraceArea: json['terraceArea']?.toDouble(),
      gardenArea: json['gardenArea']?.toDouble(),
      cadastralArea: json['cadastralArea']?.toDouble(),
      totalArea: json['totalArea']?.toDouble(),
      totalFloorArea: json['totalFloorArea']?.toDouble(),
      groundFootprintArea: json['groundFootprintArea']?.toDouble(),
      groundFootprint: json['groundFootprint']?.toDouble(),
      maxHeight: json['maxHeight']?.toDouble(),
      setbackDistance: json['setbackDistance']?.toDouble(),
      zoneAArea: json['zoneAArea']?.toDouble(),
      floorAlias: json['floorAlias'],
      view: json['view'],
      exposure: json['exposure'],
      generalCondition: json['generalCondition'],
      isCoProperty: json['isCoProperty'] == true,
      lotsCount: json['lotsCount'],
      coproAnnualChargesQuota: json['coproAnnualChargesQuota']?.toDouble(),
      coproTotalLots: json['coproTotalLots'],
      ongoingProcedures: json['ongoingProcedures'],
      nominationType: json['nominationType'],
      hasBackupPlan: json['hasBackupPlan'] == true,
      isCarrezLaw: json['isCarrezLaw'] == true,
      energyLabel: json['energyLabel'] ?? '',
      climateLabel: json['climateLabel'] ?? '',
      energyCostMinMax: json['energyCostMinMax']?.toDouble(),
      energyReferenceYear: json['energyReferenceYear'],
      authorizedActivity: json['authorizedActivity'],
      legalForm: json['legalForm'],
      leaseType: json['leaseType'],
      chargePeriodicity: json['chargePeriodicity'],
      rentPeriodicity: json['rentPeriodicity'],
      paymentFrequency: json['paymentFrequency'],
      propertyTaxChargedToTenant: json['propertyTaxChargedToTenant'],
      sector: json['sector'],
      publicTown: json['publicTown'],
      publicPostalCode: json['publicPostalCode'],
      propertyNature: json['propertyNature'],
      availableDate: DateTime.tryParse(json['availableDate'] ?? ''),
      reducedFeesDate: DateTime.tryParse(json['reducedFeesDate'] ?? ''),
      listedDate: DateTime.tryParse(json['listedDate'] ?? ''),
      soldDate: DateTime.tryParse(json['soldDate'] ?? ''),
      mandateType: json['mandateType'],
      mandateNumber: json['mandateNumber'],
      mandateStartDate: DateTime.tryParse(json['mandateStartDate'] ?? ''),
      mandateEndDate: DateTime.tryParse(json['mandateEndDate'] ?? ''),
      internalCode: json['internalCode'],
      propertyCode: json['propertyCode'],
      keyNumber: json['keyNumber'],
      landRegistryReference: json['landRegistryReference'],
      lotNumber: json['lotNumber'],
      privateComment: json['privateComment'],
      isSignboardDisplayed: json['isSignboardDisplayed'] == true,
      isWindowDisplayEnabled: json['isWindowDisplayEnabled'] == true,
      owner: json['owner'],
      buyerContact: json['buyerContact'],
      ownerContactId: json['ownerContactId'],
      notaryContactId: json['notaryContactId'],
      syndicContactId: json['syndicContactId'],

      salesOrigin: json['salesOrigin'],
      saleReason: json['saleReason'],
      address: PropertyAddressModel.fromJson(json['address'] ?? {}),
      negotiatorUserId: json['negotiatorUserId'] ?? '',
      agencyId: json['agencyId'],
      medias:
          (json['medias'] as List?)
              ?.map((m) => PropertyMediaModel.fromJson(m))
              .toList() ??
          [],
      roomDetails:
          (json['roomDetails'] as List?)
              ?.map((r) => PropertyRoomModel.fromJson(r))
              .toList() ??
          [],
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      demembrement: _parseDemembrement(json['demembrement']),
    );
  }

  Map<String, dynamic> toJson() {
    final addressModel = _toAddressModel(address);
    return {
      'id': id,
      'propertyType': _propertyTypeToString(propertyType),
      'transactionType': _transactionTypeToString(transactionType),
      'status': _statusToString(status),
      'title': title,
      'description': description,
      'netSellerPrice': netSellerPrice,
      'agencyFeesIncludedPrice': agencyFeesIncludedPrice,
      'monthlyRent': monthlyRent,
      'monthlyCharges': monthlyCharges,
      'propertyTax': propertyTax,
      'housingTax': housingTax,
      'agencyCommission': agencyCommission,
      'securityDeposit': securityDeposit,
      'rentalAgencyFees': rentalAgencyFees,
      'minRent': minRent,
      'maxRent': maxRent,
      'rentalType': rentalType,
      'rentalDuration': rentalDuration,
      'averageAnnualCharges': averageAnnualCharges,
      'zoneTendue': zoneTendue,
      'interdictionLouer': interdictionLouer,
      'chargeDetails': chargeDetails,
      'hotWaterType': hotWaterType,
      'beddingsCount': beddingsCount,
      'minOccupants': minOccupants,
      'maxOccupants': maxOccupants,
      'tenantPercentageRent': tenantPercentageRent,
      'tenantSelectionFees': tenantSelectionFees,
      'leaseWritingFees': leaseWritingFees,
      'fileFees': fileFees,
      'inventoryFees': inventoryFees,
      'otherAgencyFees': otherAgencyFees,
      'autoCalculateTenantFees': autoCalculateTenantFees,
      'percentageBasedCalculation': percentageBasedCalculation,
      'landlordPercentageRent': landlordPercentageRent,
      'landlordSelectionFees': landlordSelectionFees,
      'landlordLeaseWritingFees': landlordLeaseWritingFees,
      'landlordFileFees': landlordFileFees,
      'landlordInventoryFees': landlordInventoryFees,
      'landlordOtherAgencyFees': landlordOtherAgencyFees,
      'landlordTotalFees': landlordTotalFees,
      'autoCalculateLandlordFees': autoCalculateLandlordFees,
      'landlordPercentageBasedCalculation': landlordPercentageBasedCalculation,
      'livingArea': livingArea,
      'landArea': landArea,
      'roomsCount': roomsCount,
      'bedroomsCount': bedroomsCount,
      'bathroomsCount': bathroomsCount,
      'showerRoomsCount': showerRoomsCount,
      'toiletsCount': toiletsCount,
      'orientation': orientation,
      'floor': floor,
      'buildingFloorsCount': buildingFloorsCount,
      'constructionYear': constructionYear,
      'constructionType': constructionType,
      'heatingType': heatingType,
      'kitchenType': kitchenType,
      'livingRoomArea': livingRoomArea,
      'terraceArea': terraceArea,
      'gardenArea': gardenArea,
      'cadastralArea': cadastralArea,
      'totalArea': totalArea,
      'totalFloorArea': totalFloorArea,
      'groundFootprintArea': groundFootprintArea,
      'groundFootprint': groundFootprint,
      'maxHeight': maxHeight,
      'setbackDistance': setbackDistance,
      'zoneAArea': zoneAArea,
      'floorAlias': floorAlias,
      'view': view,
      'exposure': exposure,
      'generalCondition': generalCondition,
      'isCoProperty': isCoProperty,
      'lotsCount': lotsCount,
      'coproAnnualChargesQuota': coproAnnualChargesQuota,
      'coproTotalLots': coproTotalLots,
      'ongoingProcedures': ongoingProcedures,
      'nominationType': nominationType,
      'hasBackupPlan': hasBackupPlan,
      'isCarrezLaw': isCarrezLaw,
      'energyLabel': energyLabel,
      'climateLabel': climateLabel,
      'energyCostMinMax': (energyCostMinMax != null && energyCostMinMax!.isFinite) ? energyCostMinMax : null,
      'energyReferenceYear': energyReferenceYear,
      'authorizedActivity': authorizedActivity,
      'legalForm': legalForm,
      'leaseType': leaseType,
      'chargePeriodicity': chargePeriodicity,
      'rentPeriodicity': rentPeriodicity,
      'paymentFrequency': paymentFrequency,
      'propertyTaxChargedToTenant': propertyTaxChargedToTenant,
      'sector': sector,
      'publicTown': publicTown,
      'publicPostalCode': publicPostalCode,
      'propertyNature': propertyNature,
      'availableDate': availableDate?.toIso8601String(),
      'reducedFeesDate': reducedFeesDate?.toIso8601String(),
      'listedDate': listedDate?.toIso8601String(),
      'soldDate': soldDate?.toIso8601String(),
      'mandateType': mandateType,
      'mandateNumber': mandateNumber,
      'mandateStartDate': mandateStartDate?.toIso8601String(),
      'mandateEndDate': mandateEndDate?.toIso8601String(),
      'internalCode': internalCode,
      'propertyCode': propertyCode,
      'keyNumber': keyNumber,
      'landRegistryReference': landRegistryReference,
      'lotNumber': lotNumber,
      'privateComment': privateComment,
      'isSignboardDisplayed': isSignboardDisplayed,
      'isWindowDisplayEnabled': isWindowDisplayEnabled,
      'owner': owner,
      'buyerContact': buyerContact,
      'ownerContactId': ownerContactId,
      'notaryContactId': notaryContactId,
      'syndicContactId': syndicContactId,
      'salesOrigin': salesOrigin,
      'saleReason': saleReason,
      'address': addressModel.toJson(),
      'negotiatorUserId': negotiatorUserId,
      'agencyId': agencyId,
      'medias': medias.map((m) => _toMediaModel(m).toJson()).toList(),
      'roomDetails': roomDetails.map((r) => _toRoomModel(r).toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'demembrement': _demembrementToJson(demembrement),
    };
  }

  static PropertyDemembrementDetails? _parseDemembrement(dynamic value) {
    if (value is! Map<String, dynamic>) {
      return null;
    }

    DateTime? parseDate(dynamic input) {
      if (input == null) return null;
      return DateTime.tryParse(input.toString());
    }

    double? parseDouble(dynamic input) {
      if (input == null) return null;
      if (input is num) return input.toDouble();
      return double.tryParse(input.toString());
    }

    int? parseInt(dynamic input) {
      if (input == null) return null;
      if (input is int) return input;
      return int.tryParse(input.toString());
    }

    return PropertyDemembrementDetails(
      usufructType: value['usufructType']?.toString() ?? 'Life',
      useAutomaticBareme: value['useAutomaticBareme'] != false,
      usufructHolderBirthDate: parseDate(value['usufructHolderBirthDate']),
      usufructEndDate: parseDate(value['usufructEndDate']),
      usufructPercentage: parseDouble(value['usufructPercentage']),
      bareOwnershipPercentage: parseDouble(value['bareOwnershipPercentage']),
      fullOwnershipValue: parseDouble(value['fullOwnershipValue']),
      usufructValue: parseDouble(value['usufructValue']),
      bareOwnershipValue: parseDouble(value['bareOwnershipValue']),
      bouquetAmount: parseDouble(value['bouquetAmount']),
      monthlyAnnuity: parseDouble(value['monthlyAnnuity']),
      annuityIndexationRule: value['annuityIndexationRule']?.toString(),
      numberOfHeads: parseInt(value['numberOfHeads']),
      head1BirthDate: parseDate(value['head1BirthDate']),
      head2BirthDate: parseDate(value['head2BirthDate']),
      lifeAnnuityType: value['lifeAnnuityType']?.toString(),
      isAnnuityIndexed: value['isAnnuityIndexed'] == true,
      annuityIndexReference: value['annuityIndexReference']?.toString(),
      annuityIndexPeriodicity: value['annuityIndexPeriodicity']?.toString(),
      isAnnuityReversible: value['isAnnuityReversible'] == true,
      reversibilityRate: parseDouble(value['reversibilityRate']),
      occupantChargesResponsibility: value['occupantChargesResponsibility']
          ?.toString(),
      estimatedLifeExpectancyYears: parseDouble(
        value['estimatedLifeExpectancyYears'],
      ),
      referenceAge: parseInt(value['referenceAge']),
      demembrementType: value['demembrementType']?.toString(),
      usufructDurationYears: parseInt(value['usufructDurationYears']),
      plannedUsufructEndDate: parseDate(value['plannedUsufructEndDate']),
      usufructBeneficiaryContactId: value['usufructBeneficiaryContactId']
          ?.toString(),
      bareOwnershipBeneficiaryContactId:
          value['bareOwnershipBeneficiaryContactId']?.toString(),
      usufructShare: parseDouble(value['usufructShare']),
      bareOwnershipShare: parseDouble(value['bareOwnershipShare']),
      usufructRightType: value['usufructRightType']?.toString(),
      canRentProperty: value['canRentProperty'] as bool?,
    );
  }

  static Map<String, dynamic>? _demembrementToJson(
    PropertyDemembrementDetails? value,
  ) {
    if (value == null) return null;

    return {
      'usufructType': value.usufructType,
      'useAutomaticBareme': value.useAutomaticBareme,
      'usufructHolderBirthDate': value.usufructHolderBirthDate
          ?.toIso8601String(),
      'usufructEndDate': value.usufructEndDate?.toIso8601String(),
      'usufructPercentage': value.usufructPercentage,
      'bareOwnershipPercentage': value.bareOwnershipPercentage,
      'fullOwnershipValue': value.fullOwnershipValue,
      'usufructValue': value.usufructValue,
      'bareOwnershipValue': value.bareOwnershipValue,
      'bouquetAmount': value.bouquetAmount,
      'monthlyAnnuity': value.monthlyAnnuity,
      'annuityIndexationRule': value.annuityIndexationRule,
      'numberOfHeads': value.numberOfHeads,
      'head1BirthDate': value.head1BirthDate?.toIso8601String(),
      'head2BirthDate': value.head2BirthDate?.toIso8601String(),
      'lifeAnnuityType': value.lifeAnnuityType,
      'isAnnuityIndexed': value.isAnnuityIndexed,
      'annuityIndexReference': value.annuityIndexReference,
      'annuityIndexPeriodicity': value.annuityIndexPeriodicity,
      'isAnnuityReversible': value.isAnnuityReversible,
      'reversibilityRate': value.reversibilityRate,
      'occupantChargesResponsibility': value.occupantChargesResponsibility,
      'estimatedLifeExpectancyYears': value.estimatedLifeExpectancyYears,
      'referenceAge': value.referenceAge,
      'demembrementType': value.demembrementType,
      'usufructDurationYears': value.usufructDurationYears,
      'plannedUsufructEndDate': value.plannedUsufructEndDate?.toIso8601String(),
      'usufructBeneficiaryContactId': value.usufructBeneficiaryContactId,
      'bareOwnershipBeneficiaryContactId':
          value.bareOwnershipBeneficiaryContactId,
      'usufructShare': value.usufructShare,
      'bareOwnershipShare': value.bareOwnershipShare,
      'usufructRightType': value.usufructRightType,
      'canRentProperty': value.canRentProperty,
    };
  }

  static PropertyAddressModel _toAddressModel(PropertyAddress value) {
    if (value is PropertyAddressModel) return value;
    return PropertyAddressModel(
      street: value.street,
      postalCode: value.postalCode,
      city: value.city,
      district: value.district,
      country: value.country,
    );
  }

  static PropertyMediaModel _toMediaModel(PropertyMedia value) {
    if (value is PropertyMediaModel) return value;
    return PropertyMediaModel(
      id: value.id,
      url: value.url,
      type: value.type,
      description: value.description,
      order: value.order,
    );
  }

  static PropertyRoomModel _toRoomModel(PropertyRoom value) {
    if (value is PropertyRoomModel) return value;
    return PropertyRoomModel(
      name: value.name,
      surface: value.surface,
      description: value.description,
      features: value.features,
    );
  }

  static PropertyType _parsePropertyType(dynamic value) {
    if (value == null) return PropertyType.apartment;
    if (value is int) return PropertyType.values[value];
    return PropertyType.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toString().toLowerCase(),
      orElse: () => PropertyType.apartment,
    );
  }

  static TransactionType _parseTransactionType(dynamic value) {
    if (value == null) return TransactionType.sale;
    if (value is int) return TransactionType.values[value];
    return TransactionType.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toString().toLowerCase(),
      orElse: () => TransactionType.sale,
    );
  }

  static PropertyStatus _parseStatus(dynamic value) {
    if (value == null) return PropertyStatus.available;
    if (value is int) return PropertyStatus.values[value];
    return PropertyStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toString().toLowerCase(),
      orElse: () => PropertyStatus.available,
    );
  }

  static String _propertyTypeToString(PropertyType type) => type.name;
  static String _transactionTypeToString(TransactionType type) => type.name;
  static String _statusToString(PropertyStatus status) => status.name;
}

class PropertyAddressModel extends PropertyAddress {
  PropertyAddressModel({
    super.street,
    super.postalCode,
    super.city,
    super.district,
    super.country,
  });

  factory PropertyAddressModel.fromJson(Map<String, dynamic> json) {
    return PropertyAddressModel(
      street: json['street'],
      postalCode: json['postalCode'],
      city: json['city'],
      district: json['district'],
      country: json['country'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'street': street,
      'postalCode': postalCode,
      'city': city,
      'district': district,
      'country': country,
    };
  }
}

class PropertyMediaModel extends PropertyMedia {
  PropertyMediaModel({
    super.id,
    required super.url,
    required super.type,
    super.description,
    super.order,
  });

  factory PropertyMediaModel.fromJson(Map<String, dynamic> json) {
    return PropertyMediaModel(
      id: json['id'] ?? json['_id'],
      url: _normalizeMediaUrl(json['url'] ?? ''),
      type: _parseMediaType(json['type']),
      description: json['description'],
      order: json['order'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'url': url,
      'type': type.name,
      'description': description,
      if (order != null) 'order': order,
    };
  }

  static MediaType _parseMediaType(dynamic value) {
    if (value == null) return MediaType.photo;
    if (value is int) {
      if (value >= 0 && value < MediaType.values.length) {
        return MediaType.values[value];
      }
      return MediaType.photo;
    }
    final normalized = value.toString().toLowerCase();
    if (normalized == 'video') return MediaType.video;
    if (normalized == 'photo') return MediaType.photo;
    return MediaType.photo;
  }

  static String _normalizeMediaUrl(String url) {
    if (url.isEmpty) return url;

    final baseUri = Uri.parse(ApiConstants.baseUrl);
    final baseHost =
        '${baseUri.scheme}://${baseUri.host}${baseUri.hasPort ? ':${baseUri.port}' : ''}';

    if (url.startsWith('http://') || url.startsWith('https://')) {
      final uri = Uri.tryParse(url);
      if (uri == null) return url;

      final host = uri.host;
      final isLocal = host == 'localhost' ||
          host == '127.0.0.1' ||
          host == '10.0.2.2' ||
          RegExp(r'^10\.').hasMatch(host) ||
          RegExp(r'^192\.168\.').hasMatch(host) ||
          RegExp(r'^172\.(1[6-9]|2[0-9]|3[0-1])\.').hasMatch(host);

      if (isLocal) {
        return uri
            .replace(
              scheme: baseUri.scheme,
              host: baseUri.host,
              port: baseUri.hasPort ? baseUri.port : null,
            )
            .toString();
      }
      return url;
    }

    final normalizedPath = url.startsWith('/') ? url : '/$url';
    return '$baseHost$normalizedPath';
  }
}

class PropertyRoomModel extends PropertyRoom {
  PropertyRoomModel({
    required super.name,
    required super.surface,
    super.description,
    super.features,
  });

  factory PropertyRoomModel.fromJson(Map<String, dynamic> json) {
    return PropertyRoomModel(
      name: json['name'] ?? '',
      surface: (json['surface'] ?? 0).toDouble(),
      description: json['description'],
      features: (json['features'] as Map?)?.cast<String, dynamic>() ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'surface': surface,
      'description': description,
      'features': features,
    };
  }
}
