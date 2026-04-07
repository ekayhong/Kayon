import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/address.dart';
import '../providers/agency_context_provider.dart';
import 'agency_switcher_menu.dart';

/// Carte d'agence moderne avec glassmorphism
/// Desktop: Dans la sidebar
/// Mobile: En haut du contenu
class AgencyCardWidget extends ConsumerWidget {
  const AgencyCardWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final agenciesAsync = ref.watch(userAgenciesProvider);
    final currentAgencyId = ref.watch(currentAgencyProvider);

    return agenciesAsync.when(
      data: (agencies) {
        final canChangeAgency = agencies.length > 1;
        final selectedAgency = currentAgencyId != null
            ? agencies.firstWhere(
                (a) => a.id == currentAgencyId,
                orElse: () => agencies.first,
              )
            : (agencies.isNotEmpty ? agencies.first : null);

        return GestureDetector(
          onTap: canChangeAgency
              ? () =>
                    _showAgencySwitcher(context, ref, agencies, selectedAgency)
              : null,
          child: Container(
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Stack(
              children: [
                // Card principale
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        selectedAgency != null
                            ? _parseColor(
                                selectedAgency.brandColor,
                              ).withValues(alpha: 0.12)
                            : AppColors.deepBlue.withValues(alpha: 0.08),
                        selectedAgency != null
                            ? _parseColor(
                                selectedAgency.brandColor,
                              ).withValues(alpha: 0.04)
                            : AppColors.deepBlue.withValues(alpha: 0.03),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selectedAgency != null
                          ? _parseColor(
                              selectedAgency.brandColor,
                            ).withValues(alpha: 0.2)
                          : AppColors.border.withValues(alpha: 0.2),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header avec nom et stats (décalé pour le rond)
                      Padding(
                        padding: const EdgeInsets.only(left: 52),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedAgency?.legalName ?? 'Toutes les agences',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              selectedAgency == null
                                  ? 'Toutes les agences sélectionnées'
                                  : canChangeAgency
                                  ? '${agencies.length} agences disponibles'
                                  : 'Accès agence unique',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: scheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Bouton d'action contextuel
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surface.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: scheme.outlineVariant.withValues(
                                alpha: 0.4,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (canChangeAgency) ...[
                                Icon(
                                  selectedAgency == null
                                      ? Icons.all_inclusive_rounded
                                      : Icons.swap_horiz_rounded,
                                  size: 14,
                                  color: scheme.primary,
                                ),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                selectedAgency == null
                                    ? 'Toutes les agences'
                                    : canChangeAgency
                                    ? 'Changer d\'agence'
                                    : 'Agence unique',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurface,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                canChangeAgency
                                    ? Icons.chevron_right
                                    : Icons.lock_outline_rounded,
                                size: 16,
                                color: scheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Rond coloré dans l'angle supérieur gauche
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: selectedAgency != null
                          ? LinearGradient(
                              colors: [
                                _parseColor(selectedAgency.brandColor),
                                _parseColor(
                                  selectedAgency.brandColor,
                                ).withValues(alpha: 0.7),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : LinearGradient(
                              colors: [
                                AppColors.deepBlue.withValues(alpha: 0.2),
                                AppColors.deepBlue.withValues(alpha: 0.1),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                      boxShadow: [
                        BoxShadow(
                          color: selectedAgency != null
                              ? _parseColor(
                                  selectedAgency.brandColor,
                                ).withValues(alpha: 0.4)
                              : AppColors.deepBlue.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: selectedAgency == null
                          ? Icon(
                              Icons.all_inclusive_rounded,
                              color: AppColors.deepBlue.withValues(alpha: 0.8),
                              size: 20,
                            )
                          : Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.15),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header avec rond et texte
              Row(
                children: [
                  // Skeleton du rond coloré
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey.shade300,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Skeleton du nom
                        Container(
                          height: 16,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Skeleton des stats
                        Container(
                          height: 12,
                          width: 80,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Skeleton du bouton changer
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  height: 32,
                  width: 90,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      error: (error, stack) {
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 32),
              const SizedBox(height: 12),
              const Text(
                'Erreur de chargement',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slate,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAgencySwitcher(
    BuildContext context,
    WidgetRef ref,
    List<Agency> agencies,
    Agency? selectedAgency,
  ) {
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final position = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    AgencySwitcherMenu.show(
      context: context,
      ref: ref,
      agencies: agencies,
      selectedAgency: selectedAgency,
      anchorPosition: position,
      anchorSize: size,
      isMobile: false,
    );
  }

  Color _parseColor(String? colorString) {
    if (colorString == null || colorString.isEmpty) {
      return AppColors.deepBlue;
    }

    try {
      // Remove # if present
      final hexColor = colorString.replaceAll('#', '');

      // Parse hex color
      if (hexColor.length == 6) {
        return Color(int.parse('FF$hexColor', radix: 16));
      } else if (hexColor.length == 8) {
        return Color(int.parse(hexColor, radix: 16));
      }
    } catch (e) {
      // Return default color if parsing fails
    }

    return AppColors.deepBlue;
  }
}
