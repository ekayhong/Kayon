import '../../domain/entities/social_entities.dart';
import '../../domain/repositories/facebook_config_repository.dart';
import '../datasources/facebook_config_remote_datasource.dart';

class FacebookConfigRepositoryImpl implements FacebookConfigRepository {
  final FacebookConfigRemoteDataSource _dataSource;

  FacebookConfigRepositoryImpl(this._dataSource);

  @override
  Future<FacebookConfig> getConfig(String agencyId) =>
      _dataSource.getConfig(agencyId);

  @override
  Future<Map<String, dynamic>> getOAuthUrl(String agencyId) =>
      _dataSource.getOAuthUrl(agencyId);

  @override
  Future<List<FacebookPage>> exchangeOAuthCode(
          String code, String agencyId) =>
      _dataSource.exchangeOAuthCode(code, agencyId);

  @override
  Future<void> saveConfig({
    required String agencyId,
    required String pageId,
    String? pageName,
    String? pageAccessToken,
    FacebookPostTemplate? postTemplate,
  }) =>
      _dataSource.saveConfig(
        agencyId: agencyId,
        pageId: pageId,
        pageName: pageName,
        pageAccessToken: pageAccessToken,
        postTemplate: postTemplate,
      );

  @override
  Future<FacebookPermissions> checkPermissions(String agencyId) =>
      _dataSource.checkPermissions(agencyId);

  @override
  Future<Map<String, dynamic>> testPublish(String agencyId) =>
      _dataSource.testPublish(agencyId);

  @override
  Future<void> deleteConfig(String agencyId) =>
      _dataSource.deleteConfig(agencyId);
}
