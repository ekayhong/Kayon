import '../../domain/entities/contact.dart';

class BuyerProfileModel {
  final List<String> transactionTypesWanted;
  final bool strictTransactionType;
  final bool strictPropertyType;
  final bool strictBudget;
  final bool strictSurface;
  final bool strictRooms;
  final bool strictBedrooms;
  final bool strictFeatures;
  final bool strictGeoLocation;
  final bool strictBudgetMin;
  final bool strictBudgetMax;
  final bool strictPreferredNeighborhoods;
  final bool strictPreferredCities;
  final bool strictPreferredPostalCodes;
  final bool strictMinRooms;
  final bool strictMaxRooms;
  final bool strictMinBedrooms;
  final bool strictMaxBedrooms;
  final bool strictMinLivingArea;
  final bool strictMaxLivingArea;
  final bool strictParkingRequired;
  final bool strictTerraceRequired;
  final bool strictGardenRequired;
  final double? budgetMin;
  final double? budgetMax;
  final String? financingStatus;
  final String? purchaseHorizon;
  final List<String> propertyTypesWanted;
  final List<String> preferredNeighborhoods;
  final List<String> preferredCities;
  final List<String> preferredPostalCodes;
  final String? renovationTolerance;
  final int? minRooms;
  final int? maxRooms;
  final int? minBedrooms;
  final int? maxBedrooms;
  final double? minLivingArea;
  final double? maxLivingArea;
  final bool? parkingRequired;
  final bool? terraceRequired;
  final bool? gardenRequired;

  BuyerProfileModel({
    this.transactionTypesWanted = const [],
    this.strictTransactionType = false,
    this.strictPropertyType = false,
    this.strictBudget = false,
    this.strictSurface = false,
    this.strictRooms = false,
    this.strictBedrooms = false,
    this.strictFeatures = false,
    this.strictGeoLocation = true,
    this.strictBudgetMin = false,
    this.strictBudgetMax = false,
    this.strictPreferredNeighborhoods = true,
    this.strictPreferredCities = true,
    this.strictPreferredPostalCodes = true,
    this.strictMinRooms = false,
    this.strictMaxRooms = false,
    this.strictMinBedrooms = false,
    this.strictMaxBedrooms = false,
    this.strictMinLivingArea = false,
    this.strictMaxLivingArea = false,
    this.strictParkingRequired = false,
    this.strictTerraceRequired = false,
    this.strictGardenRequired = false,
    this.budgetMin,
    this.budgetMax,
    this.financingStatus,
    this.purchaseHorizon,
    this.propertyTypesWanted = const [],
    this.preferredNeighborhoods = const [],
    this.preferredCities = const [],
    this.preferredPostalCodes = const [],
    this.renovationTolerance,
    this.minRooms,
    this.maxRooms,
    this.minBedrooms,
    this.maxBedrooms,
    this.minLivingArea,
    this.maxLivingArea,
    this.parkingRequired,
    this.terraceRequired,
    this.gardenRequired,
  });

