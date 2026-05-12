import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/document_template.dart';
import '../providers/document_providers.dart';
import '../widgets/template_pdf_preview.dart';
import '../screens/template_edit_screen.dart';
import '../../../../core/theme/app_theme.dart';

class DocumentQuickPreview extends ConsumerStatefulWidget {
  final String templateId;
  final VoidCallback onClose;

  const DocumentQuickPreview({
    super.key,
    required this.templateId,
    required this.onClose,
  });

  @override
  ConsumerState<DocumentQuickPreview> createState() =>
      _DocumentQuickPreviewState();
}

class _DocumentQuickPreviewState extends ConsumerState<DocumentQuickPreview>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final templateAsync = ref.watch(
      documentTemplateDetailProvider(widget.templateId),
    );
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          left: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          // Tabs
          Container(
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(
                bottom: BorderSide(color: scheme.outlineVariant, width: 1),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.deepBlue,
              unselectedLabelColor: scheme.onSurfaceVariant,
              indicatorColor: AppColors.deepBlue,
              tabs: const [
                Tab(icon: Icon(Icons.info_outline, size: 20), text: 'Détails'),
                Tab(
                  icon: Icon(Icons.picture_as_pdf, size: 20),
                  text: 'Aperçu PDF',
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Détails
                templateAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: scheme.error,
                        ),
                        const SizedBox(height: 16),
                        Text('Erreur: $error'),
                      ],
                    ),
                  ),
                  data: (template) {
                    if (template == null) {
                      return const Center(child: Text('Template non trouvé'));
                    }
                    return _buildDetailsTab(context, template);
                  },
                ),
                // Tab 2: Aperçu PDF
                TemplatePdfPreview(templateId: widget.templateId),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
      ),
      child: Row(
        children: [
          Text(
            'Aperçu',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: widget.onClose,
            tooltip: 'Fermer',
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsTab(BuildContext context, DocumentTemplate template) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon and name
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getCategoryColor(
                    template.category,
                  ).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.description,
                  size: 32,
                  color: _getCategoryColor(template.category),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildCategoryChip(template.category),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Description
          if (template.description != null) ...[
            const Text(
              'Description',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              template.description!,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
          ],

          // Info cards
          _buildInfoCard(
            icon: Icons.category_outlined,
            label: 'Type',
            value: template.type,
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            icon: Icons.storage_outlined,
            label: 'Taille',
            value: _formatFileSize(template.fileSize),
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            icon: Icons.numbers,
            label: 'Version',
            value: 'v${template.version}',
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            icon: Icons.calendar_today_outlined,
            label: 'Créé le',
            value: dateFormat.format(template.createdAt),
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            icon: Icons.update_outlined,
            label: 'Modifié le',
            value: dateFormat.format(template.updatedAt),
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            icon: Icons.check_circle_outline,
            label: 'Statut',
            value: template.isActive ? 'Actif' : 'Inactif',
            valueColor: template.isActive
                ? Colors.green
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),

          const SizedBox(height: 24),

          // Actions
          const Text(
            'Actions',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _handleGenerate(context, template),
              icon: const Icon(Icons.play_arrow, size: 20),
              label: const Text('Générer un document'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _handleEdit(context, template),
              icon: const Icon(Icons.edit_outlined, size: 20),
              label: const Text('Modifier'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _handleDownload(context, template),
              icon: const Icon(Icons.download_outlined, size: 20),
              label: const Text('Télécharger le template'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _handleDelete(context, template),
              icon: const Icon(Icons.delete_outline, size: 20),
              label: const Text('Supprimer'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                side: BorderSide(
                  color: Theme.of(
                    context,
                  ).colorScheme.error.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    color: valueColor ?? scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(DocumentTemplateCategory category) {
    final color = _getCategoryColor(category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        category.label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getCategoryColor(DocumentTemplateCategory category) {
    switch (category) {
      case DocumentTemplateCategory.mandats:
        return const Color(0xFF3B82F6);
      case DocumentTemplateCategory.baux:
        return const Color(0xFF10B981);
      case DocumentTemplateCategory.locataireGarant:
        return const Color(0xFFF59E0B);
      case DocumentTemplateCategory.transaction:
        return const Color(0xFF8B5CF6);
      case DocumentTemplateCategory.gestionFinanciere:
        return const Color(0xFFEC4899);
      case DocumentTemplateCategory.conformiteAnnexes:
        return const Color(0xFF06B6D4);
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  void _handleGenerate(BuildContext context, DocumentTemplate template) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Génération de document à venir')),
    );
  }

  void _handleEdit(BuildContext context, DocumentTemplate template) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TemplateEditScreen(template: template),
        fullscreenDialog: true,
      ),
    );
  }

  void _handleDownload(BuildContext context, DocumentTemplate template) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Téléchargement à venir')));
  }

  void _handleDelete(BuildContext context, DocumentTemplate template) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Suppression à venir')));
  }
}
