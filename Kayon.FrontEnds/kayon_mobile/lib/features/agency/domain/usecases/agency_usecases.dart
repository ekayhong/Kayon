import '../entities/address.dart';
import '../repositories/agency_repository.dart';

class GetAgencies {
  final AgencyRepository repository;
  GetAgencies(this.repository);
  Future<List<Agency>> call({int page = 1, String? search}) =>
      repository.getAgencies(page: page, search: search);
}

class GetAgency {
  final AgencyRepository repository;
  GetAgency(this.repository);
  Future<Agency> call(String id) => repository.getAgency(id);
}

class ReserveAgencyCode {
  final AgencyRepository repository;
  ReserveAgencyCode(this.repository);
  Future<String> call() => repository.reserveNextAgencyCode();
}

class CreateAgency {
  final AgencyRepository repository;
  CreateAgency(this.repository);
  Future<Agency> call(Agency agency) => repository.createAgency(agency);
}

class UpdateAgency {
  final AgencyRepository repository;
  UpdateAgency(this.repository);
  Future<void> call(Agency agency) => repository.updateAgency(agency);
}

class DeleteAgency {
  final AgencyRepository repository;
  DeleteAgency(this.repository);
  Future<void> call(String id) => repository.deleteAgency(id);
}
