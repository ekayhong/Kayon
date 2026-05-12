import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/services/image_optimization_service.dart';

/// Widget d'image optimisée avec support de multiples formats et résolutions
/// Gère automatiquement:
/// - Selection du meilleur format selon le device
/// - Génération d'URLs optimisées par taille
/// - Progressive lazy loading avec placeholder
/// - Fallback gracieux
class OptimizedNetworkImage extends ConsumerWidget {
  final String imageUrl;
  final double width;
  final double height;
  final ImageContext context;
  final BoxFit fit;
  final VoidCallback? onImageReady;
  final EdgeInsets? padding;
  final bool enableHeroAnimation;
  final String? heroTag;
  final BorderRadius? borderRadius;

  const OptimizedNetworkImage({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    required this.context,
    this.fit = BoxFit.cover,
    this.onImageReady,
    this.padding,
    this.enableHeroAnimation = false,
    this.heroTag,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (imageUrl.isEmpty) {
      return _buildPlaceholder(context);
    }

    // Obtenir la largeur optimale selon le device
    final screenWidth = MediaQuery.of(context).size.width;
    final optimizedWidth = ImageDimensions.getOptimalWidth(
      deviceWidth: screenWidth,
      context: this.context,
    );

    // Générer l'URL optimisée
    final format = ImageOptimizationService.selectBestFormat();
    final optimizedUrl = ImageOptimizationService.getOptimizedUrl(
      imageUrl: imageUrl,
      width: optimizedWidth,
      height: (height * 2).toInt(), // Considérer la densité
      format: format,
      quality: 85,
    );

    // Générer un placeholder progressif
    final placeholderUrl = ImageOptimizationService.getLowQualityPlaceholder(
      imageUrl,
    );

    Widget imageWidget = CachedNetworkImage(
      imageUrl: optimizedUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) =>
          _buildProgressiveLoader(context, placeholderUrl),
      errorWidget: (context, url, error) => _buildErrorWidget(context),
      fadeInDuration: const Duration(milliseconds: 150),
      fadeOutDuration: const Duration(milliseconds: 100),
      cacheKey: '$imageUrl-${width}x$height',
      maxWidthDiskCache: optimizedWidth,
      maxHeightDiskCache: (height).toInt(),
    );

    // Optionnellement appliquer une animation Hero
    if (enableHeroAnimation && heroTag != null) {
      imageWidget = Hero(tag: heroTag!, child: imageWidget);
    }

    // Appliquer les styles (border radius, padding)
    if (borderRadius != null || padding != null) {
      imageWidget = ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.zero,
        child: Padding(padding: padding ?? EdgeInsets.zero, child: imageWidget),
      );
    }

    return imageWidget;
  }

  /// Construit un loader progressif avec shimmer effect
  Widget _buildProgressiveLoader(BuildContext context, String placeholderUrl) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(width: width, height: height, color: Colors.grey[200]),
    );
  }

  /// Construit un widget pour les erreurs de chargement
  Widget _buildErrorWidget(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_not_supported, color: Colors.grey[400]),
            const SizedBox(height: 8),
            Text(
              'Erreur de chargement',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Placeholder vide
  Widget _buildPlaceholder(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      child: const Center(child: Icon(Icons.image, color: Colors.grey)),
    );
  }
}

/// Variante pour images de liste (thumbnails)
class OptimizedListImage extends ConsumerWidget {
  final String imageUrl;
  final double size;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final VoidCallback? onImageReady;

  const OptimizedListImage({
    super.key,
    required this.imageUrl,
    this.size = 100,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.onImageReady,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OptimizedNetworkImage(
      imageUrl: imageUrl,
      width: size,
      height: size,
      context: ImageContext.thumbnail,
      fit: fit,
      borderRadius: borderRadius ?? BorderRadius.circular(8),
      onImageReady: onImageReady,
    );
  }
}

/// Variante pour property cards
class OptimizedPropertyImage extends ConsumerWidget {
  final String imageUrl;
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final VoidCallback? onImageReady;

  const OptimizedPropertyImage({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    this.borderRadius,
    this.onImageReady,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OptimizedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      context: ImageContext.propertyCard,
      fit: BoxFit.cover,
      borderRadius: borderRadius ?? BorderRadius.circular(12),
      onImageReady: onImageReady,
      enableHeroAnimation: true,
      heroTag: 'property-image-${imageUrl.hashCode}',
    );
  }
}

/// Variante pour detail pages
class OptimizedDetailImage extends ConsumerWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final VoidCallback? onImageReady;
  final bool enableHero;

  const OptimizedDetailImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.onImageReady,
    this.enableHero = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenSize = MediaQuery.of(context).size;
    final w = width ?? screenSize.width;
    final h = height ?? screenSize.width * 0.75;

    return OptimizedNetworkImage(
      imageUrl: imageUrl,
      width: w,
      height: h,
      context: ImageContext.detail,
      fit: BoxFit.cover,
      onImageReady: onImageReady,
      enableHeroAnimation: enableHero,
      heroTag: 'detail-image-${imageUrl.hashCode}',
    );
  }
}
