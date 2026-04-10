import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../login/domain/usecases/auth_usecases.dart';
import '../../data/repositories/auth_repository_provider.dart';

final signupUseCaseProvider = Provider<SignupUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return SignupUseCase(repository);
});
