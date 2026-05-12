import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'dart:typed_data';

/// Dialog de recadrage et d'amélioration de photo de profil.
///
/// Fonctionnalités :
/// - Pinch-to-zoom + pan tactile (geste multi-touch corrigé)
/// - Slider de zoom + boutons +/−
/// - Ajustement optimal automatique (remplissage circulaire, sans bandes noires)
/// - Overlay circulaire (aperçu avatar exact)
/// - Grille des tiers clippée dans le cercle
/// - Sliders Luminosité / Contraste / Saturation
/// - Bouton Réinitialiser
class ImageCropDialog extends StatefulWidget {
  const ImageCropDialog({
    super.key,
    required this.imageBytes,
    this.aspectRatio = 1.0,
    this.title = 'Recadrer la photo',
  });

  final Uint8List imageBytes;
  final double aspectRatio;
  final String title;

  @override
  State<ImageCropDialog> createState() => _ImageCropDialogState();
}

class _ImageCropDialogState extends State<ImageCropDialog> {
  img.Image? _originalImage;
  img.Image? _processedImage;
  bool _isProcessing = false;

  // Réglages couleur [-1, 1]
  double _brightness = 0;
  double _contrast = 0;
  double _saturation = 0;

  // Position et zoom
  Offset _offset = Offset.zero;
  double _scale = 1.0;
  double _minScale = 1.0; // mis à jour au chargement (= cover scale)
  static const double _maxScale = 6.0;

  // État de suivi du geste (capturé à l'onScaleStart)
  double _gestureStartScale = 1.0;
  Offset _gestureStartOffset = Offset.zero;
  Offset _gestureStartFocalPoint = Offset.zero;

  static const double _kFrameSize = 300.0;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  // ── Chargement ────────────────────────────────────────────────────────────

  Future<void> _loadImage() async {
    final decoded = img.decodeImage(widget.imageBytes);
    if (decoded == null) return;

    final cover = _coverScaleFor(decoded.width, decoded.height);
    setState(() {
      _originalImage = decoded;
      _processedImage = decoded.clone();
      _minScale = cover;
      _scale = cover;
      _offset = Offset.zero;
    });
  }

  // ── Calcul du zoom ────────────────────────────────────────────────────────

  /// Échelle minimale pour remplir le cadre (équivalent BoxFit.cover).
  /// À scale = _minScale, l'image couvre exactement le cercle — pas de bandes noires.
  double _coverScaleFor(int w, int h) {
    return (max(w, h) / min(w, h)).clamp(1.0, _maxScale);
  }

  double get _coverScale =>
      _coverScaleFor(_originalImage?.width ?? 1, _originalImage?.height ?? 1);

  // ── Actions ───────────────────────────────────────────────────────────────

  /// Ajustement optimal : zoom cover + centrage.
  void _applyAutoOptimal() {
    setState(() {
      _scale = _coverScale;
      _offset = Offset.zero;
    });
  }

  void _resetAll() {
    setState(() {
      _brightness = 0;
      _contrast = 0;
      _saturation = 0;
      _processedImage = _originalImage?.clone();
      _scale = _coverScale;
      _offset = Offset.zero;
    });
  }

  Future<void> _applyAdjustments() async {
    if (_originalImage == null) return;
    setState(() => _isProcessing = true);

    var adjusted = _originalImage!.clone();
    if (_brightness != 0 || _contrast != 0 || _saturation != 0) {
      adjusted = img.adjustColor(
        adjusted,
        brightness: (1.0 + _brightness).clamp(0.0, 2.0),
        contrast: (1.0 + _contrast).clamp(0.0, 2.0),
        saturation: (1.0 + _saturation).clamp(0.0, 2.0),
      );
    }

    setState(() {
      _processedImage = adjusted;
      _isProcessing = false;
    });
  }

  // ── Extraction du crop ────────────────────────────────────────────────────
  //
  // Modèle de coordonnées :
  //   Image.memory(fit: BoxFit.contain, width: _kFrameSize, height: _kFrameSize)
  //   → l'image est rendue à (W*f × H*f) centrée dans _kFrameSize×_kFrameSize
  //   où f = min(_kFrameSize/W, _kFrameSize/H)  (facteur BoxFit.contain)
  //
  //   Transform.scale(_scale) élargit autour du centre (150, 150) du widget.
  //   Transform.translate(_offset) déplace ensuite.
  //
  //   Un pixel d'affichage (px, py) ↔ pixel image :
  //     imgX = (px − 150 − _offset.dx) / (_scale * f) + W/2
  //     imgY = (py − 150 − _offset.dy) / (_scale * f) + H/2
  //
  //   Coin haut-gauche du cadre (0, 0) → top-left du crop image.

