/// User Profile Providers with State Management
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/cache/cache_config.dart';
import '../../domain/usecases/get_user_by_id_usecase.dart';
import '../../domain/usecases/update_profile_usecase.dart';
import '../../domain/usecases/upload_profile_photo_usecase.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/models/user_model.dart';
import '../../../../core/di/service_locator.dart';
import '../../../login/presentation/providers/auth_notifier.dart';
import '../../../login/data/models/auth_state.dart';
import 'dart:async';

// ============================================================================
// PROVIDERS
// ============================================================================

/// Repository provider for user operations
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return getIt<UserRepository>();
});

/// UseCase provider for updating profile
final updateProfileUseCaseProvider = Provider<UpdateProfileUseCase>((ref) {
  final repository = ref.watch(userRepositoryProvider);
  return UpdateProfileUseCase(repository);
});

final uploadProfilePhotoUseCaseProvider = Provider<UploadProfilePhotoUseCase>((
  ref,
) {
  final repository = ref.watch(userRepositoryProvider);
  return UploadProfilePhotoUseCase(repository);
});

final getUserByIdUseCaseProvider = Provider<GetUserByIdUseCase>((ref) {
  final repository = ref.watch(userRepositoryProvider);
  return GetUserByIdUseCase(repository);
});

/// Current user provider (reads from auth state)
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authNotifierProvider);
  return authState.when(
    initial: () => null,
    loading: () => null,
    authenticated: (user) => user,
    unauthenticated: () => null,
    error: (_) => null,
  );
});

final userByIdProvider = FutureProvider.autoDispose.family<User, String>((
  ref,
  userId,
) async {
  final timer = Timer(CacheConfig.detailCacheDuration, () {
    ref.invalidateSelf();
  });
  ref.onDispose(() => timer.cancel());

  final useCase = ref.watch(getUserByIdUseCaseProvider);
  return useCase(userId);
});

// ============================================================================
// STATE MANAGEMENT
// ============================================================================

/// Profile form state model
class ProfileFormState {
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String? avatarUrl;
  final bool isLoading;
  final bool isUploadingAvatar;
  final String? errorMessage;
  final String? successMessage;

  ProfileFormState({
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.email,
    this.avatarUrl,
    this.isLoading = false,
    this.isUploadingAvatar = false,
    this.errorMessage,
    this.successMessage,
  });

