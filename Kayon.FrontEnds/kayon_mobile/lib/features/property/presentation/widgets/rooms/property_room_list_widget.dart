import 'package:flutter/material.dart';
import '../../../domain/entities/property.dart';
import 'property_room_card.dart';
import 'property_room_form.dart';

/// 🏠 Widget réutilisable pour gérer la liste des pièces
/// Gère l'ajout, la modification et la suppression de pièces
class PropertyRoomListWidget extends StatefulWidget {
  final List<PropertyRoom> rooms;
  final Function(List<PropertyRoom>) onRoomsChanged;
  final bool isEnabled;

  const PropertyRoomListWidget({
    super.key,
    required this.rooms,
    required this.onRoomsChanged,
    this.isEnabled = true,
  });

  @override
  State<PropertyRoomListWidget> createState() => _PropertyRoomListWidgetState();
}

class _PropertyRoomListWidgetState extends State<PropertyRoomListWidget> {
  late List<PropertyRoom> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = List.from(widget.rooms);
  }

  @override
  void didUpdateWidget(PropertyRoomListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rooms != widget.rooms) {
      _rooms = List.from(widget.rooms);
    }
  }

  void _addRoom() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => PropertyRoomForm(
        onSave: (room) {
          setState(() {
            _rooms.add(room);
          });
          widget.onRoomsChanged(_rooms);
          Navigator.pop(context);

          // Afficher un message de confirmation
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Pièce "${room.name}" ajoutée'),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
      ),
    );
  }

  void _editRoom(int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => PropertyRoomForm(
        room: _rooms[index],
        onSave: (room) {
          setState(() {
            _rooms[index] = room;
          });
          widget.onRoomsChanged(_rooms);
          Navigator.pop(context);

          // Afficher un message de confirmation
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Pièce "${room.name}" modifiée'),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
      ),
    );
  }

  void _deleteRoom(int index) {
    final roomName = _rooms[index].name;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la pièce ?'),
        content: Text('Êtes-vous sûr de vouloir supprimer "$roomName" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _rooms.removeAt(index);
              });
              widget.onRoomsChanged(_rooms);
              Navigator.pop(context);

              // Afficher un message de confirmation
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Pièce "$roomName" supprimée'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Status message
        if (_rooms.isEmpty)
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: Column(
              children: [
                Icon(
                  Icons.home_outlined,
                  size: 32,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  'Aucune pièce ajoutée',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Cliquez sur "Ajouter une pièce" pour commencer',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              // Summary
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_rooms.length} pièce${_rooms.length > 1 ? 's' : ''}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Total: ${_rooms.fold<double>(0, (sum, room) => sum + room.surface).toStringAsFixed(1)} m²',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // List of rooms
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _rooms.length,
                separatorBuilder: (_, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) => PropertyRoomCard(
                  room: _rooms[index],
                  index: index,
                  onEdit: widget.isEnabled ? () => _editRoom(index) : null,
                  onDelete: widget.isEnabled ? () => _deleteRoom(index) : null,
                ),
              ),
            ],
          ),

        const SizedBox(height: 16),

        // Add button
        ElevatedButton.icon(
          onPressed: widget.isEnabled ? _addRoom : null,
          icon: const Icon(Icons.add),
          label: const Text('Ajouter une pièce'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ],
    );
  }
}
