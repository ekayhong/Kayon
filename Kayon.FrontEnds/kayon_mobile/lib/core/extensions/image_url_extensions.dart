import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/image_optimization_service.dart';

/// Extension sur String pour faciliter l'optimisation d'images
/// Permet: "https://example.com/image.jpg".optimized(width: 500)
extension ImageUrlExtension on String {
  /// Retourne une URL optimisée pour la largeur spécifiée
  String optimized({
    required int width,
    int? height,
    ImageFormat format = ImageFormat.webp,
    int quality = 80,
  }) {
    return ImageOptimizationService.getOptimizedUrl(
      imageUrl: this,
      width: width,
      height: height,
      format: format,
      quality: quality,
    );
  }

  /// Retourne une URL optimisée de thumbnail
  String asThumbSmall() {
    return optimized(
      width: ImageDimensions.thumbSmall,
      format: ImageFormat.webp,
      quality: 75,
    );
  }

  String asThumbMedium() {
    return optimized(
      width: ImageDimensions.thumbMedium,
      format: ImageFormat.webp,
      quality: 80,
    );
  }

  String asThumbLarge() {
    return optimized(
      width: ImageDimensions.thumbLarge,
      format: ImageFormat.webp,
      quality: 85,
    );
  }

  /// Retourne une URL optimisée pour property cards
  String asPropertyCardSmall() {
    return optimized(
      width: ImageDimensions.propertyCardSmall,
      format: ImageFormat.webp,
      quality: 80,
    );
  }

  String asPropertyCardMedium() {
    return optimized(
      width: ImageDimensions.propertyCardMedium,
      format: ImageFormat.webp,
      quality: 85,
    );
  }

  String asPropertyCardLarge() {
    return optimized(
      width: ImageDimensions.propertyCardLarge,
      format: ImageFormat.webp,
      quality: 88,
    );
  }

  /// Retourne une URL optimisée pour detail pages
  String asDetailSmall() {
    return optimized(
      width: ImageDimensions.detailSmall,
      format: ImageFormat.webp,
      quality: 85,
    );
  }

  String asDetailMedium() {
    return optimized(
      width: ImageDimensions.detailMedium,
      format: ImageFormat.webp,
      quality: 88,
    );
  }

  String asDetailLarge() {
    return optimized(
      width: ImageDimensions.detailLarge,
      format: ImageFormat.webp,
      quality: 90,
    );
  }

  /// Retourne une URL optimisée pour hero images
  String asHeroSmall() {
    return optimized(
      width: ImageDimensions.heroSmall,
      format: ImageFormat.webp,
      quality: 85,
    );
  }

  String asHeroMedium() {
    return optimized(
      width: ImageDimensions.heroMedium,
      format: ImageFormat.webp,
      quality: 88,
    );
  }

  String asHeroLarge() {
    return optimized(
      width: ImageDimensions.heroLarge,
      format: ImageFormat.webp,
      quality: 90,
    );
  }

  /// Retourne un placeholder de faible qualité pour lazy loading progressif
  String asPlaceholder() {
    return ImageOptimizationService.getLowQualityPlaceholder(this);
  }

  /// Génère un set d'URLs pour srcset (multi-densité)
  Map<double, String> asSrcSet({
    required int baseWidth,
    List<double> densities = const [1.0, 1.5, 2.0, 3.0],
  }) {
    return ImageOptimizationService.generateSrcSet(
      imageUrl: this,
      baseWidth: baseWidth,
      densities: densities,
    );
  }
}

/// Extension sur Ref pour faciliter l'accès au service d'optimisation
extension ImageOptimizationExtension on Ref {
  /// Génère une URL optimisée pour une image
  String optimizeImage({
    required String imageUrl,
    required int width,
    int? height,
    ImageFormat format = ImageFormat.webp,
    int quality = 80,
  }) {
    return ImageOptimizationService.getOptimizedUrl(
      imageUrl: imageUrl,
      width: width,
      height: height,
      format: format,
      quality: quality,
    );
  }

  /// Obtient un placeholder progressif
  String getPlaceholder(String imageUrl) {
    return ImageOptimizationService.getLowQualityPlaceholder(imageUrl);
  }
}

/// Provider pour le service d'optimisation
final imageOptimizationServiceProvider = Provider<ImageOptimizationService>(
  (ref) => ImageOptimizationService(),
);
