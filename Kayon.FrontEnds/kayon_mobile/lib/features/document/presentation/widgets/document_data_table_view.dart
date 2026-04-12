import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/document_template.dart';
import '../providers/document_providers.dart';
import '../screens/template_edit_screen.dart';
import 'document_card.dart';

class DocumentDataTableView extends ConsumerStatefulWidget {
  final List<DocumentTemplate> templates;
  final Function(String) onTemplateSelected;

  const DocumentDataTableView({
    super.key,
    required this.templates,
    required this.onTemplateSelected,
  });

  @override
  ConsumerState<DocumentDataTableView> createState() =>
      _DocumentDataTableViewState();
}

class _DocumentDataTableViewState extends ConsumerState<DocumentDataTableView> {
  final dateFormat = DateFormat('dd/MM/yyyy');
  late DocumentDataGridSource dataGridSource;
  final ScrollController _horizontalScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    dataGridSource = DocumentDataGridSource(
      templates: widget.templates,
      dateFormat: dateFormat,
      onTemplateSelected: widget.onTemplateSelected,
      context: context,
      ref: ref,
      onEdit: _handleEdit,
      onDelete: _handleDelete,
    );
  }

  @override
  void didUpdateWidget(DocumentDataTableView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.templates != widget.templates) {
      dataGridSource = DocumentDataGridSource(
        templates: widget.templates,
        dateFormat: dateFormat,
        onTemplateSelected: widget.onTemplateSelected,
        context: context,
        ref: ref,
        onEdit: _handleEdit,
        onDelete: _handleDelete,
      );
    }
  }

  void _scrollHorizontallyForward() {
    if (!_horizontalScrollController.hasClients) {
      return;
    }

    final position = _horizontalScrollController.position;
    final step = (position.viewportDimension * 0.8).clamp(240.0, 420.0);
    final targetOffset = (position.pixels + step).clamp(
      0.0,
      position.maxScrollExtent,
    );

    _horizontalScrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  void _scrollHorizontallyBackward() {
    if (!_horizontalScrollController.hasClients) {
      return;
    }

    final position = _horizontalScrollController.position;
    final step = (position.viewportDimension * 0.8).clamp(240.0, 420.0);
    final targetOffset = (position.pixels - step).clamp(
      0.0,
      position.maxScrollExtent,
    );

    _horizontalScrollController.animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;
    final colorScheme = Theme.of(context).colorScheme;

    if (isMobile) {
      return _buildMobileList(context);
    }

    final totalColumnsWidth =
        _buildColumns().fold<double>(0, (sum, c) => sum + c.width) + 16;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Listener(
        onPointerSignal: (pointerSignal) {
          if (pointerSignal is PointerScrollEvent) {
            final dx = pointerSignal.scrollDelta.dx;
            final dy = pointerSignal.scrollDelta.dy;
            final isShiftPressed =
                HardwareKeyboard.instance.logicalKeysPressed.contains(
                  LogicalKeyboardKey.shiftLeft,
                ) ||
                HardwareKeyboard.instance.logicalKeysPressed.contains(
                  LogicalKeyboardKey.shiftRight,
                );

            final canScrollHorizontally =
                _horizontalScrollController.hasClients &&
                _horizontalScrollController.position.maxScrollExtent > 0;
            final shouldUseHorizontal =
                canScrollHorizontally && (dx.abs() > 0.1 || isShiftPressed);

            if (!shouldUseHorizontal) {
              return;
            }

            final horizontalDelta = dx.abs() > 0.1 ? dx : dy;
            final adjustedHorizontalDelta = horizontalDelta * 0.5;
            final targetOffset =
                (_horizontalScrollController.offset + adjustedHorizontalDelta)
                    .clamp(
                      0.0,
                      _horizontalScrollController.position.maxScrollExtent,
                    );

            _horizontalScrollController.animateTo(
              targetOffset,
              duration: const Duration(milliseconds: 100),
              curve: Curves.easeOutCubic,
            );
          }
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final hasHorizontalOverflow =
                totalColumnsWidth > constraints.maxWidth;
            final horizontalOffset = _horizontalScrollController.hasClients
                ? _horizontalScrollController.offset
                : 0.0;
            final maxHorizontalOffset = _horizontalScrollController.hasClients
                ? _horizontalScrollController.position.maxScrollExtent
                : 0.0;
            final showLeftScrollHint =
                hasHorizontalOverflow && horizontalOffset > 8;
            final showRightScrollHint =
                hasHorizontalOverflow &&
                horizontalOffset < maxHorizontalOffset - 8;

            final table = SizedBox(
              width: hasHorizontalOverflow
                  ? totalColumnsWidth
                  : constraints.maxWidth,
              child: SfDataGrid(
                source: dataGridSource,
                columnWidthMode: ColumnWidthMode.none,
                columns: _buildColumns(),
                rowHeight: 48,
                headerRowHeight: 48,
                onCellTap: (DataGridCellTapDetails details) {
                  if (details.rowColumnIndex.rowIndex > 0) {
                    final templateId = widget
                        .templates[details.rowColumnIndex.rowIndex - 1]
                        .id;
                    widget.onTemplateSelected(templateId);
                  }
                },
                gridLinesVisibility: GridLinesVisibility.horizontal,
                headerGridLinesVisibility: GridLinesVisibility.horizontal,
                selectionMode: SelectionMode.single,
              ),
            );

            if (!hasHorizontalOverflow) {
              return table;
            }

            return Stack(
              children: [
                SingleChildScrollView(
                  controller: _horizontalScrollController,
                  scrollDirection: Axis.horizontal,
                  child: table,
                ),
                if (showLeftScrollHint)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _scrollHorizontallyBackward,
                        child: Container(
                          width: 34,
                          height: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Theme.of(
                                  context,
                                ).colorScheme.surface.withValues(alpha: 0.92),
                                Theme.of(
                                  context,
                                ).colorScheme.surface.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.chevron_left_rounded,
                              size: 18,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant
                                  .withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (showRightScrollHint)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _scrollHorizontallyForward,
                        child: Container(
                          width: 34,
                          height: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Theme.of(
                                  context,
                                ).colorScheme.surface.withValues(alpha: 0.0),
                                Theme.of(
                                  context,
                                ).colorScheme.surface.withValues(alpha: 0.92),
                              ],
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant
                                  .withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    super.dispose();
  }

  Widget _buildMobileList(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      itemCount: widget.templates.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final template = widget.templates[index];

        return Column(
          children: [
            DocumentCard(
              template: template,
              onTap: () => widget.onTemplateSelected(template.id),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _handleEdit(template.id),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Modifier'),
                ),
                const SizedBox(width: 6),
                TextButton.icon(
                  onPressed: () => _handleDelete(template.id),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Supprimer'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  List<GridColumn> _buildColumns() {
    return [
      GridColumn(
        columnName: 'name',
        label: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.centerLeft,
          child: const Text(
            'Nom',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        width: 200,
      ),
      GridColumn(
        columnName: 'category',
        label: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.centerLeft,
          child: const Text(
            'Catégorie',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        width: 150,
      ),
      GridColumn(
        columnName: 'type',
        label: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.centerLeft,
          child: const Text(
            'Type',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        width: 120,
      ),
      GridColumn(
        columnName: 'fileSize',
        label: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.centerLeft,
          child: const Text(
            'Taille',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        width: 100,
      ),
      GridColumn(
        columnName: 'version',
        label: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.centerLeft,
          child: const Text(
            'Version',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        width: 80,
      ),
      GridColumn(
        columnName: 'createdAt',
        label: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.centerLeft,
          child: const Text(
            'Créé le',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        width: 120,
      ),
      GridColumn(
        columnName: 'updatedAt',
        label: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.centerLeft,
          child: const Text(
            'Modifié le',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        width: 120,
      ),
      GridColumn(
        columnName: 'isActive',
        label: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.centerLeft,
          child: const Text(
            'Statut',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        width: 100,
      ),
      GridColumn(
        columnName: 'actions',
        label: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          child: const Text(
            'Actions',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        width: 120,
      ),
    ];
  }

  void _handleEdit(String templateId) {
    final template = widget.templates.firstWhere((t) => t.id == templateId);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TemplateEditScreen(template: template),
        fullscreenDialog: true,
      ),
    );
  }

  Future<void> _handleDelete(String templateId) async {
    final template = widget.templates.firstWhere((t) => t.id == templateId);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Voulez-vous vraiment supprimer le template "${template.name}" ?\n\nCette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        // Appel du use case de suppression
        final deleteUseCase = ref.read(deleteDocumentTemplateUseCaseProvider);
        await deleteUseCase(templateId);

        // Rafraîchir la liste des templates
        ref.invalidate(documentTemplatesProvider);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Template "${template.name}" supprimé avec succès'),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur lors de la suppression: $e'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  }
}

class DocumentDataGridSource extends DataGridSource {
  final List<DocumentTemplate> templates;
  final DateFormat dateFormat;
  final Function(String) onTemplateSelected;
  final BuildContext context;
  final WidgetRef ref;
  final Function(String) onEdit;
  final Function(String) onDelete;
  late List<DataGridRow> dataGridRows;

  DocumentDataGridSource({
    required this.templates,
    required this.dateFormat,
    required this.onTemplateSelected,
    required this.context,
    required this.ref,
    required this.onEdit,
    required this.onDelete,
  }) {
    _buildDataGridRows();
  }

  void _buildDataGridRows() {
    dataGridRows = templates.map((template) {
      return DataGridRow(
        cells: [
          DataGridCell<DocumentTemplate>(columnName: 'name', value: template),
          DataGridCell<DocumentTemplateCategory>(
            columnName: 'category',
            value: template.category,
          ),
          DataGridCell<String>(columnName: 'type', value: template.type),
          DataGridCell<int>(columnName: 'fileSize', value: template.fileSize),
          DataGridCell<int>(columnName: 'version', value: template.version),
          DataGridCell<String>(
            columnName: 'createdAt',
            value: dateFormat.format(template.createdAt),
          ),
          DataGridCell<String>(
            columnName: 'updatedAt',
            value: dateFormat.format(template.updatedAt),
          ),
          DataGridCell<bool>(columnName: 'isActive', value: template.isActive),
          DataGridCell<String>(columnName: 'actions', value: template.id),
        ],
      );
    }).toList();
  }

  @override
  List<DataGridRow> get rows => dataGridRows;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    final colorScheme = Theme.of(context).colorScheme;

    return DataGridRowAdapter(
      cells: row.getCells().map<Widget>((dataGridCell) {
        final columnName = dataGridCell.columnName;
        final value = dataGridCell.value;

        switch (columnName) {
          case 'name':
            final template = value as DocumentTemplate;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Icon(
                    Icons.description,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      template.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );

          case 'category':
            final category = value as DocumentTemplateCategory;
            return _buildCategoryChip(category, context);

          case 'type':
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.centerLeft,
              child: Text(
                value as String,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            );

          case 'fileSize':
            final size = value as int;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.centerLeft,
              child: Text(
                _formatFileSize(size),
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            );

          case 'version':
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.centerLeft,
              child: Text(
                value.toString(),
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            );

          case 'createdAt':
          case 'updatedAt':
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.centerLeft,
              child: Text(
                value as String,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            );

          case 'isActive':
            final isActive = value as bool;
            return _buildStatusChip(isActive, context);

          case 'actions':
            final templateId = value as String;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    onPressed: () => onEdit(templateId),
                    tooltip: 'Modifier',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    onPressed: () => onDelete(templateId),
                    tooltip: 'Supprimer',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            );

          default:
            return Container();
        }
      }).toList(),
    );
  }

  static Widget _buildCategoryChip(
    DocumentTemplateCategory category,
    BuildContext context,
  ) {
    final color = _getCategoryColor(category);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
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
      ),
    );
  }

  static Widget _buildStatusChip(bool isActive, BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final statusColor = isActive ? Colors.green : scheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: statusColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: statusColor.withValues(alpha: 0.3)),
        ),
        child: Text(
          isActive ? 'Actif' : 'Inactif',
          style: TextStyle(
            color: statusColor,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  static Color _getCategoryColor(DocumentTemplateCategory category) {
    switch (category) {
      case DocumentTemplateCategory.mandats:
        return const Color(0xFF3B82F6); // Blue
      case DocumentTemplateCategory.baux:
        return const Color(0xFF10B981); // Green
      case DocumentTemplateCategory.locataireGarant:
        return const Color(0xFFF59E0B); // Orange
      case DocumentTemplateCategory.transaction:
        return const Color(0xFF8B5CF6); // Purple
      case DocumentTemplateCategory.gestionFinanciere:
        return const Color(0xFFEC4899); // Pink
      case DocumentTemplateCategory.conformiteAnnexes:
        return const Color(0xFF06B6D4); // Cyan
    }
  }

  static String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
