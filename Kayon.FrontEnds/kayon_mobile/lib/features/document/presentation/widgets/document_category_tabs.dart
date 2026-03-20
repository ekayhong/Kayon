import 'package:flutter/material.dart';
import '../../domain/entities/document_template.dart';

class DocumentCategoryTabs extends StatelessWidget {
  final DocumentTemplateCategory? selectedCategory;
  final Function(DocumentTemplateCategory?) onCategorySelected;

  const DocumentCategoryTabs({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildCategoryChip(
            context,
            label: 'Tous',
            isSelected: selectedCategory == null,
            onTap: () => onCategorySelected(null),
            icon: Icons.all_inclusive,
          ),
          const SizedBox(width: 8),
          ...DocumentTemplateCategory.values.map((category) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _buildCategoryChip(
                context,
                label: category.label,
                isSelected: selectedCategory == category,
                onTap: () => onCategorySelected(category),
                icon: _getCategoryIcon(category),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: scheme.surfaceContainer,
      selectedColor: Theme.of(context).primaryColor,
      checkmarkColor: scheme.onPrimary,
      labelStyle: TextStyle(
        color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        fontSize: 13,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      visualDensity: VisualDensity.compact,
    );
  }

  IconData _getCategoryIcon(DocumentTemplateCategory category) {
    switch (category) {
      case DocumentTemplateCategory.mandats:
        return Icons.assignment;
      case DocumentTemplateCategory.baux:
        return Icons.home_work;
      case DocumentTemplateCategory.locataireGarant:
        return Icons.people;
      case DocumentTemplateCategory.transaction:
        return Icons.swap_horiz;
      case DocumentTemplateCategory.gestionFinanciere:
        return Icons.account_balance;
      case DocumentTemplateCategory.conformiteAnnexes:
        return Icons.verified;
    }
  }
}
