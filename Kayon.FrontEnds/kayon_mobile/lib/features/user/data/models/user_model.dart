/// User Model
/// Defines user structure and roles
library;

enum Civility { mrs, mr, doctor, professor, master }

class User {
  final String id;
  final Civility civility;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String? avatarUrl;
  final UserRole? role;
  final String? agencyId;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLogin;

  User({
    required this.id,
    required this.civility,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    this.avatarUrl,
    this.role,
    this.agencyId,
    this.isActive = true,
    required this.createdAt,
    this.lastLogin,
  });

  String get fullName => '$firstName $lastName';

  factory User.fromJson(Map<String, dynamic> json) {
    try {
      final id = json['id']?.toString() ?? '';
      final civilityStr = json['civility'];
      final civility = civilityStr != null && civilityStr is String
          ? _parseCivility(civilityStr)
          : Civility.mr;
      final firstName = json['firstName']?.toString() ?? '';
      final lastName = json['lastName']?.toString() ?? '';
      final email = json['email']?.toString() ?? '';
      final phoneNumber =
          json['phoneNumber']?.toString() ?? json['phone']?.toString() ?? '';
      final avatarUrl =
          json['avatarUrl']?.toString() ?? json['profileImageUrl']?.toString();
      final roleStr = json['role'];
      UserRole? role;
      if (roleStr != null && roleStr is String) {
        // Try byName first, then by displayName
        try {
          role = UserRole.values.byName(roleStr);
        } catch (_) {
          role = UserRole.values.firstWhere(
            (e) => e.displayName == roleStr,
            orElse: () => UserRole.none,
          );
          if (role == UserRole.none && roleStr != 'None') {
            final parsed = int.tryParse(roleStr);
            if (parsed != null) {
              role = _roleFromInt(parsed);
            } else {
              role = null;
            }
          }
        }
      } else if (roleStr is int) {
        role = _roleFromInt(roleStr);
      } else if (roleStr is num) {
        role = _roleFromInt(roleStr.toInt());
      } else {
        role = null;
      }
      final isActive = json['isActive'] ?? true;
      final createdAtStr = json['createdAt']?.toString();
      final createdAt = createdAtStr != null
          ? DateTime.parse(createdAtStr)
          : DateTime.now();
      final lastLoginStr = json['lastLogin']?.toString();
      final lastLogin = lastLoginStr != null
          ? DateTime.parse(lastLoginStr)
          : null;
      final agencyId = json['agencyId']?.toString();

      final user = User(
        id: id,
        civility: civility,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phoneNumber: phoneNumber,
        avatarUrl: avatarUrl,
        role: role,
        agencyId: agencyId,
        isActive: isActive,
        createdAt: createdAt,
        lastLogin: lastLogin,
      );
      return user;
    } catch (e) {
      rethrow;
    }
  }

  static UserRole _roleFromInt(int value) {
    switch (value) {
      case 0:
        return UserRole.admin;
      case 1:
        return UserRole.commercial;
      case 2:
        return UserRole.secretary;
      default:
        return UserRole.none;
    }
  }

  static Civility _parseCivility(String value) {
    final normalized = value.trim().toLowerCase();
    for (final civility in Civility.values) {
      if (civility.name == normalized) return civility;
    }
    return Civility.mr;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'civility': civility.name,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'avatarUrl': avatarUrl,
      'role': role?.name,
      'agencyId': agencyId,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'lastLogin': lastLogin?.toIso8601String(),
    };
  }
}

enum UserRole {
  none('None'),
  admin('Administrator'),
  commercial('Commercial'),
  secretary('Secretary');

  final String displayName;
  const UserRole(this.displayName);
}
