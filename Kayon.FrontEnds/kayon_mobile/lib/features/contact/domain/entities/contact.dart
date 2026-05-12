enum ContactRole {
  owner,
  buyer,
  tenant,
  seller,
  investor,
  notary,
  propertyManager,
}

enum RelationStatus {
  prospect,
  enNegociation,
  clientActif,
  clientRecurrent,
  inactif,
  archive,
}

enum ContactSource {
  referenceClient,
  courtier,
  portailWeb,
  visiteLibre,
  reseauxSociaux,
  autre,
}

enum PreferredContactMethod { email, telephone, sms, whatsApp }

class BuyerProfile {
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

  BuyerProfile({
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
}

class TenantProfile {
  final double? monthlyCapacity;
  final String? preferredDuration;
  final String? leaseType;
  final int numberOfLeasesSigned;
  final int incidents;

  TenantProfile({
    this.monthlyCapacity,
    this.preferredDuration,
    this.leaseType,
    this.numberOfLeasesSigned = 0,
    this.incidents = 0,
  });
}

class OwnerProfile {
  final List<String> portfolioPropertyIds;
  final String? strategy;
  final double? serenityIndex;

  OwnerProfile({
    this.portfolioPropertyIds = const [],
    this.strategy,
    this.serenityIndex,
  });
}

class ContactInteraction {
  final String type;
  final DateTime date;
  final String? propertyId;
  final String? dealId;
  final String? notes;
  final String createdBy;

  ContactInteraction({
    required this.type,
    required this.date,
    this.propertyId,
    this.dealId,
    this.notes,
    required this.createdBy,
  });
}

class Contact {
  final String id;
  final String? contactCode;
  final String agencyId;
  final List<ContactRole> roles;
  final RelationStatus relationStatus;
  final ContactSource? source;
  final String? title;
  final String firstName;
  final String lastName;
  final String email;
  final List<String> phoneNumbers;
  final PreferredContactMethod? preferredContactMethod;
  final String? language;
  final String? timezone;
  final List<String> tags;
  final int? trustScore;
  final BuyerProfile? buyerProfile;
  final TenantProfile? tenantProfile;
  final OwnerProfile? ownerProfile;
  final List<String> linkedPropertyIds;
  final List<String> linkedDealIds;
  final List<ContactInteraction> interactions;
  final double? matchScore;
  final double? heatScore;
  final DateTime? lastInteractionDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Contact({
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

  String get fullName => '$firstName $lastName'.trim();

  String get displayReference =>
      contactCode != null && contactCode!.trim().isNotEmpty
      ? contactCode!.trim()
      : id;
}