  ProfileFormState copyWith({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? email,
    String? avatarUrl,
    bool? isLoading,
    bool? isUploadingAvatar,
    String? errorMessage,
    String? successMessage,
  }) {
    return ProfileFormState(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isLoading: isLoading ?? this.isLoading,
      isUploadingAvatar: isUploadingAvatar ?? this.isUploadingAvatar,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

/// Profile form state notifier - Riverpod 3.x API
class ProfileFormNotifier extends Notifier<ProfileFormState> {
  UpdateProfileUseCase get _updateProfileUseCase =>
      ref.read(updateProfileUseCaseProvider);
  UploadProfilePhotoUseCase get _uploadProfilePhotoUseCase =>
      ref.read(uploadProfilePhotoUseCaseProvider);

  @override
  ProfileFormState build() {
    final currentUser = ref.watch(currentUserProvider);

    // Return initial state based on current user
    if (currentUser != null) {
      return ProfileFormState(
        firstName: currentUser.firstName,
        lastName: currentUser.lastName,
        phoneNumber: currentUser.phoneNumber,
        email: currentUser.email,
        avatarUrl: currentUser.avatarUrl,
      );
    } else {
      return ProfileFormState(
        firstName: '',
        lastName: '',
        phoneNumber: '',
        email: '',
      );
    }
  }

  Future<bool> uploadAvatar({
    required List<int> bytes,
    required String filename,
    String? mimeType,
  }) async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      state = state.copyWith(errorMessage: 'Utilisateur non authentifie');
      return false;
    }

    try {
      state = state.copyWith(isUploadingAvatar: true, errorMessage: null);
      final avatarUrl = await _uploadProfilePhotoUseCase.call(
        userId: currentUser.id,
        bytes: bytes,
        filename: filename,
        mimeType: mimeType,
      );
      final displayAvatarUrl = _withAvatarCacheBuster(avatarUrl);

      final syncedUser = User(
        id: currentUser.id,
        civility: currentUser.civility,
        firstName: currentUser.firstName,
        lastName: currentUser.lastName,
        email: currentUser.email,
        phoneNumber: currentUser.phoneNumber,
        avatarUrl: displayAvatarUrl,
        role: currentUser.role,
        agencyId: currentUser.agencyId,
        isActive: currentUser.isActive,
        createdAt: currentUser.createdAt,
        lastLogin: currentUser.lastLogin,
      );
      await ref.read(authNotifierProvider.notifier).syncCurrentUser(syncedUser);

      state = state.copyWith(
        isUploadingAvatar: false,
        avatarUrl: displayAvatarUrl,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isUploadingAvatar: false,
        errorMessage: _parseError(e),
      );
      return false;
    }
  }

  /// Update form field
  void updateField({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? email,
    String? avatarUrl,
  }) {
    state = state.copyWith(
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
      email: email,
      avatarUrl: avatarUrl,
    );
    // Clear messages when user modifies form
    _clearMessages();
  }

  /// Submit profile update
  Future<bool> submitUpdate() async {
    try {
      state = state.copyWith(isLoading: true, errorMessage: null);

      final updatedUser = await _updateProfileUseCase.call(
        firstName: state.firstName.isEmpty ? null : state.firstName,
        lastName: state.lastName.isEmpty ? null : state.lastName,
        phoneNumber: state.phoneNumber.isEmpty ? null : state.phoneNumber,
        email: state.email.isEmpty ? null : state.email,
        avatarUrl: _stripAvatarCacheBuster(state.avatarUrl),
      );
      final displayAvatarUrl = _withAvatarCacheBuster(updatedUser.avatarUrl);

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Profil mis à jour avec succès',
        firstName: updatedUser.firstName,
        lastName: updatedUser.lastName,
        phoneNumber: updatedUser.phoneNumber,
        email: updatedUser.email,
        avatarUrl: displayAvatarUrl,
      );

      final syncedUser = User(
        id: updatedUser.id,
        civility: updatedUser.civility,
        firstName: updatedUser.firstName,
        lastName: updatedUser.lastName,
        email: updatedUser.email,
        phoneNumber: updatedUser.phoneNumber,
        avatarUrl: displayAvatarUrl,
        role: updatedUser.role,
        agencyId: updatedUser.agencyId,
        isActive: updatedUser.isActive,
        createdAt: updatedUser.createdAt,
        lastLogin: updatedUser.lastLogin,
      );

      await ref.read(authNotifierProvider.notifier).syncCurrentUser(syncedUser);

      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: _parseError(e));
      return false;
    }
  }

  /// Clear success/error messages
  void _clearMessages() {
    state = state.copyWith(errorMessage: null, successMessage: null);
  }

  /// Parse error message
  String _parseError(Object error) {
    if (error is Exception) {
      final message = error.toString();
      if (message.contains('409') || message.contains('already exists')) {
        return 'Cet email est déjà utilisé';
      }
      if (message.contains('400')) {
        return 'Données invalides';
      }
      if (message.contains('401') || message.contains('Unauthorized')) {
        return 'Session expirée, veuillez vous reconnecter';
      }
      if (message.contains('500')) {
        return 'Erreur serveur, veuillez réessayer';
      }
    }
    return 'Erreur lors de la mise à jour du profil';
  }

  String? _stripAvatarCacheBuster(String? avatarUrl) {
    if (avatarUrl == null || avatarUrl.trim().isEmpty) {
      return avatarUrl;
    }
    final uri = Uri.tryParse(avatarUrl);
    if (uri == null || !uri.hasQuery) {
      return avatarUrl;
    }

    final query = Map<String, String>.from(uri.queryParameters)..remove('v');
    return uri
        .replace(queryParameters: query.isEmpty ? null : query)
        .toString();
  }

  String? _withAvatarCacheBuster(String? avatarUrl) {
    if (avatarUrl == null || avatarUrl.trim().isEmpty) {
      return avatarUrl;
    }
    final uri = Uri.tryParse(avatarUrl);
    if (uri == null) {
      return avatarUrl;
    }

    final query = Map<String, String>.from(uri.queryParameters)
      ..['v'] = DateTime.now().millisecondsSinceEpoch.toString();
    return uri.replace(queryParameters: query).toString();
  }
}

/// Profile form state provider - Riverpod 3.x API
final profileFormStateProvider =
    NotifierProvider<ProfileFormNotifier, ProfileFormState>(
      ProfileFormNotifier.new,
    );
