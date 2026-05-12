import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../domain/entities/property.dart';
import '../providers/property_providers.dart';
import '../property_detail_screen.dart';
import '../../../../shared/widgets/property_reference_badge.dart';

class PropertyQuickPreview extends ConsumerStatefulWidget {
  final String propertyId;
  final VoidCallback onClose;

  const PropertyQuickPreview({
    super.key,
    required this.propertyId,
    required this.onClose,
  });

  @override
  ConsumerState<PropertyQuickPreview> createState() =>
      _PropertyQuickPreviewState();
}

class _PropertyQuickPreviewState extends ConsumerState<PropertyQuickPreview> {
  final PageController _photoPageController = PageController();
  int _currentPhotoIndex = 0;

  @override
  void dispose() {
    _photoPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final propertyAsync = ref.watch(propertyDetailProvider(widget.propertyId));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 400,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          left: BorderSide(
            color: isDark ? scheme.outlineVariant : Colors.grey[300]!,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(-2, 0),
          ),
        ],
      ),
      child: propertyAsync.when(
        data: (property) => _buildContent(context, property),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Erreur: $err')),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Property property) {
    return Column(
      children: [
        _buildHeader(context, property),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildImageSection(context, property),
              const SizedBox(height: 16),
              _buildReferenceSection(context, property),
              const SizedBox(height: 16),
              _buildPriceSection(context, property),
              const SizedBox(height: 24),
              _buildInfoSection(context, property),
              const SizedBox(height: 24),
              _buildFeaturesSection(context, property),
              const SizedBox(height: 24),
              _buildDescriptionSection(context, property),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, Property property) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainer : Colors.grey[50],
        border: Border(
          bottom: BorderSide(
            color: isDark ? scheme.outlineVariant : Colors.grey[300]!,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  property.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 14,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _getLocation(property),
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Theme.of(context).colorScheme.onSurfaceVariant
                              : Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.open_in_new),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      PropertyDetailScreen(propertyId: widget.propertyId),
                ),
              );
            },
            tooltip: 'Ouvrir en plein écran',
          ),
          IconButton(icon: const Icon(Icons.close), onPressed: widget.onClose),
        ],
      ),
    );
  }

  Widget _buildImageSection(BuildContext context, Property property) {
    final photos = _getPhotos(property);
    if (photos.isEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: _buildPlaceholder(context),
      );
    }

    final safeIndex = _currentPhotoIndex.clamp(0, photos.length - 1);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (safeIndex != _currentPhotoIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _currentPhotoIndex = safeIndex;
        });
        _photoPageController.jumpToPage(safeIndex);
      });
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 200,
        width: double.infinity,
        child: Stack(
          children: [
            PageView.builder(
              controller: _photoPageController,
              itemCount: photos.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPhotoIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return CachedNetworkImage(
                  imageUrl: photos[index].url,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => Container(
                    color: Colors.grey[200],
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (_, _, _) => _buildPlaceholder(context),
                );
              },
            ),
            if (photos.length > 1) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: _buildPhotoNavButton(
                    icon: Icons.chevron_left,
                    onPressed: safeIndex > 0
                        ? () {
                            _photoPageController.previousPage(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOut,
                            );
                          }
                        : null,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildPhotoNavButton(
                    icon: Icons.chevron_right,
                    onPressed: safeIndex < photos.length - 1
                        ? () {
                            _photoPageController.nextPage(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOut,
                            );
                          }
                        : null,
                  ),
                ),
              ),
            ],
            Positioned(
              right: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${safeIndex + 1}/${photos.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 8,
              bottom: 8,
              child: Material(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(18),
                child: IconButton(
                  tooltip: 'Ouvrir la galerie plein écran',
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  icon: Icon(
                    Icons.open_in_full,
                    size: 18,
                    color: isDark ? Colors.white : Colors.white,
                  ),
                  onPressed: () {
                    _openFullscreenGallery(context, photos, safeIndex);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoNavButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(18),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  void _openFullscreenGallery(
    BuildContext context,
    List<PropertyMedia> photos,
    int initialIndex,
  ) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Fermer',
      barrierColor: Colors.black54,
      pageBuilder: (context, _, _) {
        int currentIndex = initialIndex;
        final fullScreenController = PageController(initialPage: initialIndex);

        return StatefulBuilder(
          builder: (context, setLocalState) {
            final screenSize = MediaQuery.of(context).size;
            final horizontalMargin = screenSize.width < 700 ? 12.0 : 28.0;
            final verticalMargin = screenSize.height < 700 ? 12.0 : 24.0;

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalMargin,
                  vertical: verticalMargin,
                ),
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Material(
                      color: Colors.black,
                      child: SizedBox(
                        width: double.infinity,
                        height: double.infinity,
                        child: Stack(
                          children: [
                            PageView.builder(
                              controller: fullScreenController,
                              itemCount: photos.length,
                              onPageChanged: (index) {
                                setLocalState(() {
                                  currentIndex = index;
                                });
                              },
                              itemBuilder: (context, index) {
                                return InteractiveViewer(
                                  minScale: 1,
                                  maxScale: 4,
                                  child: Center(
                                    child: CachedNetworkImage(
                                      imageUrl: photos[index].url,
                                      fit: BoxFit.contain,
                                      placeholder: (_, _) => const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                      errorWidget: (_, _, _) => const Icon(
                                        Icons.broken_image,
                                        color: Colors.white,
                                        size: 56,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                ),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ),
                            Positioned(
                              right: 16,
                              bottom: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  '${currentIndex + 1}/${photos.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            if (photos.length > 1)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: _buildPhotoNavButton(
                                    icon: Icons.chevron_left,
                                    onPressed: currentIndex > 0
                                        ? () {
                                            fullScreenController.previousPage(
                                              duration: const Duration(
                                                milliseconds: 220,
                                              ),
                                              curve: Curves.easeOut,
                                            );
                                          }
                                        : null,
                                  ),
                                ),
                              ),
                            if (photos.length > 1)
                              Align(
                                alignment: Alignment.centerRight,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: _buildPhotoNavButton(
                                    icon: Icons.chevron_right,
                                    onPressed: currentIndex < photos.length - 1
                                        ? () {
                                            fullScreenController.nextPage(
                                              duration: const Duration(
                                                milliseconds: 220,
                                              ),
                                              curve: Curves.easeOut,
                                            );
                                          }
                                        : null,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 200,
      color: isDark ? scheme.surfaceContainer : Colors.grey[200],
      child: Icon(
        Icons.home,
        size: 64,
        color: isDark ? scheme.onSurfaceVariant : Colors.grey[400],
      ),
    );
  }

  Widget _buildReferenceSection(BuildContext context, Property property) {
    final reference = property.propertyCode?.isNotEmpty == true
        ? property.propertyCode!
        : (property.id.isNotEmpty ? property.id : 'N/A');

    return PropertyReferenceBadge(reference: reference, compact: false);
  }

  Widget _buildPriceSection(BuildContext context, Property property) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? scheme.primaryContainer : Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getTransactionType(property),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? scheme.onPrimaryContainer : Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _getPrice(property),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark ? scheme.primary : const Color(0xFF1E40AF),
                ),
              ),
            ],
          ),
          Chip(
            label: Text(_getPropertyType(property)),
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? Theme.of(context).colorScheme.surface
                : Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, Property property) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Caractéristiques',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            if (_getRooms(property) != null)
              Expanded(
                child: _buildInfoCard(
                  context,
                  Icons.meeting_room,
                  '${_getRooms(property)}',
                  'Pièces',
                ),
              ),
            if (_getBedrooms(property) != null) ...[
              const SizedBox(width: 8),
              Expanded(
                child: _buildInfoCard(
                  context,
                  Icons.bed,
                  '${_getBedrooms(property)}',
                  'Chambres',
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            if (_getArea(property) != null)
              Expanded(
                child: _buildInfoCard(
                  context,
                  Icons.square_foot,
                  '${_getArea(property)} m²',
                  'Surface',
                ),
              ),
            if (_getLandArea(property) != null) ...[
              const SizedBox(width: 8),
              Expanded(
                child: _buildInfoCard(
                  context,
                  Icons.landscape,
                  '${_getLandArea(property)} m²',
                  'Terrain',
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainer : Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? scheme.outlineVariant : Colors.grey[200]!,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 24, color: isDark ? scheme.primary : Colors.blue),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: scheme.onSurface,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? scheme.onSurfaceVariant : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesSection(BuildContext context, Property property) {
    final features = _getFeatures(property);
    if (features.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Équipements',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: features
              .map(
                (feature) => Chip(
                  label: Text(
                    feature,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : null,
                    ),
                  ),
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.dark
                      ? Theme.of(context).colorScheme.surfaceContainer
                      : Colors.grey[100],
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildDescriptionSection(BuildContext context, Property property) {
    final description = _getDescription(property);
    if (description == null || description.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).brightness == Brightness.dark
                ? Theme.of(context).colorScheme.onSurfaceVariant
                : Colors.grey[700],
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // Helper methods pour extraire les données
  String _getLocation(Property property) {
    if (property.address.city != null && property.address.city!.isNotEmpty) {
      return property.address.city!;
    }
    return 'Non spécifié';
  }

  List<PropertyMedia> _getPhotos(Property property) {
    final photos = property.medias
        .where((media) => media.type == MediaType.photo && media.url.isNotEmpty)
        .toList();
    if (photos.isNotEmpty) return photos;
    return property.medias.where((media) => media.url.isNotEmpty).toList();
  }

  String _getTransactionType(Property property) {
    if (property.transactionType == TransactionType.sale) return 'Vente';
    if (property.transactionType == TransactionType.rental) return 'Location';
    if (property.transactionType == TransactionType.lifeAnnuity) {
      return 'Viager';
    }
    if (property.transactionType == TransactionType.bareOwnership) {
      return 'Nue-propriete';
    }
    if (property.transactionType == TransactionType.usufructSale) {
      return 'Usufruit';
    }
    return 'Non spécifié';
  }

  String _getPrice(Property property) {
    if ((property.transactionType == TransactionType.sale ||
            property.transactionType == TransactionType.lifeAnnuity ||
            property.transactionType == TransactionType.bareOwnership ||
            property.transactionType == TransactionType.usufructSale) &&
        property.netSellerPrice != null) {
      return '${property.netSellerPrice!.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]} ')} €';
    } else if (property.transactionType == TransactionType.rental &&
        property.monthlyRent != null) {
      return '${property.monthlyRent!.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]} ')} € /mois';
    }
    return 'Prix non spécifié';
  }

  String _getPropertyType(Property property) {
    final type = property.propertyType;
    switch (type) {
      case PropertyType.house:
        return 'Maison';
      case PropertyType.apartment:
        return 'Appartement';
      case PropertyType.land:
        return 'Terrain';
      case PropertyType.commercial:
        return 'Local commercial';
      case PropertyType.parking:
        return 'Parking';
      case PropertyType.building:
        return 'Immeuble';
      case PropertyType.office:
        return 'Bureau';
      default:
        return 'Autre';
    }
  }

  int? _getRooms(Property property) => property.roomsCount;
  int? _getBedrooms(Property property) => property.bedroomsCount;
  double? _getArea(Property property) => property.livingArea;
  double? _getLandArea(Property property) => property.landArea;
  String? _getDescription(Property property) => property.description;

  List<String> _getFeatures(Property property) {
    final features = <String>[];

    // Extract features from room details if available
    if (property.roomDetails.isNotEmpty) {
      for (final room in property.roomDetails) {
        if (room.features.isNotEmpty) {
          room.features.forEach((key, value) {
            if (value == true || value == 'true') {
              features.add(key);
            }
          });
        }
      }
    }

    // Add basic features based on available data
    if (property.orientation != null) {
      features.add('Orientation ${property.orientation}');
    }
    if (property.floor != null) {
      features.add('Étage ${property.floor}');
    }

    return features;
  }
}
