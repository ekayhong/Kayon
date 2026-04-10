import 'package:kayon_mobile/core/constants/api_constants.dart';

/// Normalise les URLs media pour l'affichage Flutter.
/// - Conserve les URLs absolues (http/https)
/// - Corrige les entites HTML (`&amp;`) qui cassent les SAS
/// - Construit une URL absolue pour les chemins relatifs
class MediaUrlUtils {
  static String normalizeForDisplay(String? rawUrl) {
    if (rawUrl == null) return '';

    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return '';

    final sanitized = trimmed.replaceAll('&amp;', '&');

    // URL protocol-relative (ex: //cdn.example.com/img.jpg)
    if (sanitized.startsWith('//')) {
      final baseScheme = Uri.parse(ApiConstants.baseUrl).scheme;
      return '$baseScheme:$sanitized';
    }

    if (sanitized.startsWith('http://') ||
        sanitized.startsWith('https://') ||
        sanitized.startsWith('blob:') ||
        sanitized.startsWith('file:') ||
        sanitized.startsWith('data:')) {
      if (sanitized.startsWith('http://') || sanitized.startsWith('https://')) {
        final uri = Uri.tryParse(sanitized);
        if (uri != null && _isLikelyLocalHost(uri.host)) {
          final baseUri = Uri.parse(ApiConstants.baseUrl);
          return uri
              .replace(
                scheme: baseUri.scheme,
                host: baseUri.host,
                port: baseUri.hasPort ? baseUri.port : null,
              )
              .toString();
        }
      }

      return sanitized;
    }

    final baseUri = Uri.parse(ApiConstants.baseUrl);
    final baseHost =
        '${baseUri.scheme}://${baseUri.host}${baseUri.hasPort ? ':${baseUri.port}' : ''}';
    final normalizedPath = sanitized.startsWith('/')
        ? sanitized
        : '/$sanitized';

    return '$baseHost$normalizedPath';
  }

  static bool _isLikelyLocalHost(String host) {
    return host == 'localhost' ||
        host == '127.0.0.1' ||
        host == '10.0.2.2' ||
        RegExp(r'^10\.').hasMatch(host) ||
        RegExp(r'^192\.168\.').hasMatch(host) ||
        RegExp(r'^172\.(1[6-9]|2[0-9]|3[0-1])\.').hasMatch(host);
  }
}
