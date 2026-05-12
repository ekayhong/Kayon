import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get_it/get_it.dart';
import '../preferences/app_preferences.dart';

import '../responsive/breakpoints.dart';
import '../theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_nav_items.dart';
import '../../l10n/app_localizations.dart';
import 'app_sidebar.dart';
import 'app_shell_scope.dart';
import 'app_top_bar.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/login/presentation/screens/login_screen.dart';
import '../../features/login/presentation/providers/auth_notifier.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/property/presentation/all_properties_screen.dart';
import '../../features/setting/presentation/settings_screen.dart';
import '../../features/transaction/presentation/transactions_screen.dart';
import '../../features/contact/presentation/pages/contact_list_page.dart';
import '../../features/agency/presentation/screens/agencies_screen.dart';
import '../../features/agency/presentation/providers/agency_context_provider.dart';
import '../../features/agency/presentation/providers/agency_providers.dart';
import '../../features/agency/presentation/widgets/agency_switcher_menu.dart';
import '../../features/agency/domain/entities/address.dart';
import '../../features/dashboard/presentation/providers/dashboard_providers.dart';
import '../../features/property/presentation/providers/property_providers.dart';
import '../../features/contact/presentation/providers/contact_providers.dart';
import '../../features/document/presentation/screens/documents_screen.dart';
import '../../features/document/presentation/providers/document_providers.dart';
import '../../features/transaction/presentation/providers/transaction_providers.dart';
import '../../features/notification/presentation/notifiers/notification_notifier.dart';
import '../../features/notification/presentation/screens/notifications_center_screen.dart';
import '../../features/social_media/presentation/screens/social_calendar_screen.dart';
import '../../features/social_media/presentation/screens/social_multidiffusion_screen.dart';
import '../../features/social_media/presentation/screens/social_post_editor_screen.dart';
// import '../../shared/utils/value.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _selectedIndex = 0;
  bool _isSettingsOpen = false;
  bool _sidebarRight = false;
  bool _sidebarCollapsed = false;
  bool _bottomHighlightEnabled = true;
  final AppShellController _shellController = AppShellController();
  late final List<GlobalKey<NavigatorState>> _navigatorKeys;
  final Set<int> _builtTabIndices = <int>{};

  void _openSettings() {
    final navigator = _navigatorKeys[_selectedIndex].currentState;
    final isMobile = Breakpoints.isMobile(context);
    final l10n = AppLocalizations.of(context)!;
    final notificationNotifier = GetIt.instance<NotificationNotifier>();

    _shellController.setTopBar(
      ListenableBuilder(
        listenable: notificationNotifier,
        builder: (context, _) {
          return AppTopBar(
            title: l10n.settingsTitle,
            isDesktop: Breakpoints.isDesktop(context),
            showTitleOnMobile: false,
            notificationCount: notificationNotifier.unreadCount,
            onNotifications: _openNotifications,
            onProfile: _openProfile,
            onSettings: _openSettings,
            onLogout: _logout,
          );
        },
      ),
    );

    setState(() {
      _isSettingsOpen = true;
      if (isMobile) {
        _bottomHighlightEnabled = false;
      }
    });

    navigator
        ?.push(
          MaterialPageRoute(
            builder: (_) => SettingsScreen(
              sidebarRight: _sidebarRight,
              onSidebarRightChanged: _setSidebarRight,
            ),
          ),
        )
        .then((_) {
          _shellController.clearTopBar();

          if (mounted) {
            setState(() => _isSettingsOpen = false);
          }

          if (!mounted || !isMobile) {
            return;
          }
          setState(() => _bottomHighlightEnabled = true);
        });
  }

  void _openProfile() {
    final navigator = _navigatorKeys[_selectedIndex].currentState;
    final isMobile = Breakpoints.isMobile(context);
    final notificationNotifier = GetIt.instance<NotificationNotifier>();

    _shellController.setTopBar(
      ListenableBuilder(
        listenable: notificationNotifier,
        builder: (context, _) {
          return AppTopBar(
            title: 'Profil',
            isDesktop: Breakpoints.isDesktop(context),
            showTitleOnMobile: true,
            notificationCount: notificationNotifier.unreadCount,
            onNotifications: _openNotifications,
            onProfile: _openProfile,
            onSettings: _openSettings,
            onLogout: _logout,
          );
        },
      ),
    );

    if (isMobile) {
      setState(() => _bottomHighlightEnabled = false);
    }

    navigator
        ?.push(MaterialPageRoute(builder: (_) => const ProfileScreen()))
        .then((_) {
          _shellController.clearTopBar();

          if (!mounted) return;

          if (isMobile) {
            setState(() => _bottomHighlightEnabled = true);
          }
        });
  }

  void _logout() async {
    _resetUserScopedState();
    await ref.read(authNotifierProvider.notifier).logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _openNotifications() {
    final navigator = _navigatorKeys[_selectedIndex].currentState;
    final isMobile = Breakpoints.isMobile(context);
    final notificationNotifier = GetIt.instance<NotificationNotifier>();

    _shellController.setTopBar(
      ListenableBuilder(
        listenable: notificationNotifier,
        builder: (context, _) {
          return AppTopBar(
            title: 'Notifications',
            isDesktop: Breakpoints.isDesktop(context),
            showTitleOnMobile: true,
            notificationCount: notificationNotifier.unreadCount,
            onNotifications: _openNotifications,
            onProfile: _openProfile,
            onSettings: _openSettings,
            onLogout: _logout,
          );
        },
      ),
    );

    if (isMobile) {
      setState(() => _bottomHighlightEnabled = false);
    }

    navigator
        ?.push(
          MaterialPageRoute(
            builder: (_) => const NotificationsCenterScreen(showAppBar: false),
          ),
        )
        .then((_) {
          _shellController.clearTopBar();

          if (!mounted || !isMobile) {
            return;
          }

          setState(() => _bottomHighlightEnabled = true);
        });
  }

  @override
  void initState() {
    super.initState();
    _navigatorKeys = List.generate(
      appNavItems.length,
      (_) => GlobalKey<NavigatorState>(),
    );
    _shellController.bindNavigateToIndex(_navigateToIndex);
    _selectedIndex = widget.initialIndex < appNavItems.length
        ? widget.initialIndex
        : 0;
    _builtTabIndices.add(_selectedIndex);
    _loadSidebarPreference();
  }

  void _navigateToIndex(int index) {
    if (index < 0 || index >= appNavItems.length) {
      return;
    }

    _shellController.clearTopBar();
    _builtTabIndices.add(index);

    final navigator = _navigatorKeys[index].currentState;
    navigator?.popUntil((route) => route.isFirst);

    _refreshDataForIndex(index);

    if (!mounted) {
      return;
    }

    setState(() {
      _selectedIndex = index;
      _isSettingsOpen = false;
      _bottomHighlightEnabled = true;
    });
  }

  Future<void> _loadSidebarPreference() async {
    final saved = await AppPreferences.getSidebarRight();
    if (!mounted) {
      return;
    }

    setState(() => _sidebarRight = saved);
  }

  // Notification loading is handled by NotificationDrawer/provider

  void _setSidebarRight(bool value) {
    if (!mounted) {
      return;
    }

    setState(() => _sidebarRight = value);
    AppPreferences.setSidebarRight(value);
  }

  void _refreshAgencyScopedData() {
    // Property lists (non paginees)
    ref.invalidate(allPropertiesProvider);
    ref.invalidate(salePropertiesProvider);
    ref.invalidate(rentalPropertiesProvider);
    ref.invalidate(saleAndLifeAnnuityPropertiesProvider);

    // Property paginations
    ref.invalidate(propertyPaginationProvider);
    ref.invalidate(salePaginationProvider);
    ref.invalidate(rentalPaginationProvider);

    // Contacts
    ref.invalidate(contactsProvider);
  }

  void _resetUserScopedState() {
    // Agence context and listing
    ref.invalidate(userAgenciesProvider);
    ref.invalidate(currentAgencyProvider);
    ref.invalidate(agenciesProvider);
    ref.invalidate(selectedAgencyIdProvider);

    // Dashboard
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(propertyLocationsProvider);

    // Property lists and paginations
    ref.invalidate(allPropertiesProvider);
    ref.invalidate(salePropertiesProvider);
    ref.invalidate(rentalPropertiesProvider);
    ref.invalidate(saleAndLifeAnnuityPropertiesProvider);
    ref.invalidate(propertyPaginationProvider);
    ref.invalidate(allPropertiesPaginationProvider);
    ref.invalidate(salePaginationProvider);
    ref.invalidate(rentalPaginationProvider);
    ref.invalidate(propertyDetailProvider);

    // Contacts
    ref.invalidate(contactsProvider);
    ref.invalidate(contactPaginationProvider);
    ref.invalidate(contactTypeFiltersProvider);
    ref.invalidate(contactDetailProvider);

    // Transactions
    ref.invalidate(transactionsProvider);
    ref.invalidate(transactionDetailProvider);

    // Documents
    ref.invalidate(documentTemplatesProvider);
    ref.invalidate(documentTemplateDetailProvider);
    ref.invalidate(selectedTemplateIdProvider);
    ref.invalidate(selectedCategoryProvider);
    ref.invalidate(documentSelectionProvider);
  }

  /// Rafraîchit les données selon l'onglet sélectionné
  void _refreshDataForIndex(int index) {
    // Index 0 = Dashboard
    // Index 1 = Biens (Properties)
    // Index 2 = Contacts
    // Index 3 = Transactions
    // Index 4 = Agence
    // Index 5 = Documents

    switch (index) {
      case 1: // Biens
        _refreshAgencyScopedData();
        break;
      case 2: // Contacts
        ref.invalidate(contactsProvider);
        break;
      case 5: // Documents
        // Invalider le provider de documents
        ref.invalidate(documentTemplatesProvider);
        break;
      // Ajouter d'autres cas si nécessaire
      default:
        break;
    }
  }

  @override
  void dispose() {
    _shellController.clearNavigateToIndexHandler();
    _shellController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Breakpoints.isMobile(context);
    final isDesktop = Breakpoints.isDesktop(context);
    final l10n = AppLocalizations.of(context)!;
    final agenciesAsync = ref.watch(userAgenciesProvider);
    final currentAgencyId = ref.watch(currentAgencyProvider);

    // Guard against out-of-range index
    final safeIndex =
        (_selectedIndex >= 0 && _selectedIndex < appNavItems.length)
        ? _selectedIndex
        : 0;

    final rail = SizedBox(
      height: double.infinity,
      child: AppSidebar(
        items: appNavItems,
        selectedIndex: _isSettingsOpen ? -1 : safeIndex,
        isDesktop: isDesktop,
        isCollapsed: _sidebarCollapsed,
        isRight: _sidebarRight,
        onToggleCollapse: isDesktop
            ? () => setState(() => _sidebarCollapsed = !_sidebarCollapsed)
            : null,
        onDestinationSelected: (index) {
          _navigateToIndex(index);
        },
      ),
    );
    final items = _buildNavItems();
    final body = isMobile
        ? IndexedStack(
            index: safeIndex,
            children: List.generate(items.length, (index) {
              if (!_builtTabIndices.contains(index)) {
                return const SizedBox.shrink();
              }

              return _buildTabNavigator(
                index: index,
                child: SafeArea(top: false, child: items[index].screen),
              );
            }),
          )
        : Expanded(
            child: IndexedStack(
              index: safeIndex,
              children: List.generate(items.length, (index) {
                if (!_builtTabIndices.contains(index)) {
                  return const SizedBox.shrink();
                }

                return _buildTabNavigator(
                  index: index,
                  child: items[index].screen,
                );
              }),
            ),
          );
    // Get unread notification count from NotificationNotifier
    final notificationNotifier = GetIt.instance<NotificationNotifier>();

    final topBar = ListenableBuilder(
      listenable: notificationNotifier,
      builder: (context, _) {
        return AppTopBar(
          title: _navLabelForKey(l10n, items[safeIndex].navItem.key),
          isDesktop: isDesktop,
          notificationCount: notificationNotifier.unreadCount,
          onNotifications: _openNotifications,
          onProfile: _openProfile,
          onSettings: _openSettings,
          onLogout: _logout,
        );
      },
    );
    final contentTopBar = ValueListenableBuilder<Widget?>(
      valueListenable: _shellController.topBarOverride,
      builder: (context, override, _) => override ?? topBar,
    );

    final Widget? mobileFab = (isMobile && !kIsWeb)
        ? agenciesAsync.maybeWhen(
            data: (agencies) {
              if (agencies.length <= 1) return null;
              final selectedAgency = currentAgencyId != null
                  ? agencies.cast<Agency?>().firstWhere(
                      (a) => a?.id == currentAgencyId,
                      orElse: () => null,
                    )
                  : null;

              return FloatingActionButton(
                onPressed: () => AgencySwitcherMenu.show(
                  context: context,
                  ref: ref,
                  agencies: agencies,
                  selectedAgency: selectedAgency,
                  isMobile: true,
                ),
                backgroundColor: selectedAgency != null
                    ? _parseColor(selectedAgency.brandColor)
                    : AppColors.deepBlue,
                elevation: 4,
                child: const Icon(
                  Icons.business,
                  color: Colors.white,
                  size: 24,
                ),
              );
            },
            orElse: () => null,
          )
        : null;

    return Scaffold(
      appBar: isMobile
          ? PreferredSize(
              preferredSize: const Size.fromHeight(72),
              child: ValueListenableBuilder<Widget?>(
                valueListenable: _shellController.topBarOverride,
                builder: (context, override, _) => override ?? topBar,
              ),
            )
          : null,
      body: AppShellScope(
        controller: _shellController,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isMobile && !_sidebarRight) rail,
            if (!isMobile && !_sidebarRight)
              Container(
                width: 1,
                color: AppColors.border.withValues(alpha: 0.4),
              ),
            if (!isMobile)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: kToolbarHeight + 1, child: contentTopBar),
                    body,
                  ],
                ),
              )
            else
              Expanded(child: body),
            if (!isMobile && _sidebarRight)
              Container(
                width: 1,
                color: AppColors.border.withValues(alpha: 0.4),
              ),
            if (!isMobile && _sidebarRight) rail,
          ],
        ),
      ),
      bottomNavigationBar: isMobile
          ? _buildMobileBottomNav(items, safeIndex)
          : null,
      floatingActionButton: mobileFab,
      floatingActionButtonLocation: mobileFab != null
          ? FloatingActionButtonLocation.endFloat
          : null,
    );
  }

  Widget _buildTabNavigator({required int index, required Widget child}) {
    return Navigator(
      key: _navigatorKeys[index],
      onGenerateInitialRoutes: (_, initialRoute) => [
        MaterialPageRoute(
          builder: (_) => child,
          settings: RouteSettings(name: initialRoute),
        ),
      ],
      onGenerateRoute: _buildNestedRoute,
    );
  }

  Color _parseColor(String hexColor) {
    try {
      if (hexColor.isEmpty) {
        return AppColors.deepBlue;
      }
      final hex = hexColor.replaceAll('#', '').trim();
      if (hex.length != 6) {
        return AppColors.deepBlue;
      }
      return Color(int.parse('FF$hex', radix: 16));
    } catch (e) {
      return AppColors.deepBlue;
    }
  }

  Route<dynamic>? _buildNestedRoute(RouteSettings settings) {
    if (settings.name == '/social/multidiffusion') {
      final args = settings.arguments as Map<String, dynamic>?;
      final propertyId = args?['propertyId'] as String? ?? 'demo-property';
      final propertyReference = args?['propertyReference'] as String?;
      return MaterialPageRoute(
        builder: (_) => SocialMultidiffusionScreen(
          propertyId: propertyId,
          propertyReference: propertyReference,
        ),
        settings: settings,
      );
    }

    if (settings.name == '/social/editor') {
      final args = settings.arguments as Map<String, dynamic>?;
      final propertyId = args?['propertyId'] as String? ?? 'demo-property';
      return MaterialPageRoute(
        builder: (_) => SocialPostEditorScreen(propertyId: propertyId),
        settings: settings,
      );
    }

    if (settings.name == '/social/calendar') {
      return MaterialPageRoute(
        builder: (_) => const SocialCalendarScreen(),
        settings: settings,
      );
    }

    return null;
  }

  List<_NavItem> _buildNavItems() {
    return [
      _NavItem(appNavItems[0], DashboardScreen()),
      _NavItem(appNavItems[1], const AllPropertiesScreen()),
      _NavItem(appNavItems[2], const ContactListPage()),
      _NavItem(appNavItems[3], TransactionsScreen()),
      _NavItem(appNavItems[4], const AgenciesScreen()),
      _NavItem(appNavItems[5], const DocumentsScreen()),
    ];
  }

  Widget _buildMobileBottomNav(List<_NavItem> items, int safeIndex) {
    final colorScheme = Theme.of(context).colorScheme;
    final activeColor = _bottomHighlightEnabled
        ? colorScheme.primary
        : colorScheme.onSurface;
    final inactiveColor = colorScheme.onSurfaceVariant;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Navigation tabs
        Container(
          color: colorScheme.surface,
          child: Row(
            children: [
              ...<MapEntry<int, _NavItem>>[
                MapEntry(0, items[0]),
                MapEntry(1, items[1]),
                MapEntry(2, items[2]),
                MapEntry(3, items[3]),
              ].map((entry) {
                final index = entry.key;
                final item = entry.value;
                final isActive = safeIndex == index;
                return Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        _navigateToIndex(index);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item.navItem.icon,
                              color: isActive ? activeColor : inactiveColor,
                              size: 24,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.navItem.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isActive
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isActive ? activeColor : inactiveColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (isActive)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Container(
                                  height: 2,
                                  width: 16,
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary,
                                    borderRadius: BorderRadius.circular(1),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              // Plus menu button
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _showPlusMenu,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_circle_outline,
                            color: inactiveColor,
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Plus',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: inactiveColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showPlusMenu() {
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.business),
              title: const Text('Agence'),
              onTap: () {
                Navigator.pop(context);
                _navigateToIndex(4);
              },
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('Documents'),
              onTap: () {
                Navigator.pop(context);
                _navigateToIndex(5);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.navItem, this.screen);

  final AppNavItem navItem;
  final Widget screen;
}

String _navLabelForKey(AppLocalizations l10n, AppNavKey key) {
  switch (key) {
    case AppNavKey.dashboard:
      return l10n.navDashboard;
    case AppNavKey.properties:
      return 'Biens';
    case AppNavKey.contacts:
      return 'Contacts';
    case AppNavKey.transactions:
      return l10n.navTransactions;
    case AppNavKey.agency:
      return 'Agence';
    case AppNavKey.documents:
      return 'Documents';
    case AppNavKey.tools:
      return 'Outils';
  }
}
