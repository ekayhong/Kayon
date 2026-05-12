import 'package:flutter/material.dart';
import '../../../domain/entities/property.dart';

/// 📝 Formulaire pour ajouter/éditer une pièce
/// Peut être utilisé dans un dialog ou une feuille modale
class PropertyRoomForm extends StatefulWidget {
  final PropertyRoom? room;
  final Function(PropertyRoom) onSave;

  const PropertyRoomForm({super.key, this.room, required this.onSave});

  @override
  State<PropertyRoomForm> createState() => _PropertyRoomFormState();
}

class _PropertyRoomFormState extends State<PropertyRoomForm> {
  late final TextEditingController nameController;
  late final TextEditingController surfaceController;
  late final TextEditingController descriptionController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.room?.name ?? '');
    surfaceController = TextEditingController(
      text: widget.room?.surface.toStringAsFixed(1) ?? '',
    );
    descriptionController = TextEditingController(
      text: widget.room?.description ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    surfaceController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final room = PropertyRoom(
      name: nameController.text.trim(),
      surface: double.parse(surfaceController.text),
      description: descriptionController.text.isEmpty
          ? null
          : descriptionController.text.trim(),
      features: widget.room?.features ?? {},
    );

    widget.onSave(room);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.room != null;

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            if (Navigator.canPop(context))
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ),

            // Title
            Text(
              isEditing ? 'Modifier la pièce' : 'Ajouter une pièce',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),

            // Nom de la pièce
            TextFormField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Nom de la pièce *',
                hintText: 'ex: Chambre 1, Cuisine, Salle de bain...',
                prefixIcon: const Icon(Icons.meeting_room_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le nom de la pièce est obligatoire';
                }
                if (value.length < 2) {
                  return 'Le nom doit faire au moins 2 caractères';
                }
                if (value.length > 50) {
                  return 'Le nom ne peut pas dépasser 50 caractères';
                }
                return null;
              },
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // Surface
            TextFormField(
              controller: surfaceController,
              decoration: InputDecoration(
                labelText: 'Surface (m²) *',
                hintText: 'ex: 25.5',
                prefixIcon: const Icon(Icons.aspect_ratio),
                suffixText: 'm²',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'La surface est obligatoire';
                }
                final surface = double.tryParse(value);
                if (surface == null) {
                  return 'Veuillez entrer un nombre valide';
                }
                if (surface <= 0) {
                  return 'La surface doit être supérieure à 0';
                }
                if (surface > 10000) {
                  return 'Veuillez vérifier la surface saisie';
                }
                return null;
              },
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: descriptionController,
              decoration: InputDecoration(
                labelText: 'Description (optionnel)',
                hintText: 'ex: Vue sur jardin, chauffage électrique...',
                prefixIcon: const Icon(Icons.description_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              maxLines: 3,
              minLines: 2,
              validator: (value) {
                if (value != null && value.length > 200) {
                  return 'La description ne peut pas dépasser 200 caractères';
                }
                return null;
              },
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 24),

            // Boutons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(120, 48),
                  ),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(120, 48),
                  ),
                  child: Text(isEditing ? 'Modifier' : 'Ajouter'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
