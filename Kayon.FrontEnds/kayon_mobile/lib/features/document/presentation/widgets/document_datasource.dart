import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/document_template.dart';

class DocumentDataSource extends DataGridSource {
  DocumentDataSource({
    required List<DocumentTemplate> templates,
    required this.onTemplateSelected,
    required this.selectedTemplateIds,
    required this.onSelectionChanged,
    required this.colorScheme,
  }) {
    _templates = templates;
    _buildDataGridRows();
  }

  List<DocumentTemplate> _templates = [];
  List<DataGridRow> _dataGridRows = [];
  final Function(String)? onTemplateSelected;
  final Set<String> selectedTemplateIds;
  final Function(Set<String>)? onSelectionChanged;
  final ColorScheme colorScheme;
  final dateFormat = DateFormat('dd/MM/yyyy');

  void _buildDataGridRows() {
    _dataGridRows = _templates
        .map<DataGridRow>(
          (template) => DataGridRow(
            cells: [
              DataGridCell<bool>(
                columnName: 'selected',
                value: selectedTemplateIds.contains(template.id),
              ),
              DataGridCell<String>(columnName: 'name', value: template.name),
              DataGridCell<DocumentTemplateCategory>(
                columnName: 'category',
                value: template.category,
              ),
              DataGridCell<String>(columnName: 'type', value: template.type),
              DataGridCell<int>(
                columnName: 'fileSize',
                value: template.fileSize,
              ),
              DataGridCell<int>(columnName: 'version', value: template.version),
              DataGridCell<String>(
                columnName: 'createdAt',
                value: dateFormat.format(template.createdAt),
              ),
              DataGridCell<String>(
                columnName: 'updatedAt',
                value: dateFormat.format(template.updatedAt),
              ),
              DataGridCell<bool>(
                columnName: 'isActive',
                value: template.isActive,
              ),
              DataGridCell<String>(columnName: 'id', value: template.id),
            ],
          ),
        )
        .toList();
  }

  @override
  List<DataGridRow> get rows => _dataGridRows;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    final isSelected = row.getCells()[0].value as bool;
    final index = _dataGridRows.indexOf(row);
    final template = _templates[index];

    return DataGridRowAdapter(
      color: isSelected
          ? colorScheme.primary.withValues(alpha: 0.12)
          : (index % 2 == 0
                ? colorScheme.surface
                : colorScheme.surfaceContainerHighest),
      cells: row.getCells().map<Widget>((cell) {
        if (cell.columnName == 'selected') {
          return Container(
            alignment: Alignment.center,
            child: Checkbox(
              value: cell.value as bool,
              onChanged: (value) {
                _toggleSelection(template.id);
              },
            ),
          );
        }

        if (cell.columnName == 'name') {
          return Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.all(8.0),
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
                    cell.value.toString(),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: colorScheme.onSurface,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }

        if (cell.columnName == 'category') {
          final category = cell.value as DocumentTemplateCategory;
          return Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.all(8.0),
            child: _buildCategoryChip(category),
          );
        }

        if (cell.columnName == 'fileSize') {
          final size = cell.value as int;
          return Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.all(8.0),
            child: Text(
              _formatFileSize(size),
              style: TextStyle(fontSize: 13, color: colorScheme.onSurface),
            ),
          );
        }

        if (cell.columnName == 'isActive') {
          final isActive = cell.value as bool;
          return Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(8.0),
            child: _buildStatusChip(isActive),
          );
        }

        if (cell.columnName == 'id') {
          return Container();
        }

        return Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.all(8.0),
          child: Text(
            cell.value.toString(),
            style: TextStyle(fontSize: 13, color: colorScheme.onSurface),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
    );
  }

  void _toggleSelection(String templateId) {
    final newSelection = Set<String>.from(selectedTemplateIds);
    if (newSelection.contains(templateId)) {
      newSelection.remove(templateId);
    } else {
      newSelection.add(templateId);
    }
    onSelectionChanged?.call(newSelection);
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

  Widget _buildStatusChip(bool isActive) {
    final statusColor = isActive ? Colors.green : colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  Color _getCategoryColor(DocumentTemplateCategory category) {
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

  void updateTemplates(List<DocumentTemplate> templates) {
    _templates = templates;
    _buildDataGridRows();
    notifyListeners();
  }
}
