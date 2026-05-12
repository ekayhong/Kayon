import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../features/property/domain/entities/property_list_item.dart';
import 'app_card.dart';
import 'agency_color_indicator.dart';
import 'property_reference_badge.dart';

// Widget const pour placeholder - évite recréation à chaque build
class _PropertyImagePlaceholder extends StatelessWidget {
  const _PropertyImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.slate.withValues(alpha: 0.1),
      child: const Icon(Icons.home_work, color: AppColors.slate, size: 40),
    );
  }
}

// Optimisation: ConsumerWidget simple sans state hover/focus
// Les effets visuels sont gérés par InkWell natif
class PropertyCard extends ConsumerWidget {
  const PropertyCard({
    super.key,
    required this.property,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onPrint,
    this.isSelected = false,
    this.onSelectionChanged,
  });

  final PropertyListItem property;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onPrint;
  final bool isSelected;
  final ValueChanged<bool>? onSelectionChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RepaintBoundary(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: property.imageUrl != null
                        ? CachedNetworkImage(
                            imageUrl: property.imageUrl!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            memCacheWidth: 400,
                            memCacheHeight: 225,
                            maxWidthDiskCache: 400,
                            maxHeightDiskCache: 225,
                            fadeInDuration: const Duration(milliseconds: 150),
                            fadeOutDuration: const Duration(milliseconds: 100),
                            placeholder: (_, _) =>
                                const _PropertyImagePlaceholder(),
                            errorWidget: (_, _, _) =>
                                const _PropertyImagePlaceholder(),
                          )
                        : const _PropertyImagePlaceholder(),
                  ),
                  // Checkbox de sélection
                  if (onSelectionChanged != null)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Checkbox(
                          value: isSelected,
                          onChanged: (value) {
                            onSelectionChanged?.call(value ?? false);
                          },
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                  // Prix
                  Positioned(
                    top: 6,
                    left: onSelectionChanged != null ? 50 : 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        property.displayPrice,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1E3A8A),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  // Rond coloré de l'agence
                  Positioned(
                    top: 6,
                    right: 6,
                    child: AgencyColorIndicator(
                      agencyId: property.agencyId,
                      size: 32,
                    ),
                  ),
                  // Bouton d'impression (toujours affiché si disponible)
                  if (onPrint != null)
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        elevation: 4,
                        child: InkWell(
                          onTap: onPrint,
                          borderRadius: BorderRadius.circular(20),
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(
                              Icons.print,
                              size: 20,
                              color: AppColors.deepBlue,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        property.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: PropertyReferenceBadge(
                              reference: property.displayReference,
                              compact: true,
                              foregroundColor: AppColors.slate,
                              backgroundColor: AppColors.slate.withValues(
                                alpha: 0.08,
                              ),
                              borderColor: AppColors.slate.withValues(
                                alpha: 0.16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 13,
                            color: AppColors.slate,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              property.displayLocation,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.slate.withValues(
                                      alpha: 0.7,
                                    ),
                                    fontSize: 12,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      if (property.bedroomsCount != null ||
                          property.roomsCount != null ||
                          property.livingArea != null) ...[
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (property.bedroomsCount != null) ...[
                                const Icon(
                                  Icons.bed_outlined,
                                  size: 13,
                                  color: AppColors.slate,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${property.bedroomsCount}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(fontSize: 12),
                                ),
                                const SizedBox(width: 8),
                              ],
                              if (property.roomsCount != null) ...[
                                const Icon(
                                  Icons.meeting_room_outlined,
                                  size: 13,
                                  color: AppColors.slate,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${property.roomsCount}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(fontSize: 12),
                                ),
                                const SizedBox(width: 8),
                              ],
                              if (property.livingArea != null) ...[
                                const Icon(
                                  Icons.square_foot,
                                  size: 13,
                                  color: AppColors.slate,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${property.livingArea}m²',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(fontSize: 12),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PropertyListCard extends StatelessWidget {
  const PropertyListCard({
    super.key,
    required this.property,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final PropertyListItem property;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AppCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 120,
                  height: 96,
                  child: property.imageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: property.imageUrl!,
                          width: 120,
                          height: 96,
                          fit: BoxFit.cover,
                          memCacheWidth: 180,
                          memCacheHeight: 144,
                          maxWidthDiskCache: 180,
                          maxHeightDiskCache: 144,
                          fadeInDuration: const Duration(milliseconds: 150),
                          fadeOutDuration: const Duration(milliseconds: 100),
                          placeholder: (_, _) =>
                              const _PropertyImagePlaceholder(),
                          errorWidget: (_, _, _) =>
                              const _PropertyImagePlaceholder(),
                        )
                      : const _PropertyImagePlaceholder(),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: PropertyReferenceBadge(
                            reference: property.displayReference,
                            compact: true,
                            foregroundColor: AppColors.slate,
                            backgroundColor: AppColors.slate.withValues(
                              alpha: 0.08,
                            ),
                            borderColor: AppColors.slate.withValues(
                              alpha: 0.16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.deepBlue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          property.displayPotentialProspects,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepBlue,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.place_outlined,
                          size: 16,
                          color: AppColors.slate,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            property.displayLocation,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.slate.withValues(alpha: 0.7),
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      property.displayPrice,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (property.livingArea != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${property.livingArea}m²',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (onEdit != null || onDelete != null)
                PopupMenuButton(
                  itemBuilder: (context) => [
                    if (onEdit != null)
                      PopupMenuItem(
                        onTap: onEdit,
                        child: const Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                    if (onDelete != null)
                      PopupMenuItem(
                        onTap: onDelete,
                        child: const Row(
                          children: [
                            Icon(Icons.delete, size: 18),
                            SizedBox(width: 8),
                            Text('Delete'),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
