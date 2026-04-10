import 'dart:typed_data';

import 'package:flutter/material.dart';

class EditableAvatar extends StatelessWidget {
  const EditableAvatar({
    super.key,
    this.imageUrl,
    this.previewBytes,
    required this.initials,
    required this.onEdit,
    this.isLoading = false,
    this.radius = 50,
  });

  final String? imageUrl;
  final Uint8List? previewBytes;
  final String initials;
  final VoidCallback onEdit;
  final bool isLoading;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final avatarDiameter = radius * 2;
    final hasPreview = previewBytes != null;
    final hasNetworkImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    Widget avatarChild;
    if (hasPreview) {
      avatarChild = ClipOval(
        child: Image.memory(
          previewBytes!,
          width: avatarDiameter,
          height: avatarDiameter,
          fit: BoxFit.cover,
        ),
      );
    } else if (hasNetworkImage) {
      avatarChild = ClipOval(
        child: Image.network(
          imageUrl!,
          width: avatarDiameter,
          height: avatarDiameter,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _FallbackAvatar(initials: initials, radius: radius);
          },
        ),
      );
    } else {
      avatarChild = _FallbackAvatar(initials: initials, radius: radius);
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(
          width: avatarDiameter,
          height: avatarDiameter,
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : avatarChild,
        ),
        Positioned(
          right: -4,
          bottom: -4,
          child: Material(
            color: Theme.of(context).colorScheme.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: isLoading ? null : onEdit,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FallbackAvatar extends StatelessWidget {
  const _FallbackAvatar({required this.initials, required this.radius});

  final String initials;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontSize: radius * 0.7,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
