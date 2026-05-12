import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:typed_data';

class ImagePickerWidget extends StatelessWidget {
  final String? imageUrl;
  final File? imageFile;
  final Uint8List? imageBytes;
  final VoidCallback onPickImage;
  final VoidCallback? onRemoveImage;
  final String label;
  final double size;
  final bool isLoading;

  const ImagePickerWidget({
    super.key,
    this.imageUrl,
    this.imageFile,
    this.imageBytes,
    required this.onPickImage,
    this.onRemoveImage,
    this.label = 'Ajouter une image',
    this.size = 150,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage =
        imageUrl != null || imageFile != null || imageBytes != null;

    return Column(
      children: [
        InkWell(
          onTap: isLoading ? null : onPickImage,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300, width: 2),
            ),
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : hasImage
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: imageBytes != null
                            ? Image.memory(imageBytes!, fit: BoxFit.cover)
                            : imageFile != null
                            ? Image.file(imageFile!, fit: BoxFit.cover)
                            : Image.network(
                                imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.broken_image,
                                    size: 48,
                                    color: Colors.grey,
                                  );
                                },
                              ),
                      ),
                      if (onRemoveImage != null)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Material(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(20),
                            child: InkWell(
                              onTap: onRemoveImage,
                              borderRadius: BorderRadius.circular(20),
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(
                                  Icons.close,
                                  size: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
          ),
        ),
        if (hasImage && !isLoading) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onPickImage,
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Changer'),
          ),
        ],
      ],
    );
  }
}
