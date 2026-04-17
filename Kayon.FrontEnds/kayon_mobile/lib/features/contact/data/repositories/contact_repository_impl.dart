import '../../domain/entities/contact.dart';
import '../../domain/repositories/contact_repository.dart';
import '../datasources/contact_remote_datasource.dart';
import '../models/contact_model.dart';

class ContactRepositoryImpl implements ContactRepository {
  final ContactRemoteDataSource remoteDataSource;

  ContactRepositoryImpl(this.remoteDataSource);

  @override
  Future<String> reserveContactReference({required String agencyId}) {
    return remoteDataSource.reserveContactReference(agencyId: agencyId);
  }

  @override
  Future<Map<String, dynamic>> getContacts({
    List<ContactRole>? roles,
    String? contactType,
    RelationStatus? relationStatus,
    List<String>? tags,
    String? search,
    String? agencyId,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final rolesStr = roles?.map(_roleToString).toList();
      final statusStr = relationStatus != null
          ? _statusToString(relationStatus)
          : null;

      final result = await remoteDataSource.getContacts(
        contactType: contactType,
        roles: rolesStr,
        relationStatus: statusStr,
        tags: tags,
        search: search,
        agencyId: agencyId,
        page: page,
        pageSize: pageSize,
      );

      final items = result['items'] as List? ?? [];
      final totalCount = result['totalCount'] as int? ?? 0;

      final contacts = items
          .map((json) => ContactModel.fromJson(json).toEntity())
          .toList();

      return {'contacts': contacts, 'totalCount': totalCount};
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Contact> getContactById(String id) async {
    final model = await remoteDataSource.getContactById(id);
    return model.toEntity();
  }

  @override
  Future<Contact> createContact(Contact contact) async {
    final data = _contactToJson(contact);
    final model = await remoteDataSource.createContact(data);
    return model.toEntity();
  }

  @override
  Future<Contact> updateContact(String id, Contact contact) async {
    final data = _contactToJson(contact);
    final model = await remoteDataSource.updateContact(id, data);
    return model.toEntity();
  }

  @override
  Future<void> deleteContact(String id) async {
    await remoteDataSource.deleteContact(id);
  }

  @override
  Future<void> addInteraction(String id, ContactInteraction interaction) async {
    final data = {
      'type': interaction.type,
      'date': interaction.date.toIso8601String(),
      'propertyId': interaction.propertyId,
      'dealId': interaction.dealId,
      'notes': interaction.notes,
    };
    await remoteDataSource.addInteraction(id, data);
  }

  @override
  Future<void> deleteInteraction(String id, int interactionIndex) async {
    await remoteDataSource.deleteInteraction(id, interactionIndex);
  }

  String _roleToString(ContactRole role) {
    switch (role) {
      case ContactRole.owner:
        return 'Owner';
      case ContactRole.buyer:
        return 'Buyer';
      case ContactRole.tenant:
        return 'Tenant';
      case ContactRole.seller:
        return 'Seller';
      case ContactRole.investor:
        return 'Investor';
      case ContactRole.notary:
        return 'Notary';
      case ContactRole.propertyManager:
        return 'PropertyManager';
    }
  }

  String _statusToString(RelationStatus status) {
    switch (status) {
      case RelationStatus.prospect:
        return 'Prospect';
      case RelationStatus.enNegociation:
        return 'EnNegociation';
      case RelationStatus.clientActif:
        return 'ClientActif';
      case RelationStatus.clientRecurrent:
        return 'ClientRecurrent';
      case RelationStatus.inactif:
        return 'Inactif';
      case RelationStatus.archive:
        return 'Archive';
    }
  }

  Map<String, dynamic> _contactToJson(Contact contact) {
    final json = <String, dynamic>{
      'roles': contact.roles.map(_roleToString).toList(),
      'relationStatus': _statusToString(contact.relationStatus),
      'lastName': contact.lastName,
      'phoneNumbers': contact.phoneNumbers,
      'tags': contact.tags,
      'linkedPropertyIds': contact.linkedPropertyIds,
      'linkedDealIds': contact.linkedDealIds,
    };

    if (contact.agencyId.isNotEmpty) {
      json['agencyId'] = contact.agencyId;
    }
    if (contact.contactCode != null && contact.contactCode!.isNotEmpty) {
      json['contactCode'] = contact.contactCode;
    }
    if (contact.source != null) {
      json['source'] = contact.source!.name;
    }
    if (contact.title != null && contact.title!.isNotEmpty) {
      json['title'] = contact.title;
    }
    if (contact.firstName.isNotEmpty) {
      json['firstName'] = contact.firstName;
    }
    if (contact.email.isNotEmpty) {
      json['email'] = contact.email;
    }
    if (contact.preferredContactMethod != null) {
      json['preferredContactMethod'] = contact.preferredContactMethod!.name;
    }
    if (contact.language != null && contact.language!.isNotEmpty) {
      json['language'] = contact.language;
    }
    if (contact.timezone != null && contact.timezone!.isNotEmpty) {
      json['timezone'] = contact.timezone;
    }
    if (contact.trustScore != null) {
      json['trustScore'] = contact.trustScore;
    }
    if (contact.notes != null && contact.notes!.isNotEmpty) {
      json['notes'] = contact.notes;
    }

    if (contact.buyerProfile != null) {
      json['buyerProfile'] = {
        'transactionTypesWanted': _normalizeTransactionTypesWanted(
          contact.buyerProfile!.transactionTypesWanted,
        ),
        'strictTransactionType': contact.buyerProfile!.strictTransactionType,
        'strictPropertyType': contact.buyerProfile!.strictPropertyType,
        'strictBudget': contact.buyerProfile!.strictBudget,
        'strictSurface': contact.buyerProfile!.strictSurface,
        'strictRooms': contact.buyerProfile!.strictRooms,
        'strictBedrooms': contact.buyerProfile!.strictBedrooms,
        'strictFeatures': contact.buyerProfile!.strictFeatures,
        'strictGeoLocation': contact.buyerProfile!.strictGeoLocation,
        'strictBudgetMin': contact.buyerProfile!.strictBudgetMin,
        'strictBudgetMax': contact.buyerProfile!.strictBudgetMax,
        'strictPreferredNeighborhoods':
            contact.buyerProfile!.strictPreferredNeighborhoods,
        'strictPreferredCities': contact.buyerProfile!.strictPreferredCities,
        'strictPreferredPostalCodes':
            contact.buyerProfile!.strictPreferredPostalCodes,
        'strictMinRooms': contact.buyerProfile!.strictMinRooms,
        'strictMaxRooms': contact.buyerProfile!.strictMaxRooms,
        'strictMinBedrooms': contact.buyerProfile!.strictMinBedrooms,
        'strictMaxBedrooms': contact.buyerProfile!.strictMaxBedrooms,
        'strictMinLivingArea': contact.buyerProfile!.strictMinLivingArea,
        'strictMaxLivingArea': contact.buyerProfile!.strictMaxLivingArea,
        'strictParkingRequired': contact.buyerProfile!.strictParkingRequired,
        'strictTerraceRequired': contact.buyerProfile!.strictTerraceRequired,
        'strictGardenRequired': contact.buyerProfile!.strictGardenRequired,
        'budgetMin': contact.buyerProfile!.budgetMin,
        'budgetMax': contact.buyerProfile!.budgetMax,
        'financingStatus': contact.buyerProfile!.financingStatus,
        'purchaseHorizon': contact.buyerProfile!.purchaseHorizon,
        'propertyTypesWanted': contact.buyerProfile!.propertyTypesWanted,
        'preferredNeighborhoods': contact.buyerProfile!.preferredNeighborhoods,
        'preferredCities': contact.buyerProfile!.preferredCities,
        'preferredPostalCodes': contact.buyerProfile!.preferredPostalCodes,
        'renovationTolerance': contact.buyerProfile!.renovationTolerance,
        'minRooms': contact.buyerProfile!.minRooms,
        'maxRooms': contact.buyerProfile!.maxRooms,
        'minBedrooms': contact.buyerProfile!.minBedrooms,
        'maxBedrooms': contact.buyerProfile!.maxBedrooms,
        'minLivingArea': contact.buyerProfile!.minLivingArea,
        'maxLivingArea': contact.buyerProfile!.maxLivingArea,
        'parkingRequired': contact.buyerProfile!.parkingRequired,
        'terraceRequired': contact.buyerProfile!.terraceRequired,
        'gardenRequired': contact.buyerProfile!.gardenRequired,
      };
    }

    if (contact.tenantProfile != null) {
      json['tenantProfile'] = {
        'monthlyCapacity': contact.tenantProfile!.monthlyCapacity,
        'preferredDuration': contact.tenantProfile!.preferredDuration,
        'leaseType': contact.tenantProfile!.leaseType,
        'numberOfLeasesSigned': contact.tenantProfile!.numberOfLeasesSigned,
        'incidents': contact.tenantProfile!.incidents,
      };
    }

    if (contact.ownerProfile != null) {
      json['ownerProfile'] = {
        'portfolioPropertyIds': contact.ownerProfile!.portfolioPropertyIds,
        'strategy': contact.ownerProfile!.strategy,
        'serenityIndex': contact.ownerProfile!.serenityIndex,
      };
    }

    return json;
  }

  List<String> _normalizeTransactionTypesWanted(List<String> values) {
    return values.map(_normalizeTransactionTypeValue).toList();
  }

  String _normalizeTransactionTypeValue(String value) {
    final normalized = value
        .trim()
        .toLowerCase()
        .replaceAll(' ', '')
        .replaceAll('_', '');

    switch (normalized) {
      case 'sale':
        return 'Sale';
      case 'rental':
      case 'rent':
        return 'Rental';
      case 'lifeannuity':
      case 'viager':
        return 'LifeAnnuity';
      case 'bareownership':
        return 'BareOwnership';
      case 'usufructsale':
        return 'UsufructSale';
      default:
        return value.trim();
    }
  }
}
