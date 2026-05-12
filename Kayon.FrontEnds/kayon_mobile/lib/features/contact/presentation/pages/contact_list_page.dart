import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kayon_mobile/shared/widgets/kayon_loading_indicator.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/contact.dart';
import '../providers/contact_providers.dart';
import '../providers/contact_selection_provider.dart';
import '../widgets/contact_data_table_view_new.dart';
import '../widgets/modern_contact_filters_panel.dart';
import '../widgets/contact_quick_preview.dart';
import 'contact_create_page.dart';
import 'contact_edit_page.dart';

final selectedContactIdProvider =
    NotifierProvider<SelectedContactIdNotifier, String?>(
      SelectedContactIdNotifier.new,
    );

class SelectedContactIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setContactId(String? id) {
    state = id;
  }

  void clear() {
    state = null;
  }
}

class ContactListPage extends ConsumerStatefulWidget {
  const ContactListPage({super.key});

  @override
  ConsumerState<ContactListPage> createState() => _ContactListPageState();
}

class _ContactListPageState extends ConsumerState<ContactListPage> {
  final ScrollController _headerScrollController = ScrollController();
  bool _isLoadingMore = false;

  @override
  void dispose() {
    _headerScrollController.dispose();
    super.dispose();
  }

  void _scrollHeaderToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_headerScrollController.hasClients) {
        return;
      }

      _headerScrollController.animateTo(
        _headerScrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final paginationState = ref.watch(contactPaginationProvider);
    final selectedTypeFilters = ref.watch(contactTypeFiltersProvider);
    final selectedContactId = ref.watch(selectedContactIdProvider);
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final headerMaxHeight = constraints.maxHeight * 0.42;

              return Column(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: headerMaxHeight),
                    child: SingleChildScrollView(
                      controller: _headerScrollController,
                      primary: false,
                      child: _buildHeader(
                        context,
                        ref,
                        paginationState.totalCount,
                        selectedTypeFilters,
                      ),
                    ),
                  ),
                  Expanded(
                    child:
                        paginationState.isLoading &&
                            paginationState.contacts.isEmpty
                        ? KayonLoadingIndicator(
                            size: 80,
                            message: l10n.contactsLoadingMessage,
                          )
                        : paginationState.contacts.isEmpty
                        ? const Center(child: Text('Aucun contact'))
                        : _buildContactView(
                            paginationState.contacts,
                            context,
                            ref,
                            paginationState.totalCount,
                            paginationState.currentPage,
                          ),
                  ),
                ],
              );
            },
          ),
        ),
        if (isDesktop && selectedContactId != null)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 400,
            child: ContactQuickPreview(
              contactId: selectedContactId,
              onClose: () =>
                  ref.read(selectedContactIdProvider.notifier).clear(),
            ),
          ),
      ],
    );
  }

  Widget _buildContactView(
    List<Contact> contacts,
    BuildContext context,
    WidgetRef ref,
    int totalCount,
    int currentPage,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification scrollInfo) {
        if (!_isLoadingMore &&
            scrollInfo.metrics.pixels >=
                scrollInfo.metrics.maxScrollExtent * 0.8) {
          _isLoadingMore = true;
          ref
              .read(contactPaginationProvider.notifier)
              .loadNextPage()
              .whenComplete(() => _isLoadingMore = false);
        }
        return false;
      },
      child: ContactDataTableView(
        contacts: contacts,
        totalCount: totalCount,
        isAppend: currentPage > 1,
        onContactTap: (contact) => _showContactPreview(context, ref, contact),
        onEdit: (contact) async {
          final updated = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => ContactEditPage(contact: contact),
            ),
          );
          if (updated == true && mounted) {
            ref.read(contactPaginationProvider.notifier).reset();
          }
        },
        onArchive: (contact) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Archiver: ${contact.fullName}'),
              action: SnackBarAction(label: 'ANNULER', onPressed: () {}),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    WidgetRef ref,
    int contactCount,
    Set<ContactTypeFilter> selectedTypeFilters,
  ) {
    final selectedContacts = ref.watch(contactSelectionProvider);
    final hasSelection = selectedContacts.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < 980;
              final isUltraCompact = constraints.maxWidth < 700;

              final createButton = FilledButton.icon(
                onPressed: () => _showCreateContactDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'Nouveau contact',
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
                      Icons.people_alt_outlined,
                      size: 16,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$contactCount ${contactCount > 1 ? "contacts" : "contact"}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );

              final actionsRow = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: hasSelection
                        ? () => _handlePrint(context)
                        : null,
                    icon: const Icon(Icons.print, size: 20),
                    tooltip: 'Imprimer',
                  ),
                  IconButton(
                    onPressed: hasSelection
                        ? () => _handleExport(context)
                        : null,
                    icon: const Icon(Icons.download, size: 20),
                    tooltip: 'Exporter',
                  ),
                  IconButton(
                    onPressed: hasSelection
                        ? () => _handleShare(context)
                        : null,
                    icon: const Icon(Icons.share, size: 20),
                    tooltip: 'Partager',
                  ),
                ],
              );

              if (isCompact) {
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
                    isUltraCompact
                        ? Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: hasSelection
                                    ? () => _handlePrint(context)
                                    : null,
                                icon: const Icon(Icons.print, size: 20),
                                tooltip: 'Imprimer',
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: hasSelection
                                    ? () => _handleExport(context)
                                    : null,
                                icon: const Icon(Icons.download, size: 20),
                                tooltip: 'Exporter',
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: hasSelection
                                    ? () => _handleShare(context)
                                    : null,
                                icon: const Icon(Icons.share, size: 20),
                                tooltip: 'Partager',
                              ),
                            ],
                          )
                        : SingleChildScrollView(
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
          const SizedBox(height: 16),
          ModernContactFiltersPanel(
            selectedTypes: selectedTypeFilters,
            onExpandedChanged: (isExpanded) {
              if (isExpanded) {
                _scrollHeaderToBottom();
              }
            },
            onSetAll: () =>
                ref.read(contactTypeFiltersProvider.notifier).setAll(),
            onToggleType: (type) => ref
                .read(contactTypeFiltersProvider.notifier)
                .toggleFilter(type),
            onClearAll: () =>
                ref.read(contactTypeFiltersProvider.notifier).clear(),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateContactDialog(BuildContext context) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => const ContactCreatePage(),
        fullscreenDialog: true,
      ),
    );

    if (created == true && mounted) {
      ref.read(contactPaginationProvider.notifier).reset();
    }
  }

  void _handlePrint(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fonctionnalité d\'impression à venir')),
    );
  }

  void _handleExport(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fonctionnalité d\'export à venir')),
    );
  }

  void _handleShare(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fonctionnalité de partage à venir')),
    );
  }

  void _showContactPreview(
    BuildContext context,
    WidgetRef ref,
    Contact contact,
  ) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    if (isDesktop) {
      ref.read(selectedContactIdProvider.notifier).setContactId(contact.id);
      return;
    }

    Navigator.of(context)
        .push<bool>(
          MaterialPageRoute(builder: (_) => ContactEditPage(contact: contact)),
        )
        .then((updated) {
          if (updated == true && mounted) {
            ref.read(contactPaginationProvider.notifier).reset();
          }
        });
  }
}
