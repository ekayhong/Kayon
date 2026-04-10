import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../data/datasources/media_remote_datasource.dart';

/// Widget pour la gestion des photos d'une propriété
/// - Sélection de photos depuis la galerie/appareil photo
/// - Optimisation automatique avant upload (compression, redimensionnement)
/// - Upload multiple avec indicateur de progression
/// - Réorganisation par drag & drop
/// - Suppression de photos
class PropertyPhotosWidget extends StatefulWidget {
  final String? propertyId;
  final List<String> initialPhotoUrls;
  final MediaRemoteDatasource mediaDataSource;
  final Function(List<PlatformFile> photos)? onPhotosSelected;
  final Function(List<String> photoUrls)? onPhotosUploaded;
  final Function(String photoUrl)? onPhotoDeleted;
  final Function(List<String> orderedUrls)? onPhotosReordered;
  final int maxPhotos;
  final bool enabled;

  const PropertyPhotosWidget({
    super.key,
    this.propertyId,
    this.initialPhotoUrls = const [],
    required this.mediaDataSource,
    this.onPhotosSelected,
    this.onPhotosUploaded,
    this.onPhotoDeleted,
    this.onPhotosReordered,
    this.maxPhotos = 20,
    this.enabled = true,
  });

  @override
  State<PropertyPhotosWidget> createState() => PropertyPhotosWidgetState();
}

