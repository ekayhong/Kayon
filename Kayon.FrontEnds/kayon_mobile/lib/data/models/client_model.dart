import '../../domain/entities/client.dart';

class ClientModel {
  const ClientModel({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    required this.phone,
  });

  final String id;
  final String name;
  final String role;
  final String email;
  final String phone;

  Client toEntity() {
    return Client(id: id, name: name, role: role, email: email, phone: phone);
  }
}
