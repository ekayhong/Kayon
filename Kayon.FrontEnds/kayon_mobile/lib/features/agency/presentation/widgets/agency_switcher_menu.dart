import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/address.dart';
import '../providers/agency_context_provider.dart';

/// Menu de changement d'agence réutilisable pour web et mobile
class AgencySwitcherMenu {
  static void show({
    required BuildContext context,
    required WidgetRef ref,
    required List<Agency> agencies,
    required Agency? selectedAgency,
    Offset? anchorPosition,
    Size? anchorSize,
    bool isMobile = false,
  }) {
    if (isMobile) {
      _showMobileMenu(
        context,
        ref,
        agencies,
        selectedAgency,
        anchorPosition,
        anchorSize,
      );
    } else {
      _showWebMenu(
        context,
        ref,
        agencies,
        selectedAgency,
        anchorPosition,
        anchorSize,
      );
    }
  }

  static void _showMobileMenu(
    BuildContext context,
    WidgetRef ref,
    List<Agency> agencies,
    Agency? selectedAgency,
    Offset? anchorPosition,
    Size? anchorSize,
  ) {
    final fabSize = 56.0;
    final fabMargin = 16.0;
    final bottomNavBarHeight =
        80.0; // Hauteur approximative de la bottom nav bar
    final menuWidth = 240.0;
    final spacing = 12.0; // Espace entre le menu et le FAB

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.01),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder:
          (
            BuildContext buildContext,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            return SafeArea(
              child: Stack(
                children: [
                  Positioned(
                    right: fabMargin + fabSize + spacing, // À gauche du FAB
                    bottom:
                        bottomNavBarHeight +
                        fabMargin, // Aligné par le bas avec le FAB
                    child: FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.85, end: 1.0).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutBack,
                          ),
                        ),
                        alignment: Alignment.bottomRight,
                        child: _buildMenuContent(
                          buildContext,
                          ref,
                          agencies,
                          selectedAgency,
                          menuWidth,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
    );
  }

  static void _showWebMenu(
    BuildContext context,
    WidgetRef ref,
    List<Agency> agencies,
    Agency? selectedAgency,
    Offset? anchorPosition,
    Size? anchorSize,
  ) {
    if (anchorPosition == null || anchorSize == null) return;

    final buttonHeight = 40.0;
    final buttonBottomMargin = 16.0;
    final buttonVerticalCenter =
        anchorPosition.dy +
        anchorSize.height -
        buttonBottomMargin -
        (buttonHeight / 2);
    final menuWidth = 240.0;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.01),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder:
          (
            BuildContext buildContext,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) {
            return Stack(
              children: [
                Positioned(
                  left: anchorPosition.dx + anchorSize.width + 12,
                  top: buttonVerticalCenter - 50, // Centré approximativement
                  child: FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.85, end: 1.0).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutBack,
                        ),
                      ),
                      alignment: Alignment.centerLeft,
                      child: _buildMenuContent(
                        buildContext,
                        ref,
                        agencies,
                        selectedAgency,
                        menuWidth,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
    );
  }

  static Widget _buildMenuContent(
    BuildContext context,
    WidgetRef ref,
    List<Agency> agencies,
    Agency? selectedAgency,
    double width,
  ) {
    final canSwitchAgency = agencies.length > 1;

    return Material(
      elevation: 16,
      borderRadius: BorderRadius.circular(20),
      shadowColor: Colors.black.withValues(alpha: 0.15),
      color: Colors.white,
      child: Container(
        width: width,
        constraints: const BoxConstraints(maxHeight: 450),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header moderne avec titre
            Container(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.deepBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.business_rounded,
                      color: AppColors.deepBlue,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Sélectionner une agence',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            // Liste scrollable
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (canSwitchAgency)
                      InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                          ref.read(currentAgencyProvider.notifier).selectAll();
                        },
                        child: _CompactAgencyTile(
                          title: 'Toutes les agences',
                          subtitle: '${agencies.length} agences',
                          color: null,
                          isSelected: selectedAgency == null,
                        ),
                      ),
                    ...agencies.map(
                      (agency) => InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                          ref
                              .read(currentAgencyProvider.notifier)
                              .selectAgency(agency.id);
                        },
                        child: _CompactAgencyTile(
                          title: agency.legalName,
                          subtitle: null,
                          color: _parseColor(agency.brandColor),
                          isSelected: selectedAgency?.id == agency.id,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color _parseColor(String? hexColor) {
    try {
      if (hexColor == null || hexColor.isEmpty) {
        return AppColors.deepBlue;
      }

      final hex = hexColor.replaceAll('#', '').trim();

      if (hex.length != 6) {
        return AppColors.deepBlue;
      }

      final color = Color(int.parse('FF$hex', radix: 16));
      return color;
    } catch (e) {
      return AppColors.deepBlue;
    }
  }
}

/// Tile compact pour les agences
class _CompactAgencyTile extends StatelessWidget {
  const _CompactAgencyTile({
    required this.title,
    this.subtitle,
    required this.isSelected,
    this.color,
  });

  final String title;
  final String? subtitle;
  final bool isSelected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isSelected
            ? (color ?? AppColors.deepBlue).withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        border: isSelected
            ? Border.all(
                color: (color ?? AppColors.deepBlue).withValues(alpha: 0.4),
                width: 1.5,
              )
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            // Avatar avec gradient moderne
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: color != null
                    ? LinearGradient(
                        colors: [color!, color!.withValues(alpha: 0.7)],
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
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: (color ?? AppColors.deepBlue).withValues(
                            alpha: 0.3,
                          ),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: color == null
                    ? Icon(
                        Icons.all_inclusive_rounded,
                        color: AppColors.deepBlue.withValues(alpha: 0.8),
                        size: 18,
                      )
                    : Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            // Texte
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w600,
                      fontSize: 14,
                      color: const Color(0xFF1A1A1A),
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Indicateur de sélection moderne
            if (isSelected)
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: color ?? AppColors.deepBlue,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (color ?? AppColors.deepBlue).withValues(
                        alpha: 0.3,
                      ),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 12,
                ),
              )
            else
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
