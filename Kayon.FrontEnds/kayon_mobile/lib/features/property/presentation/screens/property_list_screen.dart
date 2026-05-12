import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kayon_mobile/features/property/domain/entities/property.dart';
import 'package:kayon_mobile/features/property/presentation/providers/property_providers.dart';
import 'package:kayon_mobile/features/agency/presentation/providers/agency_context_provider.dart';
import 'package:kayon_mobile/core/pagination/pagination_models.dart';
import 'package:kayon_mobile/shared/widgets/logo_loader.dart';
import '../widgets/property_data_table_view.dart';
import '../property_detail_screen.dart';

/// Écran de liste de propriétés avec pagination infinie
/// Remplace le ListView traditionnel par InfiniteScrollList
/// Charge progressivement les propriétés au scroll
class PropertyListScreen extends ConsumerStatefulWidget {
  final String? title;
  final bool showFilters;
  final Map<String, dynamic> baseFilters;

  const PropertyListScreen({
    super.key,
    this.title,
    this.showFilters = true,
    this.baseFilters = const {},
  });

  @override
  ConsumerState<PropertyListScreen> createState() => _PropertyListScreenState();
}

class _PropertyListScreenState extends ConsumerState<PropertyListScreen> {
  String? _lastAgencyId;

  @override
  void initState() {
    super.initState();
    // Charger la première page au montage de l'écran
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFirstPage();
    });
  }

  /// Charge la première page des propriétés
  void _loadFirstPage() {
    final currentAgencyId = ref.read(currentAgencyProvider);
    final filters = <String, dynamic>{...widget.baseFilters};
    if (currentAgencyId != null && currentAgencyId.isNotEmpty) {
      filters['agencyId'] = currentAgencyId;
    }
    ref
        .read(propertyPaginationProvider.notifier)
        .loadFirstPage(filters: filters);
  }

  @override
  Widget build(BuildContext context) {
    final currentAgencyId = ref.watch(currentAgencyProvider);
    if (_lastAgencyId != currentAgencyId) {
      _lastAgencyId = currentAgencyId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadFirstPage();
        }
      });
    }
    final paginatedState = ref.watch(propertyPaginationProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? 'Propriétés'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadFirstPage,
          ),
        ],
      ),
      body: _buildBody(paginatedState),
    );
  }

  Widget _buildBody(PaginatedState<Property> state) {
    if (state.isLoading && state.items.isEmpty) {
      return const Center(child: LogoLoader());
    }

    if (state.error != null && state.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Erreur: ${state.error}'),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadFirstPage,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (state.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.home_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text('Aucune propriété trouvée'),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadFirstPage,
              icon: const Icon(Icons.refresh),
              label: const Text('Recharger'),
            ),
          ],
        ),
      );
    }

    final listItems = state.items.map((p) => p.toListItem()).toList();
    return PropertyDataTableView(
      properties: listItems,
      onPropertyTap: (property) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PropertyDetailScreen(propertyId: property.id),
        ),
      ),
      onSocial: (property) => Navigator.of(context).pushNamed(
        '/social/multidiffusion',
        arguments: {
          'propertyId': property.id,
          'propertyReference': property.displayReference,
        },
      ),
      onEdit: (property) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PropertyDetailScreen(propertyId: property.id),
        ),
      ),
      onArchive: (property) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Archiver: ${property.title}'),
            action: SnackBarAction(label: 'ANNULER', onPressed: () {}),
          ),
        );
      },
    );
  }
}

/// Variante avec filtre de transaction type
class SalePropertiesScreen extends ConsumerStatefulWidget {
  const SalePropertiesScreen({super.key});

  @override
  ConsumerState<SalePropertiesScreen> createState() =>
      _SalePropertiesScreenState();
}

class _SalePropertiesScreenState extends ConsumerState<SalePropertiesScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return const PropertyListScreen(
      title: 'Propriétés à Vendre',
      showFilters: true,
      baseFilters: {'transactionType': 'sale'},
    );
  }
}

/// Variante avec filtre rental
class RentalPropertiesScreen extends ConsumerStatefulWidget {
  const RentalPropertiesScreen({super.key});

  @override
  ConsumerState<RentalPropertiesScreen> createState() =>
      _RentalPropertiesScreenState();
}

class _RentalPropertiesScreenState
    extends ConsumerState<RentalPropertiesScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return const PropertyListScreen(
      title: 'Propriétés à Louer',
      showFilters: true,
      baseFilters: {'transactionType': 'rental'},
    );
  }
}
