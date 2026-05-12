import '../entities/social_entities.dart';
import '../repositories/facebook_config_repository.dart';

class GetFacebookConfigUseCase {
  final FacebookConfigRepository _repo;
  GetFacebookConfigUseCase(this._repo);
  Future<FacebookConfig> call(String agencyId) => _repo.getConfig(agencyId);
}

class GetFacebookOAuthUrlUseCase {
  final FacebookConfigRepository _repo;
  GetFacebookOAuthUrlUseCase(this._repo);
  Future<Map<String, dynamic>> call(String agencyId) =>
      _repo.getOAuthUrl(agencyId);
}

class ExchangeFacebookOAuthCodeUseCase {
  final FacebookConfigRepository _repo;
  ExchangeFacebookOAuthCodeUseCase(this._repo);
  Future<List<FacebookPage>> call(String code, String agencyId) =>
      _repo.exchangeOAuthCode(code, agencyId);
}

class SaveFacebookConfigUseCase {
  final FacebookConfigRepository _repo;
  SaveFacebookConfigUseCase(this._repo);
  Future<void> call({
    required String agencyId,
    required String pageId,
    String? pageName,
    String? pageAccessToken,
    FacebookPostTemplate? postTemplate,
  }) =>
      _repo.saveConfig(
        agencyId: agencyId,
        pageId: pageId,
        pageName: pageName,
        pageAccessToken: pageAccessToken,
        postTemplate: postTemplate,
      );
}

class CheckFacebookPermissionsUseCase {
  final FacebookConfigRepository _repo;
  CheckFacebookPermissionsUseCase(this._repo);
  Future<FacebookPermissions> call(String agencyId) =>
      _repo.checkPermissions(agencyId);
}

class TestFacebookPublishUseCase {
  final FacebookConfigRepository _repo;
  TestFacebookPublishUseCase(this._repo);
  Future<Map<String, dynamic>> call(String agencyId) =>
      _repo.testPublish(agencyId);
}

class DeleteFacebookConfigUseCase {
  final FacebookConfigRepository _repo;
  DeleteFacebookConfigUseCase(this._repo);
  Future<void> call(String agencyId) => _repo.deleteConfig(agencyId);
}
