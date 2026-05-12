/// User Repository Interface and Implementation
library;

import '../models/user_model.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../datasources/user_remote_datasource.dart';
import 'dart:convert';

abstract class UserRepository {
  Future<User> getUserById(String userId);
  Future<User> updateUserInAgency({
    required String id,
    required String firstName,
    required String lastName,
    required String email,
    String? phoneNumber,
    required Civility civility,
    UserRole? role,
    required bool isActive,
  });
  Future<User> createUserInAgency({
    required String agencyId,
    required String firstName,
    required String lastName,
    required String email,
    String? phoneNumber,
    required Civility civility,
    required UserRole role,
    required bool isActive,
    String? notes,
  });
  Future<User> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatarUrl,
    String? email,
  });

  Future<String> uploadProfilePhoto({
    required String userId,
    required List<int> bytes,
    required String filename,
    String? mimeType,
  });

  Future<List<User>> getAgencyUsers({
    required String agencyId,
    required int page,
    required int pageSize,
    String? search,
  });

  Future<void> deleteUser(String userId);
}

class UserRepositoryImpl implements UserRepository {
  @override
  Future<User> getUserById(String userId) async {
    return remoteDatasource.getUserById(userId);
  }

  @override
  Future<User> updateUserInAgency({
    required String id,
    required String firstName,
    required String lastName,
    required String email,
    String? phoneNumber,
    required Civility civility,
    UserRole? role,
    required bool isActive,
  }) async {
    return remoteDatasource.updateUserInAgency(
      id: id,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      civility: civility,
      role: role,
      isActive: isActive,
    );
  }

  @override
  Future<User> createUserInAgency({
    required String agencyId,
    required String firstName,
    required String lastName,
    required String email,
    String? phoneNumber,
    required Civility civility,
    required UserRole role,
    required bool isActive,
    String? notes,
  }) async {
    return remoteDatasource.createUserInAgency(
      agencyId: agencyId,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      civility: civility,
      role: role,
      isActive: isActive,
      notes: notes,
    );
  }

  final UserRemoteDatasource remoteDatasource;

  UserRepositoryImpl(this.remoteDatasource);

  @override
  Future<User> updateProfile({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatarUrl,
    String? email,
  }) async {
    final userJson = await SecureStorageService.getUser();
    if (userJson == null) {
      throw Exception('No user found');
    }

    final userData = Map<String, dynamic>.from(jsonDecode(userJson));
    final userId = userData['id']?.toString();
    if (userId == null || userId.isEmpty) {
      throw Exception('Invalid user id');
    }

    final updatedUser = await remoteDatasource.updateProfile(
      id: userId,
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
      avatarUrl: avatarUrl,
      email: email,
    );

    await SecureStorageService.saveUser(updatedUser.toJson());
    return updatedUser;
  }

  @override
  Future<String> uploadProfilePhoto({
    required String userId,
    required List<int> bytes,
    required String filename,
    String? mimeType,
  }) {
    return remoteDatasource.uploadProfilePhoto(
      userId: userId,
      bytes: bytes,
      filename: filename,
      mimeType: mimeType,
    );
  }

  @override
  Future<List<User>> getAgencyUsers({
    required String agencyId,
    required int page,
    required int pageSize,
    String? search,
  }) async {
    return remoteDatasource.getAgencyUsers(
      agencyId: agencyId,
      page: page,
      pageSize: pageSize,
      search: search,
    );
  }

  @override
  Future<void> deleteUser(String userId) async {
    return remoteDatasource.deleteUser(userId);
  }
}
