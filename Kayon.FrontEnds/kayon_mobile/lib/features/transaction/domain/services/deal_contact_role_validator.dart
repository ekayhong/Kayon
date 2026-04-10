import '../../../contact/domain/entities/contact.dart';

class DealContactRoleValidator {
  const DealContactRoleValidator._();

  static bool hasRole(Contact contact, ContactRole role) {
    final roles = contact.roles;
    if (roles.contains(role)) {
      return true;
    }

    switch (role) {
      case ContactRole.buyer:
        return contact.buyerProfile != null;
      case ContactRole.tenant:
        return contact.tenantProfile != null;
      case ContactRole.owner:
        return contact.ownerProfile != null ||
            roles.contains(ContactRole.seller) ||
            roles.contains(ContactRole.owner);
      default:
        return false;
    }
  }

  static bool canBeBuyer(Contact contact) {
    return hasRole(contact, ContactRole.buyer);
  }

  static bool canBeTenant(Contact contact) {
    return hasRole(contact, ContactRole.tenant);
  }

  static bool canBeSellerOwner(Contact contact) {
    return hasRole(contact, ContactRole.owner);
  }

  static String roleTag(Contact contact) {
    final isBuyer = canBeBuyer(contact);
    final isTenant = canBeTenant(contact);
    final isOwner = canBeSellerOwner(contact);

    if (isOwner && isBuyer) {
      return 'Vendeur/Acheteur';
    }
    if (isOwner) {
      return 'Vendeur/Proprietaire';
    }
    if (isBuyer && isTenant) {
      return 'Acheteur/Locataire';
    }
    if (isBuyer) {
      return 'Acheteur';
    }
    if (isTenant) {
      return 'Locataire';
    }
    return 'Contact';
  }
}