class PropertyPhotosWidgetState extends State<PropertyPhotosWidget> {
  List<String> _photoUrls = [];
  final List<PlatformFile> _pendingPhotos = [];
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _photoUrls = List.from(widget.initialPhotoUrls);
  }

  @override
  Widget build(BuildContext context) {
    final totalPhotos = _photoUrls.length + _pendingPhotos.length;
    final canAddMore = totalPhotos < widget.maxPhotos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // En-tête
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Photos (${_photoUrls.length}/${widget.maxPhotos})',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (widget.enabled && canAddMore)
              FilledButton.icon(
                onPressed: _isUploading ? null : _pickPhotos,
                icon: const Icon(Icons.add_photo_alternate),
                label: const Text('Ajouter'),
              ),
          ],
        ),
        const SizedBox(height: 16),

        // Message d'erreur
        if (_errorMessage != null)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade700),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => setState(() => _errorMessage = null),
                ),
              ],
            ),
          ),

        // Indicateur de progression d'upload
        if (_isUploading)
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Upload en cours... ${(_uploadProgress * 100).toInt()}%',
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: _uploadProgress,
                  backgroundColor: Colors.blue.shade100,
                  valueColor: AlwaysStoppedAnimation(Colors.blue.shade700),
                ),
              ],
            ),
          ),

        // Grille de photos
        if (_photoUrls.isEmpty && _pendingPhotos.isEmpty)
          _buildEmptyState()
        else
          _buildPhotoGrid(),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300,
          style: BorderStyle.solid,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 48,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              'Aucune photo',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Ajoutez des photos de la propriété',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: _photoUrls.length + _pendingPhotos.length,
      itemBuilder: (context, index) {
        if (index < _photoUrls.length) {
          return _buildPhotoCard(_photoUrls[index], index, false);
        } else {
          final pendingIndex = index - _photoUrls.length;
          return _buildPendingPhotoCard(_pendingPhotos[pendingIndex], index);
        }
      },
    );
  }

  Widget _buildPendingPhotoCard(PlatformFile pendingPhoto, int index) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: pendingPhoto.bytes != null
                ? Image.memory(
                    pendingPhoto.bytes!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (_, _, _) => _brokenImagePlaceholder(),
                  )
                : _brokenImagePlaceholder(),
          ),
        ),
        Positioned(
          top: 4,
          left: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.orange.shade700,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'En attente',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        if (widget.enabled && !_isUploading)
          Positioned(
            top: 4,
            right: 4,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _removePendingPhoto(index - _photoUrls.length),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red.shade700,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 16),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPhotoCard(String photoPath, int index, bool isPending) {
    final hasPath = photoPath.trim().isNotEmpty;

    return Stack(
      children: [
        // Image
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildPhotoPreview(photoPath: photoPath, hasPath: hasPath),
          ),
        ),

        // Badge "Photo principale"
        if (!isPending && index == 0)
          Positioned(
            top: 4,
            left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blue.shade700,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Principale',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

        // Bouton supprimer
        if (widget.enabled && !_isUploading)
          Positioned(
            top: 4,
            right: 4,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _deletePhoto(index),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red.shade700,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 16),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPhotoPreview({
    required String photoPath,
    required bool hasPath,
  }) {
    if (!hasPath) {
      return _brokenImagePlaceholder();
    }

    return Image.network(
      photoPath,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: CircularProgressIndicator(
            value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                : null,
          ),
        );
      },
      errorBuilder: (_, _, _) => _brokenImagePlaceholder(),
    );
  }

  Widget _brokenImagePlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      child: Icon(Icons.broken_image, color: Colors.grey.shade400),
    );
  }

  Future<void> _pickPhotos() async {
    try {
      setState(() {
        _errorMessage = null;
      });

      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: true,
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final totalPhotos = _photoUrls.length + _pendingPhotos.length;
      final remainingSlots = widget.maxPhotos - totalPhotos;

      if (result.files.length > remainingSlots) {
        setState(() {
          _errorMessage =
              'Vous ne pouvez ajouter que $remainingSlots photo(s) supplémentaire(s)';
        });
        return;
      }

      final selectedPhotos = <PlatformFile>[];
      for (var file in result.files) {
        if (file.bytes != null ||
            (file.path != null && file.path!.isNotEmpty)) {
          selectedPhotos.add(file);
        }
      }

      if (selectedPhotos.isNotEmpty) {
        setState(() {
          _pendingPhotos.addAll(selectedPhotos);
        });

        widget.onPhotosSelected?.call(selectedPhotos);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur lors de la sélection des photos: $e';
      });
    }
  }

  void _removePendingPhoto(int index) {
    setState(() {
      _pendingPhotos.removeAt(index);
    });
  }

  void _deletePhoto(int index) {
    final photoUrl = _photoUrls[index];
    setState(() {
      _photoUrls.removeAt(index);
    });
    widget.onPhotoDeleted?.call(photoUrl);
  }

  /// Méthode publique pour uploader les photos en attente
  Future<bool> uploadPendingPhotos() async {
    if (_pendingPhotos.isEmpty || widget.propertyId == null) {
      return true;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
      _errorMessage = null;
    });

    try {
      // Upload via API
      final uploadedMedias = await widget.mediaDataSource
          .uploadMultiplePlatformMedia(
            propertyId: widget.propertyId!,
            files: _pendingPhotos,
            onProgress: (current, total) {
              setState(() {
                _uploadProgress = current / total;
              });
            },
          );

      // Extraire les URLs des photos uploadées
      final uploadedUrls = uploadedMedias.map((m) => m.url).toList();

      setState(() {
        _photoUrls.addAll(uploadedUrls);
        _pendingPhotos.clear();
        _isUploading = false;
      });

      widget.onPhotosUploaded?.call(uploadedUrls);
      return true;
    } catch (e) {
      setState(() {
        _isUploading = false;
        _errorMessage = 'Erreur lors de l\'upload: $e';
      });
      debugPrint('❌ Upload error: $e');
      return false;
    }
  }

  /// Obtenir toutes les URLs de photos (déjà uploadées + en attente)
  List<String> get allPhotoUrls => _photoUrls;

  /// Obtenir les photos en attente d'upload
  List<PlatformFile> get pendingPhotos => _pendingPhotos;

  /// Vérifier s'il y a des photos en attente
  bool get hasPendingPhotos => _pendingPhotos.isNotEmpty;
}
