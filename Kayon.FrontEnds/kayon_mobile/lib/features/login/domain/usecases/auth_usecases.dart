/// Auth Use Cases
library;

import '../../../user/data/repositories/user_repository.dart';
import '../../../user/data/models/user_model.dart';
import '../../../login/data/repositories/auth_repository.dart'; // Ensure this path matches where AuthRepository is defined

class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  Future<AuthResult> call(
    String email,
    String password, {
    String? altchaPayload,
  }) {
    return repository.login(email, password, altchaPayload: altchaPayload);
  }
}

class SignupUseCase {
  final AuthRepository repository;

  SignupUseCase(this.repository);

  Future<AuthResult> call({
    required String civility,
    required String firstName,
    required String lastName,
    required String email,
    required String phoneNumber,
    required String password,
    String? address,
    String? altchaPayload,
  }) {
    return repository.signup(
      civility: civility,
      firstName: firstName,
      lastName: lastName,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
      address: address,
      altchaPayload: altchaPayload,
    );
  }
}

class LogoutUseCase {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  Future<AuthResult> call() async {
    await repository.logout();
    // AuthResult.success requires 2 arguments: user and accessToken. For logout, both can be null or empty.
    return AuthResult.success(null, null);
  }
}

class UpdateProfileUseCase {
  final UserRepository repository;

  UpdateProfileUseCase(this.repository);

  Future<User> call({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? avatarUrl,
    String? email,
  }) {
    return repository.updateProfile(
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
      avatarUrl: avatarUrl,
      email: email,
    );
  }
}
