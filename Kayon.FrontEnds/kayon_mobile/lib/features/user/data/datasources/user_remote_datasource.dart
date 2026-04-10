import 'package:dio/dio.dart';
import '../models/user_model.dart';

class UserRemoteDatasource {
  Future<User> getUserById(String id) async {
    try {
      final response = await dio.get('/users/$id');

      if (response.statusCode != 200) {
        throw Exception('Failed to load user: ${response.statusCode}');
      }

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final nestedData = data['data'];
        if (nestedData is Map<String, dynamic>) {
          return User.fromJson(nestedData);
        }
        return User.fromJson(data);
      }

      throw Exception('Invalid user payload');
    } catch (e) {
      throw Exception('Error loading user: $e');
    }
  }

  Future<User> updateProfile({
    required String id,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? avatarUrl,
  }) async {
    try {
      final payload = <String, dynamic>{
        'firstName': ?firstName,
        'lastName': ?lastName,
        'email': ?email,
        'phoneNumber': ?phoneNumber,
        'profileImageUrl': ?avatarUrl,
      };

      final response = await dio.put('/users/$id', data: payload);

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to update profile: ${response.statusCode}');
      }

      final currentUserResponse = await dio.get('/auth/me');
      if (currentUserResponse.statusCode == 200) {
        final data = currentUserResponse.data;
        if (data is Map<String, dynamic>) {
          final nestedData = data['data'];
          if (nestedData is Map<String, dynamic>) {
            return User.fromJson(nestedData);
          }
          return User.fromJson(data);
        }
      }

      throw Exception('Failed to retrieve updated profile');
    } catch (e) {
      throw Exception('Error updating profile: $e');
    }
  }

  Future<String> uploadProfilePhoto({
    required String userId,
    required List<int> bytes,
    required String filename,
    String? mimeType,
  }) async {
    try {
      final formData = FormData();
      formData.files.add(
        MapEntry('file', MultipartFile.fromBytes(bytes, filename: filename)),
      );

      final response = await dio.post(
        '/users/$userId/profile-image',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
          headers: {'x-file-content-type': ?mimeType},
        ),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
          'Failed to upload profile photo: ${response.statusCode}',
        );
      }

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final direct =
            data['profileImageUrl'] ?? data['avatarUrl'] ?? data['url'];
        if (direct is String && direct.isNotEmpty) {
          return direct;
        }

        final nestedData = data['data'];
        if (nestedData is Map<String, dynamic>) {
          final nestedUrl =
              nestedData['profileImageUrl'] ??
              nestedData['avatarUrl'] ??
              nestedData['url'];
          if (nestedUrl is String && nestedUrl.isNotEmpty) {
            return nestedUrl;
          }
        }
      }

      throw Exception('Upload response does not contain an image URL');
    } catch (e) {
      throw Exception('Error uploading profile photo: $e');
    }
  }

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
    try {
      final response = await dio.put(
        '/users/$id',
        data: {
          'civility': _toBackendCivility(civility),
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'phoneNumber': phoneNumber,
          if (role != null) 'role': _toBackendRole(role),
          'isActive': isActive,
        },
      );
      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      } else if (response.statusCode == 204) {
        final refreshed = await dio.get('/users/$id');
        if (refreshed.statusCode == 200) {
          return User.fromJson(refreshed.data);
        }
        throw Exception(
          'Failed to fetch updated user: ${refreshed.statusCode}',
        );
      } else {
        throw Exception('Failed to update user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating user: $e');
    }
  }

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
    try {
      final response = await dio.post(
        '/Agencies/$agencyId/users',
        data: {
          'civility': _toBackendCivility(civility),
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'phone': phoneNumber,
          'role': _toBackendRole(role),
        },
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return User.fromJson(response.data);
      } else {
        throw Exception('Failed to create user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating user: $e');
    }
  }

  final Dio dio;

  UserRemoteDatasource(this.dio);

  String _toBackendCivility(Civility civility) {
    switch (civility) {
      case Civility.mrs:
        return 'Mrs';
      case Civility.mr:
        return 'Mr';
      case Civility.doctor:
        return 'Doctor';
      case Civility.professor:
        return 'Professor';
      case Civility.master:
        return 'Master';
    }
  }

  String _toBackendRole(UserRole role) {
    if (role == UserRole.none) {
      return UserRole.commercial.displayName;
    }
    return role.displayName;
  }

  Future<List<User>> getAgencyUsers({
    required String agencyId,
    required int page,
    required int pageSize,
    String? search,
  }) async {
    try {
      final queryParams = {
        'page': page,
        'pageSize': pageSize,
        if (search != null && search.isNotEmpty) 'search': search,
      };

      final response = await dio.get(
        '/agencies/$agencyId/users',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return data.map((u) => User.fromJson(u)).toList();
        } else if (data is Map && data.containsKey('items')) {
          return ((data['items'] ?? []) as List)
              .map((u) => User.fromJson(u))
              .toList();
        }
        return [];
      } else {
        throw Exception('Failed to load agency users: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading agency users: $e');
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      final response = await dio.delete('/users/$userId');
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting user: $e');
    }
  }
}