  Future<Uint8List?> _cropImage() async {
    if (_processedImage == null) return null;
    try {
      final W = _processedImage!.width.toDouble();
      final H = _processedImage!.height.toDouble();
      const fs = _kFrameSize;

      final f = min(fs / W, fs / H); // facteur BoxFit.contain
      final totalScale = _scale * f;

      final imgX0 = (-fs / 2 - _offset.dx) / totalScale + W / 2;
      final imgY0 = (-fs / 2 - _offset.dy) / totalScale + H / 2;
      final cropPx = fs / totalScale;

      final x = imgX0.round().clamp(0, W.toInt() - 1);
      final y = imgY0.round().clamp(0, H.toInt() - 1);
      final w = cropPx.round().clamp(1, W.toInt() - x);
      final h = cropPx.round().clamp(1, H.toInt() - y);

      final cropped = img.copyCrop(
        _processedImage!,
        x: x,
        y: y,
        width: w,
        height: h,
      );
      final resized = img.copyResize(cropped, width: 512, height: 512);
      return Uint8List.fromList(img.encodeJpg(resized, quality: 90));
    } catch (e) {
      debugPrint('Crop error: $e');
      return null;
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 750),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(child: _buildCropArea()),
            ),
            _buildZoomControls(),
            if (_processedImage != null) ...[
              const Divider(height: 1),
              _buildAdjustmentSlider(
                'Luminosité',
                Icons.brightness_6,
                _brightness,
                (v) {
                  setState(() => _brightness = v);
                  _applyAdjustments();
                },
              ),
              _buildAdjustmentSlider('Contraste', Icons.contrast, _contrast, (
                v,
              ) {
                setState(() => _contrast = v);
                _applyAdjustments();
              }),
              _buildAdjustmentSlider('Saturation', Icons.palette, _saturation, (
                v,
              ) {
                setState(() => _saturation = v);
                _applyAdjustments();
              }),
            ],
            const Divider(height: 1),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomControls() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 8, 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.remove, size: 20),
            tooltip: 'Dézoomer',
            onPressed: () => setState(
              () => _scale = (_scale / 1.25).clamp(_minScale, _maxScale),
            ),
          ),
          Expanded(
            child: Slider(
              value: _scale.clamp(_minScale, _maxScale),
              min: _minScale,
              max: _maxScale,
              onChanged: (v) => setState(() => _scale = v),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 20),
            tooltip: 'Zoomer',
            onPressed: () => setState(
              () => _scale = (_scale * 1.25).clamp(_minScale, _maxScale),
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '${(_scale * 100).round()}%',
              style: const TextStyle(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 4),
          FilledButton.tonal(
            onPressed: _applyAutoOptimal,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(fontSize: 12),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_fix_high, size: 15),
                SizedBox(width: 4),
                Text('Ajust. auto'),
              ],
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildCropArea() {
    if (_processedImage == null) {
      return const SizedBox(
        width: _kFrameSize,
        height: _kFrameSize,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final imageBytes = Uint8List.fromList(img.encodeJpg(_processedImage!));

    return GestureDetector(
      onScaleStart: (details) {
        _gestureStartScale = _scale;
        _gestureStartOffset = _offset;
        _gestureStartFocalPoint = details.localFocalPoint;
      },
      onScaleUpdate: (details) {
        setState(() {
          // Scale relatif au début du geste (pas cumulatif frame par frame)
          _scale = (_gestureStartScale * details.scale).clamp(
            _minScale,
            _maxScale,
          );
          // Pan relatif au point focal de départ
          _offset =
              _gestureStartOffset +
              (details.localFocalPoint - _gestureStartFocalPoint);
        });
      },
      child: Container(
        width: _kFrameSize,
        height: _kFrameSize,
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          children: [
            // Image avec transform
            Center(
              child: Transform.translate(
                offset: _offset,
                child: Transform.scale(
                  scale: _scale,
                  child: Image.memory(
                    imageBytes,
                    width: _kFrameSize,
                    height: _kFrameSize,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            // Overlay : assombrir l'extérieur du cercle + bord blanc + grille des tiers
            CustomPaint(
              painter: _CircularCropOverlayPainter(),
              size: const Size(_kFrameSize, _kFrameSize),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdjustmentSlider(
    String label,
    IconData icon,
    double value,
    ValueChanged<double> onChanged,
  ) {
    final sign = value > 0 ? '+' : '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          SizedBox(
            width: 82,
            child: Text(label, style: const TextStyle(fontSize: 13)),
          ),
          Expanded(
            child: Slider(
              value: value,
              min: -1.0,
              max: 1.0,
              divisions: 100,
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 38,
            child: Text(
              '$sign${value.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 11),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          TextButton.icon(
            icon: const Icon(Icons.restart_alt, size: 16),
            label: const Text('Réinitialiser'),
            onPressed: _resetAll,
          ),
          const Spacer(),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: _isProcessing
                ? null
                : () async {
                    final cropped = await _cropImage();
                    if (context.mounted) {
                      Navigator.pop(context, cropped ?? widget.imageBytes);
                    }
                  },
            child: _isProcessing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Valider'),
          ),
        ],
      ),
    );
  }
}

// ── Overlay circulaire ────────────────────────────────────────────────────────

/// Assombrit la zone extérieure au cercle, dessine un liseré blanc
/// et la grille des tiers clippée à l'intérieur du cercle.
class _CircularCropOverlayPainter extends CustomPainter {
  const _CircularCropOverlayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;

    // Assombrir l'extérieur du cercle
    final outerPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      outerPath,
      Paint()..color = Colors.black.withValues(alpha: 0.55),
    );

    // Liseré blanc du cercle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Grille des tiers (clippée dans le cercle)
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 0.5;
    final w = size.width;
    final h = size.height;
    canvas.drawLine(Offset(w / 3, 0), Offset(w / 3, h), gridPaint);
    canvas.drawLine(Offset(2 * w / 3, 0), Offset(2 * w / 3, h), gridPaint);
    canvas.drawLine(Offset(0, h / 3), Offset(w, h / 3), gridPaint);
    canvas.drawLine(Offset(0, 2 * h / 3), Offset(w, 2 * h / 3), gridPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
