import 'package:flutter/foundation.dart';

import '../../domain/entities/client.dart';
import '../../domain/repositories/client_action_repository.dart';

class ClientActionRepositoryImpl implements ClientActionRepository {
  @override
  Future<void> shareClient(Client client) async {
    debugPrint('Share client: ${client.id}');
  }

  @override
  Future<void> printClient(Client client) async {
    debugPrint('Print client: ${client.id}');
  }
}