  factory BuyerProfileModel.fromJson(
    Map<String, dynamic> json,
  ) => BuyerProfileModel(
    transactionTypesWanted:
        ((json['transactionTypesWanted'] as List?) ?? const [])
            .map((value) => value.toString())
            .toList(),
    strictTransactionType: json['strictTransactionType'] == true,
    strictPropertyType: json['strictPropertyType'] == true,
    strictBudget: json['strictBudget'] == true,
    strictSurface: json['strictSurface'] == true,
    strictRooms: json['strictRooms'] == true,
    strictBedrooms: json['strictBedrooms'] == true,
    strictFeatures: json['strictFeatures'] == true,
    strictGeoLocation: json['strictGeoLocation'] is bool
        ? json['strictGeoLocation'] as bool
        : true,
    strictBudgetMin: json['strictBudgetMin'] == true,
    strictBudgetMax: json['strictBudgetMax'] == true,
    strictPreferredNeighborhoods: json['strictPreferredNeighborhoods'] is bool
        ? json['strictPreferredNeighborhoods'] as bool
        : true,
    strictPreferredCities: json['strictPreferredCities'] is bool
        ? json['strictPreferredCities'] as bool
        : true,
    strictPreferredPostalCodes: json['strictPreferredPostalCodes'] is bool
        ? json['strictPreferredPostalCodes'] as bool
        : true,
    strictMinRooms: json['strictMinRooms'] == true,
    strictMaxRooms: json['strictMaxRooms'] == true,
    strictMinBedrooms: json['strictMinBedrooms'] == true,
    strictMaxBedrooms: json['strictMaxBedrooms'] == true,
    strictMinLivingArea: json['strictMinLivingArea'] == true,
    strictMaxLivingArea: json['strictMaxLivingArea'] == true,
    strictParkingRequired: json['strictParkingRequired'] == true,
    strictTerraceRequired: json['strictTerraceRequired'] == true,
    strictGardenRequired: json['strictGardenRequired'] == true,
    budgetMin: json['budgetMin']?.toDouble(),
    budgetMax: json['budgetMax']?.toDouble(),
    financingStatus: json['financingStatus'],
    purchaseHorizon: json['purchaseHorizon'],
    propertyTypesWanted: List<String>.from(json['propertyTypesWanted'] ?? []),
    preferredNeighborhoods: List<String>.from(
      json['preferredNeighborhoods'] ?? [],
    ),
    preferredCities: List<String>.from(json['preferredCities'] ?? []),
    preferredPostalCodes: List<String>.from(json['preferredPostalCodes'] ?? []),
    renovationTolerance: json['renovationTolerance'],
    minRooms: json['minRooms'] is num
        ? (json['minRooms'] as num).toInt()
        : null,
    maxRooms: json['maxRooms'] is num
        ? (json['maxRooms'] as num).toInt()
        : null,
    minBedrooms: json['minBedrooms'] is num
        ? (json['minBedrooms'] as num).toInt()
        : null,
    maxBedrooms: json['maxBedrooms'] is num
        ? (json['maxBedrooms'] as num).toInt()
        : null,
    minLivingArea: json['minLivingArea']?.toDouble(),
    maxLivingArea: json['maxLivingArea']?.toDouble(),
    parkingRequired: json['parkingRequired'] as bool?,
    terraceRequired: json['terraceRequired'] as bool?,
    gardenRequired: json['gardenRequired'] as bool?,
  );

  Map<String, dynamic> toJson() => {
    'transactionTypesWanted': transactionTypesWanted,
    'strictTransactionType': strictTransactionType,
    'strictPropertyType': strictPropertyType,
    'strictBudget': strictBudget,
    'strictSurface': strictSurface,
    'strictRooms': strictRooms,
    'strictBedrooms': strictBedrooms,
    'strictFeatures': strictFeatures,
    'strictGeoLocation': strictGeoLocation,
    'strictBudgetMin': strictBudgetMin,
    'strictBudgetMax': strictBudgetMax,
    'strictPreferredNeighborhoods': strictPreferredNeighborhoods,
    'strictPreferredCities': strictPreferredCities,
    'strictPreferredPostalCodes': strictPreferredPostalCodes,
    'strictMinRooms': strictMinRooms,
    'strictMaxRooms': strictMaxRooms,
    'strictMinBedrooms': strictMinBedrooms,
    'strictMaxBedrooms': strictMaxBedrooms,
    'strictMinLivingArea': strictMinLivingArea,
    'strictMaxLivingArea': strictMaxLivingArea,
    'strictParkingRequired': strictParkingRequired,
    'strictTerraceRequired': strictTerraceRequired,
    'strictGardenRequired': strictGardenRequired,
    'budgetMin': budgetMin,
    'budgetMax': budgetMax,
    'financingStatus': financingStatus,
    'purchaseHorizon': purchaseHorizon,
    'propertyTypesWanted': propertyTypesWanted,
    'preferredNeighborhoods': preferredNeighborhoods,
    'preferredCities': preferredCities,
    'preferredPostalCodes': preferredPostalCodes,
    'renovationTolerance': renovationTolerance,
    'minRooms': minRooms,
    'maxRooms': maxRooms,
    'minBedrooms': minBedrooms,
    'maxBedrooms': maxBedrooms,
    'minLivingArea': minLivingArea,
    'maxLivingArea': maxLivingArea,
    'parkingRequired': parkingRequired,
    'terraceRequired': terraceRequired,
    'gardenRequired': gardenRequired,
  };

