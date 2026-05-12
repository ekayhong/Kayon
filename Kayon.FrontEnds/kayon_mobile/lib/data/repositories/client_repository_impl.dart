import '../../domain/entities/client.dart';
import '../../domain/repositories/client_repository.dart';
import '../demo/demo_data.dart';

class ClientRepositoryImpl implements ClientRepository {
  @override
  Future<List<Client>> fetchClients() async {
    return DemoData.clients.map((item) => item.toEntity()).toList();
  }
}
