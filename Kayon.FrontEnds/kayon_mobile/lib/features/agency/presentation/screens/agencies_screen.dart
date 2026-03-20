import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kayon_mobile/shared/widgets/logo_loader.dart';
import '../providers/agency_providers.dart';
import '../widgets/agency_data_table_view.dart';
import '../widgets/agency_quick_preview.dart';
import '../pages/agency_create_page.dart';

class AgenciesScreen extends ConsumerStatefulWidget {
  const AgenciesScreen({super.key});

  @override
  ConsumerState<AgenciesScreen> createState() => _AgenciesScreenState();
}

class _AgenciesScreenState extends ConsumerState<AgenciesScreen> {
  String? _searchQuery;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final agenciesAsync = ref.watch(agenciesProvider(_searchQuery));
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final selectedAgencyId = ref.watch(selectedAgencyIdProvider);

    return agenciesAsync.when(
      loading: () => const Center(child: LogoLoader()),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: colorScheme.error),
              const SizedBox(height: 16),
              Text(
                'Erreur: $error',
                style: TextStyle(color: colorScheme.onSurface),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(agenciesProvider(_searchQuery)),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      ),
      data: (agencies) {
        final agenciesList = agencies;

        return Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  _buildHeader(context, ref, agenciesList.length),
                  Expanded(
                    child: agenciesList.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.business_outlined,
                                    size: 40,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Aucune agence',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: colorScheme.onSurface,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Essayez une autre recherche ou créez une nouvelle agence.',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : AgencyDataTableView(
                            agencies: agenciesList,
                            selectedAgencyId: selectedAgencyId,
                            onAgencyTap: (agency) {
                              ref
                                  .read(selectedAgencyIdProvider.notifier)
                                  .setAgencyId(agency.id);

                              if (!isDesktop) {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  builder: (_) => DraggableScrollableSheet(
                                    initialChildSize: 0.9,
                                    minChildSize: 0.5,
                                    maxChildSize: 0.95,
                                    expand: false,
                                    builder: (_, controller) =>
                                        AgencyQuickPreview(
                                          agencyId: agency.id,
                                          onClose: () {
                                            Navigator.pop(context);
                                            ref
                                                .read(
                                                  selectedAgencyIdProvider
                                                      .notifier,
                                                )
                                                .clear();
                                          },
                                        ),
                                  ),
                                );
                              }
                            },
                          ),
                  ),
                ],
              ),
            ),
            if (isDesktop && selectedAgencyId != null)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 400,
                child: AgencyQuickPreview(
                  agencyId: selectedAgencyId,
                  onClose: () =>
                      ref.read(selectedAgencyIdProvider.notifier).clear(),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, int count) {
    final hasSearch = (_searchQuery?.isNotEmpty ?? false);
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 12 : 16,
        12,
        isMobile ? 12 : 16,
        8,
      ),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 980;
              final isUltraCompact = constraints.maxWidth < 700;
              final isVeryNarrow = constraints.maxWidth < 420;

              final createButton = FilledButton.icon(
                onPressed: () => _showCreateAgencyDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'Nouvelle agence',
                  style: TextStyle(fontSize: 13),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              );

              final countPill = Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.business_outlined,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$count ${count > 1 ? "agences" : "agence"}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );

              final refreshButton = IconButton(
                onPressed: () => ref.refresh(agenciesProvider(_searchQuery)),
                icon: const Icon(Icons.refresh, size: 20),
                tooltip: 'Rafraîchir',
              );

              final clearSearchButton = IconButton(
                onPressed: hasSearch
                    ? () {
                        _searchController.clear();
                        setState(() => _searchQuery = null);
                      }
                    : null,
                icon: const Icon(Icons.filter_alt_off_outlined, size: 20),
                tooltip: 'Réinitialiser la recherche',
              );

              final actionsRow = Row(
                mainAxisSize: MainAxisSize.min,
                children: [refreshButton, clearSearchButton],
              );

              if (isCompact) {
                if (isUltraCompact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _showCreateAgencyDialog(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Nouvelle agence'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                      const SizedBox(height: 10),
                      isVeryNarrow
                          ? Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [countPill, actionsRow],
                            )
                          : Row(
                              children: [
                                Expanded(child: countPill),
                                const SizedBox(width: 8),
                                actionsRow,
                              ],
                            ),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [createButton, countPill],
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: actionsRow,
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  createButton,
                  const SizedBox(width: 12),
                  countPill,
                  const Spacer(),
                  actionsRow,
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          _buildSearchBar(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    final colorScheme = Theme.of(context).colorScheme;

    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: 'Rechercher par nom ou ville...',
        hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        prefixIcon: Icon(Icons.search, color: colorScheme.onSurfaceVariant),
        suffixIcon: _searchQuery != null
            ? IconButton(
                icon: Icon(Icons.clear, color: colorScheme.onSurfaceVariant),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = null);
                },
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
      ),
      onChanged: (value) {
        setState(() => _searchQuery = value.isEmpty ? null : value);
      },
    );
  }

  void _showCreateAgencyDialog(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AgencyCreatePage(),
        fullscreenDialog: true,
      ),
    );
  }
}
