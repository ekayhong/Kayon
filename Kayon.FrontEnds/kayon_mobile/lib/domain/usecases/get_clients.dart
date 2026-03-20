import '../entities/client.dart';
import '../repositories/client_repository.dart';

class GetClients {
  GetClients(this._repository);

  final ClientRepository _repository;

  Future<List<Client>> call() => _repository.fetchClients();
}
