import '../repositories/contact_repository.dart';

class ReserveContactReferenceUseCase {
  final ContactRepository repository;

  ReserveContactReferenceUseCase(this.repository);

  Future<String> call({required String agencyId}) {
    return repository.reserveContactReference(agencyId: agencyId);
  }
}
