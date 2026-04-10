import '../entities/social_entities.dart';

abstract class FacebookConfigRepository {
  Future<FacebookConfig> getConfig(String agencyId);

  /// Retourne l'URL OAuth à ouvrir dans le WebView.
  Future<Map<String, dynamic>> getOAuthUrl(String agencyId);

  /// Échange le code OAuth contre un token long-lived et retourne les pages accessibles.
  Future<List<FacebookPage>> exchangeOAuthCode(String code, String agencyId);

  Future<void> saveConfig({
    required String agencyId,
    required String pageId,
    String? pageName,
    String? pageAccessToken,
    FacebookPostTemplate? postTemplate,
  });

  Future<FacebookPermissions> checkPermissions(String agencyId);
  Future<Map<String, dynamic>> testPublish(String agencyId);
  Future<void> deleteConfig(String agencyId);
}
