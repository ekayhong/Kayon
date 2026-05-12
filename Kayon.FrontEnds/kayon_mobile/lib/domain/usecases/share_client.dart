import '../entities/client.dart';
import '../repositories/client_action_repository.dart';

class ShareClient {
  const ShareClient(this._repository);

  final ClientActionRepository _repository;

  Future<void> call(Client client) {
    return _repository.shareClient(client);
  }
}
