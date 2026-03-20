import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';

class GetUserByIdUseCase {
  final UserRepository repository;

  GetUserByIdUseCase(this.repository);

  Future<User> call(String userId) {
    return repository.getUserById(userId);
  }
}
