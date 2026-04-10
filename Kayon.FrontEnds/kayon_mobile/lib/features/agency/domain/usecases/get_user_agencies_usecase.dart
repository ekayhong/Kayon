import '../entities/address.dart';
import '../repositories/agency_repository.dart';

/// Use case pour récupérer les agences accessibles par l'utilisateur courant
class GetUserAgenciesUsecase {
  final AgencyRepository repository;

  GetUserAgenciesUsecase(this.repository);

  Future<List<Agency>> call() async {
    // Pour l'instant, on récupère toutes les agences
    return repository.getAgencies(page: 1);
  }
}
