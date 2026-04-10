import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../data/models/property_location.dart';

class KayonPropertyMap extends StatelessWidget {
  final List<PropertyLocation> locations;
  final double height;

  const KayonPropertyMap({
    super.key,
    required this.locations,
    this.height = 400,
  });

  static final Map<String, LatLng> _cityCoordinates = {
    'paris': LatLng(48.8566, 2.3522),
    'marseille': LatLng(43.2965, 5.3698),
    'lyon': LatLng(45.7640, 4.8357),
    'toulouse': LatLng(43.6047, 1.4442),
    'nice': LatLng(43.7102, 7.2620),
    'nantes': LatLng(47.2184, -1.5536),
    'strasbourg': LatLng(48.5734, 7.7521),
    'montpellier': LatLng(43.6108, 3.8767),
    'bordeaux': LatLng(44.8378, -0.5792),
    'lille': LatLng(50.6292, 3.0573),
    'rennes': LatLng(48.1173, -1.6778),
    'reims': LatLng(49.2583, 4.0317),
    'le havre': LatLng(49.4944, 0.1079),
    'saint-étienne': LatLng(45.4397, 4.3872),
    'toulon': LatLng(43.1242, 5.9280),
    'grenoble': LatLng(45.1885, 5.7245),
    'dijon': LatLng(47.3220, 5.0415),
    'angers': LatLng(47.4784, -0.5632),
    'nîmes': LatLng(43.8367, 4.3601),
    'villeurbanne': LatLng(45.7660, 4.8795),
  };

  LatLng _resolveCoordinate(String city) {
    final normalizedCity = city.toLowerCase().trim();
    return _cityCoordinates[normalizedCity] ?? LatLng(46.603354, 1.888334);
  }

  List<Marker> _buildMarkers(BuildContext context) {
    return locations.map((location) {
      final point = _resolveCoordinate(location.city);

      return Marker(
        point: point,
        width: 52,
        height: 52,
        builder: (context) => GestureDetector(
          onTap: () => _showLocationDialog(context, location),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF667eea).withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
              ),
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: Color(0xFF667eea),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    location.count.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  void _showLocationDialog(BuildContext context, PropertyLocation location) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(location.city),
        content: Text(
          '${location.count} bien${location.count > 1 ? 's' : ''} disponible${location.count > 1 ? 's' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      clipBehavior: Clip.antiAlias,
      child: FlutterMap(
        options: MapOptions(
          center: LatLng(46.603354, 1.888334),
          zoom: 5.8,
          minZoom: 4.5,
          maxZoom: 18,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.kayon.mobile',
            maxZoom: 19,
          ),
          MarkerLayer(markers: _buildMarkers(context)),
        ],
      ),
    );
  }
}
