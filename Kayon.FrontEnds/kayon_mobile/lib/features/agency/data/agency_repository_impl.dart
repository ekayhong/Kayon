import '../domain/entities/address.dart';
import '../domain/repositories/agency_repository.dart';
import 'agency_remote_datasource.dart';

class AgencyRepositoryImpl implements AgencyRepository {
  final AgencyRemoteDatasource datasource;
  AgencyRepositoryImpl(this.datasource);

  @override
  Future<List<Agency>> getAgencies({int page = 1, String? search}) async {
    final data = await datasource.fetchAgencies(page: page, search: search);

    // Le backend peut retourner soit une liste directe, soit un PagedResult
    if (data is List) {
      // Cas où GetAllAsync retourne directement une liste
      final agencies = data.map((e) {
        final json = e as Map<String, dynamic>;
        return Agency.fromJson(json);
      }).toList();
      return agencies;
    } else if (data is Map<String, dynamic>) {
      // Cas où GetPagedAsync retourne un PagedResult avec Items
      final items = data['items'] ?? data['Items'] ?? [];
      final agencies = (items as List).map((e) {
        final json = e as Map<String, dynamic>;
        return Agency.fromJson(json);
      }).toList();
      return agencies;
    }

    return [];
  }

  @override
  Future<Agency> getAgency(String id) => datasource.fetchAgency(id);

  @override
  Future<String> reserveNextAgencyCode() => datasource.reserveNextAgencyCode();

  @override
  Future<Agency> createAgency(Agency agency) => datasource.createAgency(agency);

  @override
  Future<void> updateAgency(Agency agency) => datasource.updateAgency(agency);

  @override
  Future<void> deleteAgency(String id) => datasource.deleteAgency(id);
}
