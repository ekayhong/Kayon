import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:pdfrx/pdfrx.dart';
import 'dart:typed_data';
import '../../../../core/services/dio_service.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/constants/api_constants.dart';

class TemplatePdfPreview extends ConsumerStatefulWidget {
  final String templateId;

  const TemplatePdfPreview({super.key, required this.templateId});

  @override
  ConsumerState<TemplatePdfPreview> createState() => _TemplatePdfPreviewState();
}

class _TemplatePdfPreviewState extends ConsumerState<TemplatePdfPreview> {
  Uint8List? _pdfBytes;
  bool _isLoading = true;
  String? _errorMessage;
  final PdfViewerController _controller = PdfViewerController();
  int _currentPage = 1;
  int _totalPages = 0;

  @override
  void initState() {
    super.initState();
    _loadPdfPreview();
  }

  Future<void> _loadPdfPreview() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final dioService = getIt<DioService>();

      // Télécharger le PDF avec authentification via documentsClient
      final response = await dioService.documentsClient.get(
        '${ApiConstants.documentTemplatesEndpoint}/${widget.templateId}/preview',
        options: Options(responseType: ResponseType.bytes),
      );

      if (mounted) {
        setState(() {
          _pdfBytes = Uint8List.fromList(response.data);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Erreur lors du chargement de l\'aperçu: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (_isLoading) {
      return _buildLoading();
    }

    if (_errorMessage != null) {
      return _buildError();
    }

    if (_pdfBytes == null) {
      return _buildError();
    }

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aperçu avec données fictives',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
              Text(
                _totalPages > 0
                    ? 'Page $_currentPage / $_totalPages'
                    : 'Chargement...',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        // PDF Viewer
        Expanded(
          child: PdfViewer.data(
            _pdfBytes!,
            sourceName: 'preview_${widget.templateId}.pdf',
            controller: _controller,
            params: PdfViewerParams(
              margin: 8,
              backgroundColor: scheme.surfaceContainerHighest,
              minScale: 0.5,
              maxScale: 5.0,
              panAxis: PanAxis.free,
              scaleEnabled: true,
              panEnabled: true,
              onPageChanged: (pageNumber) {
                setState(() {
                  _currentPage = pageNumber ?? 1;
                });
              },
              onViewerReady: (document, controller) {
                setState(() {
                  _totalPages = document.pages.length;
                  _currentPage = 1;
                });
              },
            ),
          ),
        ),
        // Actions
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              height: 48,
              child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Navigation
                IconButton(
                  icon: const Icon(Icons.first_page, size: 20),
                  onPressed: _currentPage > 1
                      ? () => _controller.goToPage(pageNumber: 1)
                      : null,
                  tooltip: 'Première page',
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left, size: 20),
                  onPressed: _currentPage > 1
                      ? () => _controller.goToPage(pageNumber: _currentPage - 1)
                      : null,
                  tooltip: 'Page précédente',
                ),
                const SizedBox(width: 16),
                // Zoom
                IconButton(
                  icon: const Icon(Icons.zoom_out, size: 20),
                  onPressed: () {
                    final currentZoom = _controller.currentZoom;
                    final newZoom = (currentZoom * 0.8).clamp(0.5, 5.0);
                    _controller.setZoom(Offset.zero, newZoom);
                  },
                  tooltip: 'Zoom arrière',
                ),
                IconButton(
                  icon: const Icon(Icons.zoom_in, size: 20),
                  onPressed: () {
                    final currentZoom = _controller.currentZoom;
                    final newZoom = (currentZoom * 1.25).clamp(0.5, 5.0);
                    _controller.setZoom(Offset.zero, newZoom);
                  },
                  tooltip: 'Zoom avant',
                ),
                IconButton(
                  icon: const Icon(Icons.fit_screen, size: 20),
                  onPressed: () {
                    // Réinitialiser le zoom pour ajuster à l'écran
                    _controller.setZoom(Offset.zero, 1.0);
                  },
                  tooltip: 'Ajuster à l\'écran',
                ),
                const SizedBox(width: 16),
                // Navigation
                IconButton(
                  icon: const Icon(Icons.chevron_right, size: 20),
                  onPressed: _currentPage < _totalPages
                      ? () => _controller.goToPage(pageNumber: _currentPage + 1)
                      : null,
                  tooltip: 'Page suivante',
                ),
                IconButton(
                  icon: const Icon(Icons.last_page, size: 20),
                  onPressed: _currentPage < _totalPages
                      ? () => _controller.goToPage(pageNumber: _totalPages)
                      : null,
                  tooltip: 'Dernière page',
                ),
                const SizedBox(width: 16),
                // Refresh
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20),
                  onPressed: _loadPdfPreview,
                  tooltip: 'Rafraîchir',
                ),
              ],
            ),
          ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoading() {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Génération de l\'aperçu...',
            style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Text(
            'Cela peut prendre quelques secondes',
            style: TextStyle(
              fontSize: 12,
              color: scheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: scheme.error.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 16),
            Text(
              'Impossible de charger l\'aperçu',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _loadPdfPreview,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
