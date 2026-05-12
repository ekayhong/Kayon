import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/entities/property_list_item.dart';
// import supprimé : providers/property_providers.dart
import '../../../shared/widgets/property_card.dart';
import 'widgets/property_skeleton_slivers.dart';

class PropertyGridSliver extends StatelessWidget {
  const PropertyGridSliver({
    super.key,
    required this.properties,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final List<PropertyListItem> properties;
  final void Function(PropertyListItem) onTap;
  final void Function(PropertyListItem) onEdit;
  final void Function(PropertyListItem) onDelete;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 1920
        ? 5
        : (screenWidth > 1280 ? 4 : (screenWidth > 768 ? 3 : 2));

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2, // Ratio plus large pour moins de hauteur
      ),
      delegate: SliverChildBuilderDelegate((context, index) {
        final property = properties[index];
        return PropertyCard(
          key: ValueKey(property.id),
          property: property,
          onTap: () => onTap(property),
          onEdit: () => onEdit(property),
          onDelete: () => onDelete(property),
        );
      }, childCount: properties.length),
    );
  }
}

class PropertyListSliver extends StatelessWidget {
  const PropertyListSliver({
    super.key,
    required this.properties,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final List<PropertyListItem> properties;
  final void Function(PropertyListItem) onTap;
  final void Function(PropertyListItem) onEdit;
  final void Function(PropertyListItem) onDelete;

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final property = properties[index];
        return Padding(
          key: ValueKey(property.id),
          padding: const EdgeInsets.only(bottom: 16),
          child: PropertyListCard(
            property: property,
            onTap: () => onTap(property),
            onEdit: () => onEdit(property),
            onDelete: () => onDelete(property),
          ),
        );
      }, childCount: properties.length),
    );
  }
}

class PropertiesSliverContent extends StatelessWidget {
  const PropertiesSliverContent({
    super.key,
    required this.state,
    required this.gridView,
    required this.scrollController,
    required this.ref,
    required this.openDetail,
    required this.openForm,
    required this.deleteProperty,
  });

  final dynamic state;
  final bool gridView;
  final ScrollController scrollController;
  final WidgetRef ref;
  final void Function(BuildContext, PropertyListItem) openDetail;
  final void Function(BuildContext, PropertyListItem?) openForm;
  final void Function(PropertyListItem) deleteProperty;

  @override
  Widget build(BuildContext context) {
    // Always return a stable SliverPadding and animate inner content changes
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          return _buildInnerSliver(context);
        },
      ),
    );
  }

  Widget _buildInnerSliver(BuildContext context) {
    // Skeleton state
    if (!state.isPaging && state.isLoading) {
      return KeyedSubtree(
        key: const ValueKey('skeleton'),
        child: gridView
            ? const PropertyGridSkeletonSliver()
            : const PropertyListSkeletonSliver(),
      );
    }

    // Error state (empty)
    if (state.error != null && (state.properties?.isEmpty ?? true)) {
      return KeyedSubtree(
        key: const ValueKey('error'),
        child: SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 48.0),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Erreur de chargement',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      state.error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Empty state
    if (state.properties?.isEmpty ?? true) {
      return const KeyedSubtree(
        key: ValueKey('empty'),
        child: SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 48.0),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.home_work_outlined, size: 64),
                  SizedBox(height: 16),
                  // Text('Aucune propriété trouvée'),
                  SizedBox(height: 8),
                  Text('Essayez de modifier vos filtres'),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Data state
    return KeyedSubtree(
      key: const ValueKey('data'),
      child: gridView
          ? PropertyGridSliver(
              properties: state.properties,
              onTap: (property) => openDetail(context, property),
              onEdit: (property) => openForm(context, property),
              onDelete: (property) => deleteProperty(property),
            )
          : PropertyListSliver(
              properties: state.properties,
              onTap: (property) => openDetail(context, property),
              onEdit: (property) => openForm(context, property),
              onDelete: (property) => deleteProperty(property),
            ),
    );
  }
}