  BuyerProfile toEntity() => BuyerProfile(
    transactionTypesWanted: transactionTypesWanted,
    strictTransactionType: strictTransactionType,
    strictPropertyType: strictPropertyType,
    strictBudget: strictBudget,
    strictSurface: strictSurface,
    strictRooms: strictRooms,
    strictBedrooms: strictBedrooms,
    strictFeatures: strictFeatures,
    strictGeoLocation: strictGeoLocation,
    strictBudgetMin: strictBudgetMin,
    strictBudgetMax: strictBudgetMax,
    strictPreferredNeighborhoods: strictPreferredNeighborhoods,
    strictPreferredCities: strictPreferredCities,
    strictPreferredPostalCodes: strictPreferredPostalCodes,
    strictMinRooms: strictMinRooms,
    strictMaxRooms: strictMaxRooms,
    strictMinBedrooms: strictMinBedrooms,
    strictMaxBedrooms: strictMaxBedrooms,
    strictMinLivingArea: strictMinLivingArea,
    strictMaxLivingArea: strictMaxLivingArea,
    strictParkingRequired: strictParkingRequired,
    strictTerraceRequired: strictTerraceRequired,
    strictGardenRequired: strictGardenRequired,
    budgetMin: budgetMin,
    budgetMax: budgetMax,
    financingStatus: financingStatus,
    purchaseHorizon: purchaseHorizon,
    propertyTypesWanted: propertyTypesWanted,
    preferredNeighborhoods: preferredNeighborhoods,
    preferredCities: preferredCities,
    preferredPostalCodes: preferredPostalCodes,
    renovationTolerance: renovationTolerance,
    minRooms: minRooms,
    maxRooms: maxRooms,
    minBedrooms: minBedrooms,
    maxBedrooms: maxBedrooms,
    minLivingArea: minLivingArea,
    maxLivingArea: maxLivingArea,
    parkingRequired: parkingRequired,
    terraceRequired: terraceRequired,
    gardenRequired: gardenRequired,
  );
}

class TenantProfileModel {
  final double? monthlyCapacity;
  final String? preferredDuration;
  final String? leaseType;
  final int numberOfLeasesSigned;
  final int incidents;

  TenantProfileModel({
    this.monthlyCapacity,
    this.preferredDuration,
    this.leaseType,
    this.numberOfLeasesSigned = 0,
    this.incidents = 0,
  });

  factory TenantProfileModel.fromJson(Map<String, dynamic> json) =>
      TenantProfileModel(
        monthlyCapacity: json['monthlyCapacity']?.toDouble(),
        preferredDuration: json['preferredDuration'],
        leaseType: json['leaseType'],
        numberOfLeasesSigned: json['numberOfLeasesSigned'] ?? 0,
        incidents: json['incidents'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'monthlyCapacity': monthlyCapacity,
    'preferredDuration': preferredDuration,
    'leaseType': leaseType,
    'numberOfLeasesSigned': numberOfLeasesSigned,
    'incidents': incidents,
  };

  TenantProfile toEntity() => TenantProfile(
    monthlyCapacity: monthlyCapacity,
    preferredDuration: preferredDuration,
    leaseType: leaseType,
    numberOfLeasesSigned: numberOfLeasesSigned,
    incidents: incidents,
  );
}

class OwnerProfileModel {
  final List<String> portfolioPropertyIds;
  final String? strategy;
  final double? serenityIndex;

  OwnerProfileModel({
    this.portfolioPropertyIds = const [],
    this.strategy,
    this.serenityIndex,
  });

  factory OwnerProfileModel.fromJson(Map<String, dynamic> json) =>
      OwnerProfileModel(
        portfolioPropertyIds: List<String>.from(
          json['portfolioPropertyIds'] ?? [],
        ),
        strategy: json['strategy'],
        serenityIndex: json['serenityIndex']?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
    'portfolioPropertyIds': portfolioPropertyIds,
    'strategy': strategy,
    'serenityIndex': serenityIndex,
  };

  OwnerProfile toEntity() => OwnerProfile(
    portfolioPropertyIds: portfolioPropertyIds,
    strategy: strategy,
    serenityIndex: serenityIndex,
  );
}

class ContactInteractionModel {
  final String type;
  final DateTime date;
  final String? propertyId;
  final String? dealId;
  final String? notes;
  final String createdBy;

  ContactInteractionModel({
    required this.type,
    required this.date,
    this.propertyId,
    this.dealId,
    this.notes,
    required this.createdBy,
  });

