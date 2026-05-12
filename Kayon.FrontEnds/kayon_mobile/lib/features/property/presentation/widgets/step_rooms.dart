import 'package:flutter/material.dart';
import '../../domain/entities/property.dart';
import 'rooms/property_room_list_widget.dart';

/// 4️⃣ Étape 4: Pièces et Salles
/// Permet l'ajout, l'édition et la suppression de pièces
class StepRooms extends StatelessWidget {
  final List<PropertyRoom> rooms;
  final Function(List<PropertyRoom>) onRoomsChanged;

  const StepRooms({
    super.key,
    required this.rooms,
    required this.onRoomsChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Text(
            'Pièces et Salles',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Décrivez les différentes pièces de votre bien pour une meilleure présentation',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),

          // Room list widget
          PropertyRoomListWidget(
            rooms: rooms,
            onRoomsChanged: onRoomsChanged,
            isEnabled: true,
          ),
        ],
      ),
    );
  }
}
