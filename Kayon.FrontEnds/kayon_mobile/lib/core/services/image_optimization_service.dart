import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Énumération des formats d'image supportés
enum ImageFormat {
  webp('webp'),
  avif('avif'),
  jpeg('jpeg'),
  png('png');

  final String value;
  const ImageFormat(this.value);
}

/// Contexte d'utilisation de l'image
enum ImageContext { thumbnail, propertyCard, detail, hero }

/// Structure pour les paramètres d'optimisation
class OptimizedImageParams {
  final String originalUrl;
  final int width;
  final int? height;
  final ImageFormat format;
  final int quality;
  final bool crop;

  OptimizedImageParams({
    required this.originalUrl,
    required this.width,
    this.height,
    this.format = ImageFormat.webp,
    this.quality = 80,
    this.crop = true,
  });

  /// Convertit les paramètres en query params
  Map<String, String> toQueryParams() => {
    'url': originalUrl,
    'width': width.toString(),
    if (height != null) 'height': height.toString(),
    'format': format.value,
    'quality': quality.toString(),
    'crop': crop.toString(),
  };

  /// Génère une clé de cache unique
  String getCacheKey() {
    return '${originalUrl}_${width}x${height}_${format.value}_q$quality';
  }
}

/// Classe pour gérer les dimensions d'image selon le contexte
class ImageDimensions {
  // Thumbnails (listes)
  static const int thumbSmall = 150;
  static const int thumbMedium = 250;
  static const int thumbLarge = 350;

  // Property cards
  static const int propertyCardSmall = 300;
  static const int propertyCardMedium = 500;
  static const int propertyCardLarge = 800;

  // Details pages
  static const int detailSmall = 600;
  static const int detailMedium = 1000;
  static const int detailLarge = 1500;

  // Hero images
  static const int heroSmall = 400;
  static const int heroMedium = 800;
  static const int heroLarge = 1200;

  /// Retourne la largeur optimale selon le device
  static int getOptimalWidth({
    required double deviceWidth,
    required ImageContext context,
  }) {
    final pixelRatio =
        WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
    final targetWidth = (deviceWidth * pixelRatio).toInt();

    return switch (context) {
      ImageContext.thumbnail => _getClosest(targetWidth, [
        thumbSmall,
        thumbMedium,
        thumbLarge,
      ]),
      ImageContext.propertyCard => _getClosest(targetWidth, [
        propertyCardSmall,
        propertyCardMedium,
        propertyCardLarge,
      ]),
      ImageContext.detail => _getClosest(targetWidth, [
        detailSmall,
        detailMedium,
        detailLarge,
      ]),
      ImageContext.hero => _getClosest(targetWidth, [
        heroSmall,
        heroMedium,
        heroLarge,
      ]),
    };
  }

  static int _getClosest(int target, List<int> options) {
    return options.reduce(
      (a, b) => (a - target).abs() < (b - target).abs() ? a : b,
    );
  }
}

/// Service d'optimisation d'images pour différentes résolutions et formats
/// Génère des URLs optimisées basées sur la largeur de l'appareil
class ImageOptimizationService {
  static const String _imageBaseUrl = '/api/images/optimize';

  /// Génère une URL optimisée pour une image
  static String getOptimizedUrl({
    required String imageUrl,
    required int width,
    int? height,
    ImageFormat format = ImageFormat.webp,
    int quality = 80,
  }) {
    if (imageUrl.isEmpty) return '';

    // Si c'est déjà une URL optimisée, ne pas re-traiter
    if (imageUrl.contains(_imageBaseUrl)) {
      return imageUrl;
    }

    // Si c'est une Blob URL (web) ou fichier local, retourner tel quel
    if (imageUrl.startsWith('blob:') || imageUrl.startsWith('file:')) {
      return imageUrl;
    }

    // Construction de l'URL optimisée
    final params = OptimizedImageParams(
      originalUrl: imageUrl,
      width: width,
      height: height,
      format: format,
      quality: quality,
    );

    // Utiliser le endpoint du backend pour optimisation
    // Format: /api/images/optimize?url=...&width=...&format=webp&quality=80
    final queryParams = params
        .toQueryParams()
        .entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');

    return '$_imageBaseUrl?$queryParams';
  }

  /// Sélectionne le meilleur format selon les capacités du navigateur/device
  static ImageFormat selectBestFormat() {
    if (kIsWeb) {
      // Sur web, vérifier le support du format dans le navigateur
      // Pour maintenant, utiliser WebP avec fallback
      return ImageFormat.webp;
    } else if (Platform.isAndroid || Platform.isIOS) {
      // Sur mobile native, WebP est bien supporté
      return ImageFormat.webp;
    }
    return ImageFormat.jpeg;
  }

  /// Génère un set d'URLs pour différentes densités (srcset)
  static Map<double, String> generateSrcSet({
    required String imageUrl,
    required int baseWidth,
    List<double> densities = const [1.0, 1.5, 2.0, 3.0],
    ImageFormat? format,
  }) {
    final selectedFormat = format ?? selectBestFormat();
    final result = <double, String>{};

    for (final density in densities) {
      final width = (baseWidth * density).toInt();
      result[density] = getOptimizedUrl(
        imageUrl: imageUrl,
        width: width,
        format: selectedFormat,
      );
    }

    return result;
  }

  /// Génère des images de placeholder optimisées pour le progressive lazy loading
  static String getLowQualityPlaceholder(String imageUrl) {
    if (imageUrl.isEmpty) return '';

    return getOptimizedUrl(
      imageUrl: imageUrl,
      width: 20,
      height: 20,
      quality: 30,
      format: ImageFormat.jpeg,
    );
  }

  /// Crée une URL optimisée avec cache busting
  static String addCacheBusting(String imageUrl, String version) {
    final separator = imageUrl.contains('?') ? '&' : '?';
    return '$imageUrl${separator}v=$version';
  }
}

/// Provider pour le service d'optimisation d'images
final imageOptimizationServiceProvider = Provider<ImageOptimizationService>(
  (ref) => ImageOptimizationService(),
);

/// Extension utilitaire pour Riverpod Ref
extension ImageOptimizationRefExtension on Ref {
  ImageOptimizationService get imageOptimization {
    return watch(imageOptimizationServiceProvider);
  }
}
