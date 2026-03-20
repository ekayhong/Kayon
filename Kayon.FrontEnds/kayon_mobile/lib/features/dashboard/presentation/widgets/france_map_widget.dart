import 'package:flutter/material.dart';
import '../../data/models/property_location.dart';

class FranceMapWidget extends StatefulWidget {
  final List<PropertyLocation> locations;

  const FranceMapWidget({super.key, required this.locations});

  @override
  State<FranceMapWidget> createState() => _FranceMapWidgetState();
}

class _FranceMapWidgetState extends State<FranceMapWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF667eea).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.map_rounded,
                  color: Color(0xFF667eea),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Localisation des biens',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AspectRatio(
            aspectRatio: 1.2,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _FranceMapPainter(
                    locations: widget.locations,
                    progress: _controller.value,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    final cityGroups = <String, int>{};
    for (var loc in widget.locations) {
      cityGroups[loc.city] = (cityGroups[loc.city] ?? 0) + 1;
    }

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: cityGroups.entries.map((entry) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF667eea).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF667eea),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${entry.key} (${entry.value})',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF667eea),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _FranceMapPainter extends CustomPainter {
  final List<PropertyLocation> locations;
  final double progress;

  _FranceMapPainter({required this.locations, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // Dessiner la carte de France simplifiée mais réaliste
    final mapPaint = Paint()
      ..color = Colors.grey[200]!
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.grey[400]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Contour réaliste de la France métropolitaine (coordonnées normalisées 0-1)
    final francePoints = [
      const Offset(0.52, 0.10), // Nord (vers Dunkerque)
      const Offset(0.60, 0.15), // Nord-Est (vers frontière belge)
      const Offset(0.75, 0.20), // Est (vers Strasbourg)
      const Offset(0.80, 0.35), // Est (Alsace)
      const Offset(0.75, 0.50), // Sud-Est (vers Suisse)
      const Offset(0.80, 0.65), // Alpes
      const Offset(0.72, 0.78), // Côte d'Azur (Nice)
      const Offset(0.62, 0.82), // Méditerranée (Marseille)
      const Offset(0.48, 0.85), // Méditerranée (Montpellier)
      const Offset(0.35, 0.82), // Pyrénées Est
      const Offset(0.18, 0.75), // Pyrénées Ouest (frontière Espagne)
      const Offset(0.10, 0.68), // Côte Atlantique Sud (Bayonne)
      const Offset(0.12, 0.55), // Côte Atlantique (Bordeaux)
      const Offset(0.08, 0.42), // Côte Atlantique (Nantes)
      const Offset(0.15, 0.30), // Bretagne pointe
      const Offset(0.22, 0.28), // Bretagne Nord
      const Offset(0.28, 0.25), // Normandie
      const Offset(0.35, 0.18), // Normandie Nord
      const Offset(0.42, 0.12), // Manche (Le Havre)
    ];

    final path = Path();
    for (int i = 0; i < francePoints.length; i++) {
      final point = Offset(
        francePoints[i].dx * size.width,
        francePoints[i].dy * size.height,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();

    canvas.drawPath(path, mapPaint);
    canvas.drawPath(path, borderPaint);

    // Dessiner les points pour chaque ville
    final pointPaint = Paint()
      ..color = const Color(0xFF667eea)
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..color = const Color(0xFF667eea).withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    for (var location in locations) {
      final point = _getCityPosition(location.city, size);
      final animatedRadius = 6 * progress;

      // Effet de glow
      canvas.drawCircle(point, animatedRadius * 2, glowPaint);
      // Point principal
      canvas.drawCircle(point, animatedRadius, pointPaint);

      // Nombre de biens si > 1
      if (location.count > 1) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: location.count.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(
            point.dx - textPainter.width / 2,
            point.dy - textPainter.height / 2,
          ),
        );
      }
    }
  }

  Offset _getCityPosition(String city, Size size) {
    // Coordonnées approximatives des villes françaises (normalisées)
    final cities = {
      'Paris': const Offset(0.52, 0.35),
      'Lyon': const Offset(0.58, 0.55),
      'Marseille': const Offset(0.60, 0.75),
      'Toulouse': const Offset(0.35, 0.75),
      'Nice': const Offset(0.70, 0.75),
      'Nantes': const Offset(0.25, 0.50),
      'Strasbourg': const Offset(0.75, 0.40),
      'Montpellier': const Offset(0.50, 0.75),
      'Bordeaux': const Offset(0.25, 0.65),
      'Lille': const Offset(0.48, 0.20),
      'Rennes': const Offset(0.20, 0.45),
      'Reims': const Offset(0.58, 0.30),
      'Le Havre': const Offset(0.35, 0.35),
      'Saint-Étienne': const Offset(0.58, 0.58),
      'Toulon': const Offset(0.65, 0.78),
      'Grenoble': const Offset(0.62, 0.60),
      'Dijon': const Offset(0.60, 0.45),
      'Angers': const Offset(0.25, 0.52),
      'Nîmes': const Offset(0.55, 0.73),
      'Villeurbanne': const Offset(0.59, 0.56),
    };

    final normalized = cities[city] ?? const Offset(0.5, 0.5);
    return Offset(normalized.dx * size.width, normalized.dy * size.height);
  }

  @override
  bool shouldRepaint(_FranceMapPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