  factory ContactInteractionModel.fromJson(Map<String, dynamic> json) =>
      ContactInteractionModel(
        type: (json['type'] as String?) ?? '',
        date: json['date'] != null
            ? (DateTime.tryParse(json['date'].toString()) ?? DateTime.now())
            : DateTime.now(),
        propertyId: (json['propertyId'] as String?),
        dealId: (json['dealId'] as String?),
        notes: (json['notes'] as String?),
        createdBy: (json['createdBy'] as String?) ?? '',
      );

  Map<String, dynamic> toJson() => {
    'type': type,
    'date': date.toIso8601String(),
    'propertyId': propertyId,
    'dealId': dealId,
    'notes': notes,
    'createdBy': createdBy,
  };

  ContactInteraction toEntity() => ContactInteraction(
    type: type,
    date: date,
    propertyId: propertyId,
    dealId: dealId,
    notes: notes,
    createdBy: createdBy,
  );
}

class ContactModel {
  final String id;
  final String? contactCode;
  final String agencyId;
  final List<String> roles;
  final String relationStatus;
  final String? source;
  final String? title;
  final String firstName;
  final String lastName;
  final String email;
  final List<String> phoneNumbers;
  final String? preferredContactMethod;
  final String? language;
  final String? timezone;
  final List<String> tags;
  final int? trustScore;
  final BuyerProfileModel? buyerProfile;
  final TenantProfileModel? tenantProfile;
  final OwnerProfileModel? ownerProfile;
  final List<String> linkedPropertyIds;
  final List<String> linkedDealIds;
  final List<ContactInteractionModel> interactions;
  final double? matchScore;
  final double? heatScore;
  final DateTime? lastInteractionDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  ContactModel({
    required this.id,
    this.contactCode,
    required this.agencyId,
    required this.roles,
    required this.relationStatus,
    this.source,
    this.title,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumbers = const [],
    this.preferredContactMethod,
    this.language,
    this.timezone,
    this.tags = const [],
    this.trustScore,
    this.buyerProfile,
    this.tenantProfile,
    this.ownerProfile,
    this.linkedPropertyIds = const [],
    this.linkedDealIds = const [],
    this.interactions = const [],
    this.matchScore,
    this.heatScore,
    this.lastInteractionDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: (json['id'] as String?) ?? '',
      contactCode: (json['contactCode'] as String?),
      agencyId: (json['agencyId'] as String?) ?? '',
      roles:
          ((json['roles'] as List?)?.whereType<String>().toList()) ?? const [],
      relationStatus: (json['relationStatus'] as String?) ?? '',
      source: (json['source'] as String?),
      title: (json['title'] as String?) ?? '',
      firstName: (json['firstName'] as String?) ?? '',
      lastName: (json['lastName'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      phoneNumbers:
          ((json['phoneNumbers'] as List?)?.whereType<String>().toList()) ??
          const [],
      preferredContactMethod: (json['preferredContactMethod'] as String?),
      language: (json['language'] as String?) ?? '',
      timezone: (json['timezone'] as String?) ?? '',
      tags: ((json['tags'] as List?)?.whereType<String>().toList()) ?? const [],
      trustScore: json['trustScore'] is num
          ? (json['trustScore'] as num).toInt()
          : null,
      buyerProfile: json['buyerProfile'] != null && json['buyerProfile'] is Map
          ? BuyerProfileModel.fromJson(
              Map<String, dynamic>.from(json['buyerProfile']),
            )
          : null,
      tenantProfile:
          json['tenantProfile'] != null && json['tenantProfile'] is Map
          ? TenantProfileModel.fromJson(
              Map<String, dynamic>.from(json['tenantProfile']),
            )
          : null,
      ownerProfile: json['ownerProfile'] != null && json['ownerProfile'] is Map
          ? OwnerProfileModel.fromJson(
              Map<String, dynamic>.from(json['ownerProfile']),
            )
          : null,
      linkedPropertyIds:
          ((json['linkedPropertyIds'] as List?)
              ?.whereType<String>()
              .toList()) ??
          const [],
      linkedDealIds:
          ((json['linkedDealIds'] as List?)?.whereType<String>().toList()) ??
          const [],
      interactions:
          (json['interactions'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map((e) => ContactInteractionModel.fromJson(e))
              .toList() ??
          const [],
      matchScore: json['matchScore'] is num
          ? (json['matchScore'] as num).toDouble()
          : null,
      heatScore: json['heatScore'] is num
          ? (json['heatScore'] as num).toDouble()
          : null,
      lastInteractionDate: json['lastInteractionDate'] != null
          ? (DateTime.tryParse(json['lastInteractionDate'].toString()))
          : null,
      notes: (json['notes'] as String?) ?? '',
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? (DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'contactCode': contactCode,
    'agencyId': agencyId,
    'roles': roles,
    'relationStatus': relationStatus,
    'source': source,
    'title': title,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phoneNumbers': phoneNumbers,
    'preferredContactMethod': preferredContactMethod,
    'language': language,
    'timezone': timezone,
    'tags': tags,
    'trustScore': trustScore,
    'buyerProfile': buyerProfile?.toJson(),
    'tenantProfile': tenantProfile?.toJson(),
    'ownerProfile': ownerProfile?.toJson(),
    'linkedPropertyIds': linkedPropertyIds,
    'linkedDealIds': linkedDealIds,
    'interactions': interactions.map((e) => e.toJson()).toList(),
    'matchScore': matchScore,
    'heatScore': heatScore,
    'lastInteractionDate': lastInteractionDate?.toIso8601String(),
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  Contact toEntity() => Contact(
    id: id,
    contactCode: contactCode,
    agencyId: agencyId,
    roles: roles.map(_parseRole).whereType<ContactRole>().toList(),
    relationStatus: _parseRelationStatus(relationStatus),
    source: source != null ? _parseSource(source!) : null,
    title: title,
    firstName: firstName,
    lastName: lastName,
    email: email,
    phoneNumbers: phoneNumbers,
    preferredContactMethod: preferredContactMethod != null
        ? _parseContactMethod(preferredContactMethod!)
        : null,
    language: language,
    timezone: timezone,
    tags: tags,
    trustScore: trustScore,
    buyerProfile: buyerProfile?.toEntity(),
    tenantProfile: tenantProfile?.toEntity(),
    ownerProfile: ownerProfile?.toEntity(),
    linkedPropertyIds: linkedPropertyIds,
    linkedDealIds: linkedDealIds,
    interactions: interactions.map((e) => e.toEntity()).toList(),
    matchScore: matchScore,
    heatScore: heatScore,
    lastInteractionDate: lastInteractionDate,
    notes: notes,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  static ContactRole? _parseRole(String role) {
    final normalized = role.trim().toLowerCase();
    switch (normalized) {
      case 'owner':
      case 'proprietaire':
      case 'propriétaire':
        return ContactRole.owner;
      case 'buyer':
      case 'acheteur':
      case 'acquereur':
      case 'acquéreur':
        return ContactRole.buyer;
      case 'loueur':
      case 'locataire':
      case 'tenant':
        return ContactRole.tenant;
      case 'seller':
      case 'vendeur':
        return ContactRole.seller;
      case 'investor':
      case 'investisseur':
        return ContactRole.investor;
      case 'notary':
      case 'notaire':
        return ContactRole.notary;
      case 'propertymanager':
      case 'property_manager':
      case 'syndic':
      case 'property manager':
        return ContactRole.propertyManager;
      default:
        return null;
    }
  }

  static RelationStatus _parseRelationStatus(String status) {
    switch (status) {
      case 'Prospect':
        return RelationStatus.prospect;
      case 'EnNegociation':
        return RelationStatus.enNegociation;
      case 'ClientActif':
        return RelationStatus.clientActif;
      case 'ClientRecurrent':
        return RelationStatus.clientRecurrent;
      case 'Inactif':
        return RelationStatus.inactif;
      case 'Archive':
        return RelationStatus.archive;
      default:
        return RelationStatus.prospect;
    }
  }

  static ContactSource _parseSource(String source) {
    switch (source) {
      case 'ReferenceClient':
        return ContactSource.referenceClient;
      case 'Courtier':
        return ContactSource.courtier;
      case 'PortailWeb':
        return ContactSource.portailWeb;
      case 'VisiteLibre':
        return ContactSource.visiteLibre;
      case 'ReseauxSociaux':
        return ContactSource.reseauxSociaux;
      default:
        return ContactSource.autre;
    }
  }

  static PreferredContactMethod _parseContactMethod(String method) {
    switch (method) {
      case 'Email':
        return PreferredContactMethod.email;
      case 'Telephone':
        return PreferredContactMethod.telephone;
      case 'SMS':
        return PreferredContactMethod.sms;
      case 'WhatsApp':
        return PreferredContactMethod.whatsApp;
      default:
        return PreferredContactMethod.email;
    }
  }
}
