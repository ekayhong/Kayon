import '../entities/client.dart';

abstract class ClientActionRepository {
  Future<void> shareClient(Client client);
  Future<void> printClient(Client client);
}
