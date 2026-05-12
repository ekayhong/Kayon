class Address {
  final String? streetNumber;
  final String? street;
  final String? streetType;
  final String? postalCode;
  final String? city;
  final String? district;
  final String? region;
  final String? country;
  final String? countryCode;
  // Coordinates and other fields can be added as needed

  Address({
    this.streetNumber,
    this.street,
    this.streetType,
    this.postalCode,
    this.city,
    this.district,
    this.region,
    this.country,
    this.countryCode,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    streetNumber: json['streetNumber'] as String?,
    street: json['street'] as String?,
    streetType: json['streetType'] as String?,
    postalCode: json['postalCode'] as String?,
    city: json['city'] as String?,
    district: json['district'] as String?,
    region: json['region'] as String?,
    country: json['country'] as String?,
    countryCode: json['countryCode'] as String?,
  );

  Map<String, dynamic> toJson() => {
    if (streetNumber != null) 'streetNumber': streetNumber,
    if (street != null) 'street': street,
    if (streetType != null) 'streetType': streetType,
    if (postalCode != null) 'postalCode': postalCode,
    if (city != null) 'city': city,
    if (district != null) 'district': district,
    if (region != null) 'region': region,
    if (country != null) 'country': country,
    if (countryCode != null) 'countryCode': countryCode,
  };

  /// Returns a formatted address string for display.
  @override
  String toString() {
    final parts = [
      if (streetNumber != null && streetNumber!.isNotEmpty) streetNumber,
      if (streetType != null && streetType!.isNotEmpty) streetType,
      if (street != null && street!.isNotEmpty) street,
      if (postalCode != null && postalCode!.isNotEmpty) postalCode,
      if (city != null && city!.isNotEmpty) city,
      if (district != null && district!.isNotEmpty) district,
      if (region != null && region!.isNotEmpty) region,
      if (country != null && country!.isNotEmpty) country,
      if (countryCode != null && countryCode!.isNotEmpty) countryCode,
    ];
    return parts.join(', ');
  }

  /// Returns true if any address field is not empty.
  bool get isNotEmpty {
    return [
      streetNumber,
      street,
      streetType,
      postalCode,
      city,
      district,
      region,
      country,
      countryCode,
    ].any((v) => v != null && v.isNotEmpty);
  }
}

class ProfessionalLicense {
  final String? licenseNumber;
  final String? issuedBy;
  final DateTime? issueDate;
  final DateTime? expiryDate;

  ProfessionalLicense({
    this.licenseNumber,
    this.issuedBy,
    this.issueDate,
    this.expiryDate,
  });

  factory ProfessionalLicense.fromJson(Map<String, dynamic> json) =>
      ProfessionalLicense(
        licenseNumber: json['licenseNumber'] as String?,
        issuedBy: json['issuedBy'] as String?,
        issueDate: json['issueDate'] != null
            ? DateTime.parse(json['issueDate'] as String)
            : null,
        expiryDate: json['expiryDate'] != null
            ? DateTime.parse(json['expiryDate'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
    if (licenseNumber != null) 'licenseNumber': licenseNumber,
    if (issuedBy != null) 'issuedBy': issuedBy,
    if (issueDate != null) 'issueDate': issueDate?.toIso8601String(),
    if (expiryDate != null) 'expiryDate': expiryDate?.toIso8601String(),
  };
}

class Agency {
  final String id;
  final String code; // Code unique de l'agence (ex: K7XQ)
  final String legalName;
  final Address address;
  final String phone;
  final String email;
  final String? adminId;
  final String? adminFirstName;
  final String? adminLastName;
  // Informations complémentaires
  final String? businessId;
  final String? establishmentId;
  final String? legalForm;
  final String? nafApeCode;
  final DateTime? creationDate;
  final double? shareCapital;
  final int? staffSize;
  final String? managerName;
  final String? website;
  final String? vatIntraCommunity;
  final String? geographicArea;
  final ProfessionalLicense? professionalLicense;
  final String brandColor; // Couleur d'identification de l'agence (format hex)
  final String? logoUrl; // URL du logo de l'agence

  Agency({
    required this.id,
    this.code = '', // Valeur par défaut pour compatibilité
    required this.legalName,
    required this.address,
    required this.phone,
    required this.email,
    this.adminId,
    this.adminFirstName,
    this.adminLastName,
    this.businessId,
    this.establishmentId,
    this.legalForm,
    this.nafApeCode,
    this.creationDate,
    this.shareCapital,
    this.staffSize,
    this.managerName,
    this.website,
    this.vatIntraCommunity,
    this.geographicArea,
    this.professionalLicense,
    this.brandColor = '#3B82F6', // Bleu par défaut
    this.logoUrl,
  });

  factory Agency.fromJson(Map<String, dynamic> json) {
    return Agency(
      id: json['id'] as String,
      code:
          (json['code'] as String?) ??
          '', // Gérer les anciennes données sans code
      legalName: json['legalName'] as String,
      address: Address.fromJson(json['address'] as Map<String, dynamic>),
      phone: json['phone'] as String,
      email: json['email'] as String,
      adminId: json['adminId'] as String?,
      adminFirstName: json['adminFirstName'] as String?,
      adminLastName: json['adminLastName'] as String?,
      businessId: json['businessId'] as String?,
      establishmentId: json['establishmentId'] as String?,
      legalForm: json['legalForm'] as String?,
      nafApeCode: json['nafApeCode'] as String?,
      creationDate: json['creationDate'] != null
          ? DateTime.parse(json['creationDate'] as String)
          : null,
      shareCapital: json['shareCapital'] != null
          ? (json['shareCapital'] is String
                ? double.tryParse(json['shareCapital'] as String)
                : (json['shareCapital'] as num).toDouble())
          : null,
      staffSize: json['staffSize'] != null
          ? (json['staffSize'] is String
                ? int.tryParse(json['staffSize'] as String)
                : json['staffSize'] as int?)
          : null,
      managerName: json['managerName'] as String?,
      website: json['website'] as String?,
      vatIntraCommunity: json['vatIntraCommunity'] as String?,
      geographicArea: json['geographicArea'] as String?,
      professionalLicense: json['professionalLicense'] != null
          ? ProfessionalLicense.fromJson(
              json['professionalLicense'] as Map<String, dynamic>,
            )
          : null,
      brandColor: (json['brandColor'] as String?) ?? '#3B82F6',
      logoUrl: json['logoUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    if (code.isNotEmpty) 'code': code,
    'legalName': legalName,
    'address': address.toJson(),
    'phone': phone,
    'email': email,
    if (adminId != null) 'adminId': adminId,
    if (adminFirstName != null) 'adminFirstName': adminFirstName,
    if (adminLastName != null) 'adminLastName': adminLastName,
    if (businessId != null) 'businessId': businessId,
    if (establishmentId != null) 'establishmentId': establishmentId,
    if (legalForm != null) 'legalForm': legalForm,
    if (nafApeCode != null) 'nafApeCode': nafApeCode,
    if (creationDate != null) 'creationDate': creationDate?.toIso8601String(),
    if (shareCapital != null) 'shareCapital': shareCapital,
    if (staffSize != null) 'staffSize': staffSize,
    if (managerName != null) 'managerName': managerName,
    if (website != null) 'website': website,
    if (vatIntraCommunity != null) 'vatIntraCommunity': vatIntraCommunity,
    if (geographicArea != null) 'geographicArea': geographicArea,
    if (professionalLicense != null)
      'professionalLicense': professionalLicense?.toJson(),
    'brandColor': brandColor,
    if (logoUrl != null) 'logoUrl': logoUrl,
  };
}
