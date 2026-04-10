import '../entities/address.dart';

abstract class AgencyRepository {
  Future<List<Agency>> getAgencies({int page = 1, String? search});
  Future<Agency> getAgency(String id);
  Future<String> reserveNextAgencyCode();
  Future<Agency> createAgency(Agency agency);
  Future<void> updateAgency(Agency agency);
  Future<void> deleteAgency(String id);
}
