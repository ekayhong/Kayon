import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import '../../features/login/presentation/providers/auth_notifier.dart';
import '../../features/login/presentation/screens/login_screen.dart';
import '../../features/donation/presentation/widgets/donation_badge.dart';
import '../../features/donation/presentation/screens/donation_screen.dart';
import '../../features/notification/presentation/notifiers/notification_notifier.dart';
import '../../features/notification/presentation/screens/notifications_center_screen.dart';
import '../theme/app_theme.dart';
import 'app_nav_items.dart';

class MainLayout extends ConsumerStatefulWidget {
  const MainLayout({super.key, required this.child, this.selectedIndex = 0});

  final Widget child;
  final int selectedIndex;

  @override
  ConsumerState<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends ConsumerState<MainLayout> {
  late int _selectedIndex;
  bool _isSidebarCollapsed = false;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex;
  }

  @override
  void didUpdateWidget(MainLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      _selectedIndex = widget.selectedIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 900;

    return Scaffold(
      body: Row(
        children: [
          if (isWide) _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(isWide),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
      drawer: isWide ? null : _buildDrawer(),
    );
  }

  Widget _buildSidebar() {
    final width = _isSidebarCollapsed ? 80.0 : 240.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Column(
        children: [
          _buildSidebarHeader(),
          Expanded(child: _buildNavItems()),
          _buildSidebarFooter(),
        ],
      ),
    );
  }

  Widget _buildSidebarHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: _isSidebarCollapsed
          ? Center(
              child: Image.asset(
                'assets/images/logo.png',
                width: 40,
                height: 40,
              ),
            )
          : Row(
              children: [
                Image.asset('assets/images/logo.png', width: 32, height: 32),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Kayon',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildNavItems() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: appNavItems.length,
      itemBuilder: (context, index) {
        final item = appNavItems[index];
        final isSelected = index == _selectedIndex;
        return _NavItem(
          item: item,
          isSelected: isSelected,
          isCollapsed: _isSidebarCollapsed,
          onTap: () => _navigateToScreen(index),
        );
      },
    );
  }

  Widget _buildSidebarFooter() {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Divider(color: Colors.grey[200]),
          const SizedBox(height: 8),
          DonationBadge(
            isCollapsed: _isSidebarCollapsed,
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const DonationScreen())),
          ),
          const SizedBox(height: 8),
          IconButton(
            icon: Icon(
              _isSidebarCollapsed ? Icons.chevron_right : Icons.chevron_left,
            ),
            onPressed: () =>
                setState(() => _isSidebarCollapsed = !_isSidebarCollapsed),
            tooltip: _isSidebarCollapsed ? 'Étendre' : 'Réduire',
          ),
        ],
      ),
    );
  }

  void _navigateToScreen(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);

    final routes = ['/dashboard', '/properties', '/home', '/home'];

    if (index < routes.length) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pushReplacementNamed(routes[index]);
      } else {
        Navigator.of(context).pushNamed(routes[index]);
      }
    }
  }

  Widget _buildTopBar(bool isWide) {
    final user = ref.watch(authNotifierProvider.notifier).currentUser;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          if (!isWide)
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          const Spacer(),
          _NotificationBellButton(),
          const SizedBox(width: 12),
          PopupMenuButton<int>(
            offset: const Offset(0, 50),
            onSelected: (value) {
              if (value == 2) {
                _handleLogout();
              } else if (value == 3) {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DonationScreen()),
                );
              }
            },
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.deepBlue.withValues(alpha: 0.1),
                  child: Text(
                    user?.firstName.substring(0, 1).toUpperCase() ?? 'U',
                    style: const TextStyle(
                      color: AppColors.deepBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (isWide)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${user?.firstName ?? ''} ${user?.lastName ?? ''}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        user?.email ?? '',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
            itemBuilder: (context) => <PopupMenuEntry<int>>[
              const PopupMenuItem<int>(
                value: 0,
                child: Row(
                  children: [
                    Icon(Icons.person_outline, size: 20),
                    SizedBox(width: 12),
                    Text('Profil'),
                  ],
                ),
              ),
              const PopupMenuItem<int>(
                value: 1,
                child: Row(
                  children: [
                    Icon(Icons.settings_outlined, size: 20),
                    SizedBox(width: 12),
                    Text('Paramètres'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<int>(
                value: 3,
                child: Row(
                  children: [
                    Icon(Icons.favorite, size: 20, color: Color(0xFFFF6B9D)),
                    SizedBox(width: 12),
                    Text(
                      'Faire un don',
                      style: TextStyle(color: Color(0xFFFF6B9D)),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<int>(
                value: 2,
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Déconnexion', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppColors.deepBlue),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/logo.png', width: 48, height: 48),
                const SizedBox(height: 12),
                Text(
                  'Kayon',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: appNavItems.length,
              itemBuilder: (context, index) {
                final item = appNavItems[index];
                final isSelected = index == _selectedIndex;
                return _NavItem(
                  item: item,
                  isSelected: isSelected,
                  isCollapsed: false,
                  onTap: () {
                    _navigateToScreen(index);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    await ref.read(authNotifierProvider.notifier).logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.isSelected,
    required this.isCollapsed,
    required this.onTap,
  });

  final AppNavItem item;
  final bool isSelected;
  final bool isCollapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.deepBlue : Colors.grey[700];
    final bgColor = isSelected
        ? AppColors.deepBlue.withValues(alpha: 0.1)
        : Colors.transparent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: isCollapsed
                ? Icon(item.icon, color: color, size: 24)
                : Row(
                    children: [
                      Icon(item.icon, color: color, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _getLabel(item.key),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: TextStyle(
                            color: color,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  String _getLabel(AppNavKey key) {
    switch (key) {
      case AppNavKey.dashboard:
        return 'Tableau de bord';
      case AppNavKey.properties:
        return 'Biens';
      case AppNavKey.contacts:
        return 'Contacts';
      case AppNavKey.transactions:
        return 'Transactions';
      case AppNavKey.agency:
        return 'Agence';
      case AppNavKey.documents:
        return 'Documents';
      case AppNavKey.tools:
        return 'Outils';
    }
  }
}

/// Notification bell button with badge
class _NotificationBellButton extends StatefulWidget {
  const _NotificationBellButton();

  @override
  State<_NotificationBellButton> createState() =>
      _NotificationBellButtonState();
}

class _NotificationBellButtonState extends State<_NotificationBellButton> {
  late final NotificationNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = GetIt.instance<NotificationNotifier>();
    _notifier.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _notifier.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifier.unreadCount;

    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const NotificationsCenterScreen(),
              ),
            );
          },
        ),
        if (unreadCount > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
