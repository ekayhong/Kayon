import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/document_template.dart';
import '../../../agency/presentation/providers/agency_context_provider.dart';
import '../providers/document_providers.dart';
import '../widgets/document_category_tabs.dart';
import '../widgets/document_data_table_view.dart';
import '../widgets/document_quick_preview.dart';
import '../widgets/document_card_skeleton.dart';
import 'template_create_screen.dart';

class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedTemplateId = ref.watch(selectedTemplateIdProvider);
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final filteredTemplatesAsync = ref.watch(filteredDocumentTemplatesProvider);

    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              _buildHeader(context, ref),
              const SizedBox(height: 16),
              // Category tabs
              DocumentCategoryTabs(
                selectedCategory: selectedCategory,
                onCategorySelected: (category) {
                  ref
                      .read(selectedCategoryProvider.notifier)
                      .setCategory(category);
                },
              ),
              const SizedBox(height: 16),
              // Content
              Expanded(
                child: filteredTemplatesAsync.when(
                  loading: () => _buildLoadingSkeleton(context),
                  error: (error, stack) => Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: colorScheme.error,
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            'Erreur: $error',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colorScheme.onSurface),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () =>
                              ref.invalidate(documentTemplatesProvider),
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                  data: (templates) {
                    if (templates.isEmpty) {
                      return _buildEmptyState(context, selectedCategory);
                    }
                    return _buildTemplatesList(
                      context,
                      ref,
                      templates,
                      isDesktop,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        // QuickPreview panel
        if (isDesktop && selectedTemplateId != null)
          SizedBox(
            width: 400,
            child: DocumentQuickPreview(
              key: ValueKey('preview_$selectedTemplateId'),
              templateId: selectedTemplateId,
              onClose: () {
                ref.invalidate(selectedTemplateIdProvider);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 12 : 16,
        12,
        isMobile ? 12 : 16,
        8,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 520;

          final createButton = FilledButton.icon(
            onPressed: () => _showUploadDialog(context, ref),
            icon: const Icon(Icons.upload_file, size: 20),
            label: const Text('Nouveau template'),
          );

          final refreshButton = IconButton(
            tooltip: 'Rafraîchir',
            onPressed: () => ref.invalidate(documentTemplatesProvider),
            icon: const Icon(Icons.refresh),
          );

          if (isNarrow) {
            return Row(
              children: [
                Expanded(child: createButton),
                const SizedBox(width: 8),
                refreshButton,
              ],
            );
          }

          return Row(children: [createButton, const Spacer(), refreshButton]);
        },
      ),
    );
  }

  Widget _buildTemplatesList(
    BuildContext context,
    WidgetRef ref,
    List<DocumentTemplate> templates,
    bool isDesktop,
  ) {
    return DocumentDataTableView(
      templates: templates,
      onTemplateSelected: (templateId) {
        if (isDesktop) {
          ref
              .read(selectedTemplateIdProvider.notifier)
              .setTemplateId(templateId);
        } else {
          _showMobilePreview(context, templateId);
        }
      },
    );
  }

  Widget _buildLoadingSkeleton(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (context, index) => const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: DocumentCardSkeleton(),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    DocumentTemplateCategory? category,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.description_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            category == null
                ? 'Aucun template disponible'
                : 'Aucun template dans cette catégorie',
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Créez votre premier template pour commencer',
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  void _showUploadDialog(BuildContext context, WidgetRef ref) {
    final currentAgencyId = ref.read(currentAgencyProvider);
    if (currentAgencyId == null || currentAgencyId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Aucune agence sélectionnée. Veuillez sélectionner une agence avant de créer un document.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const TemplateCreateScreen(),
        fullscreenDialog: true,
      ),
    );
  }

  void _showMobilePreview(BuildContext context, String templateId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: DocumentQuickPreview(
            templateId: templateId,
            onClose: () => Navigator.pop(context),
          ),
        ),
      ),
    );
  }
}
