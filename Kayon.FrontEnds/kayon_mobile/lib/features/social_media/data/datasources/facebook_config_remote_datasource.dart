import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/dio_service.dart';
import '../../domain/entities/social_entities.dart';
import 'package:dio/dio.dart';

// We keep absolute URLs for stable behavior on Flutter web and mobile.
// Using the dedicated social client ensures requests always carry auth headers
// and follow Social API retry/refresh behavior.
String _url(String path) => '${ApiConstants.socialBaseUrl}$path';

class FacebookConfigRemoteDataSource {
  final _dio = DioService().socialClient;

  Never _throwFriendlyDioError(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;

    String? backendMessage;
    if (data is Map) {
      backendMessage =
          data['message']?.toString() ?? data['detail']?.toString();
    }

    if (status == 401) {
      throw Exception(
        'Session expirée ou accès non autorisé au service social. Veuillez vous reconnecter.',
      );
    }

    if (status != null && backendMessage != null && backendMessage.isNotEmpty) {
      throw Exception(backendMessage);
    }

    throw Exception('Erreur API Facebook (${status ?? 'inconnue'}).');
  }

  Future<FacebookConfig> getConfig(String agencyId) async {
    try {
      final response = await _dio.get(
        _url('${ApiConstants.socialFacebookConfigEndpoint}/$agencyId'),
      );
      final d = response.data as Map<String, dynamic>;
      return FacebookConfig(
        pageId: d['pageId'] as String?,
        pageName: d['pageName'] as String?,
        postTemplate: d['postTemplate'] as String?,
        hasPageToken: d['hasPageToken'] as bool? ?? false,
        isActive: d['isActive'] as bool? ?? false,
      );
    } on DioException catch (e) {
      _throwFriendlyDioError(e);
    }
  }

  Future<Map<String, dynamic>> getOAuthUrl(String agencyId) async {
    try {
      final response = await _dio.get(
        _url(ApiConstants.socialFacebookOAuthUrlEndpoint),
        queryParameters: {'agencyId': agencyId},
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      _throwFriendlyDioError(e);
    }
  }

  Future<List<FacebookPage>> exchangeOAuthCode(
      String code, String agencyId) async {
    try {
      final response = await _dio.post(
        _url(ApiConstants.socialFacebookOAuthExchangeEndpoint),
        data: {'code': code, 'agencyId': agencyId},
      );
      final pages = (response.data['pages'] as List?) ?? [];
      return pages
          .whereType<Map>()
          .map((p) => FacebookPage(
                id: p['id']?.toString() ?? '',
                name: p['name']?.toString() ?? '',
                category: p['category']?.toString(),
                pageAccessToken: p['pageAccessToken']?.toString(),
              ))
          .toList();
    } on DioException catch (e) {
      _throwFriendlyDioError(e);
    }
  }

  Future<void> saveConfig({
    required String agencyId,
    required String pageId,
    String? pageName,
    String? pageAccessToken,
    FacebookPostTemplate? postTemplate,
  }) async {
    try {
      await _dio.post(
        _url(ApiConstants.socialFacebookConfigEndpoint),
        data: {
          'agencyId': agencyId,
          'pageId': pageId,
          'pageName': ?pageName,
          'pageAccessToken': ?pageAccessToken,
          if (postTemplate != null)
            'postTemplate': {
              'textTemplate': postTemplate.textTemplate,
              'defaultCta': postTemplate.defaultCta,
              'hashtags': postTemplate.hashtags,
            },
        },
      );
    } on DioException catch (e) {
      _throwFriendlyDioError(e);
    }
  }

  Future<FacebookPermissions> checkPermissions(String agencyId) async {
    try {
      final response = await _dio.get(
        _url('${ApiConstants.socialFacebookPermissionsEndpoint}/$agencyId'),
      );
      final d = response.data as Map<String, dynamic>;
      return FacebookPermissions(
        appValid: d['appValid'] as bool? ?? false,
        pageConnected: d['pageConnected'] as bool? ?? false,
        managePosts: d['managePosts'] as bool? ?? false,
        readEngagement: d['readEngagement'] as bool? ?? false,
      );
    } on DioException catch (e) {
      _throwFriendlyDioError(e);
    }
  }

  Future<Map<String, dynamic>> testPublish(String agencyId) async {
    try {
      final response = await _dio.post(
        _url('${ApiConstants.socialFacebookTestPublishEndpoint}/$agencyId'),
      );
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      _throwFriendlyDioError(e);
    }
  }

  Future<void> deleteConfig(String agencyId) async {
    try {
      await _dio.delete(
        _url('${ApiConstants.socialFacebookConfigEndpoint}/$agencyId'),
      );
    } on DioException catch (e) {
      _throwFriendlyDioError(e);
    }
  }
}
