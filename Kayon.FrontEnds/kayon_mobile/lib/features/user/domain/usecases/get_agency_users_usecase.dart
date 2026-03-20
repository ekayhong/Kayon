import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';

class GetAgencyUsersUseCase {
  final UserRepository repository;

  GetAgencyUsersUseCase(this.repository);

  Future<List<User>> call({
    required String agencyId,
    int page = 1,
    int pageSize = 50,
    String? search,
  }) async {
    return repository.getAgencyUsers(
      agencyId: agencyId,
      page: page,
      pageSize: pageSize,
      search: search,
    );
  }
}
