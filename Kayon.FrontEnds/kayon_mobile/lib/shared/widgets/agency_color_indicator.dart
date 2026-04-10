import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/agency/presentation/providers/agency_providers.dart';
import '../../core/theme/app_theme.dart';

/// Widget qui affiche un rond coloré avec la couleur de l'agence (style switcher)
class AgencyColorIndicator extends ConsumerWidget {
  final String? agencyId;
  final double size;

  const AgencyColorIndicator({
    super.key,
    required this.agencyId,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (agencyId == null) {
      return SizedBox(width: size, height: size);
    }

    final agencyAsync = ref.watch(agencyDetailProvider(agencyId!));

    return agencyAsync.when(
      data: (agency) {
        final color = _parseColor(agency.brandColor);
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                color,
                color.withValues(alpha: 0.7),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: size * 0.45,
              height: size * 0.45,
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
        );
      },
      loading: () => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      error: (_, _) => SizedBox(width: size, height: size),
    );
  }

  Color _parseColor(String hexColor) {
    try {
      final hex = hexColor.replaceAll('#', '');
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      } else if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
      return AppColors.deepBlue;
    } catch (e) {
      return AppColors.deepBlue;
    }
  }
}
