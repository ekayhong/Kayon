import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_theme.dart';
import '../responsive/breakpoints.dart';
import '../../features/login/presentation/providers/auth_notifier.dart';

class AppTopBar extends ConsumerWidget {
  const AppTopBar({
    super.key,
    required this.title,
    required this.isDesktop,
    this.showTitleOnMobile = false,
    this.notificationCount = 0,
    this.onNotifications,
    this.onProfile,
    this.onSettings,
    this.onLogout,
  });

  final String title;
  final bool isDesktop;
  final bool showTitleOnMobile;
  final int notificationCount;
  final VoidCallback? onNotifications;
  final VoidCallback? onProfile;
  final VoidCallback? onSettings;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = Breakpoints.isMobile(context);
    final showMenu =
        onProfile != null && onSettings != null && onLogout != null;
    final scheme = Theme.of(context).colorScheme;
    ref.watch(authNotifierProvider);
    final user = ref.read(authNotifierProvider.notifier).currentUser;
    final userInitial = user?.firstName.substring(0, 1).toUpperCase() ?? 'U';

    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: isMobile ? 64 : kToolbarHeight,
      titleSpacing: isMobile ? 16 : NavigationToolbar.kMiddleSpacing,
      title: isMobile && !showTitleOnMobile
          ? Row(
              children: [
                Image.asset('assets/images/logo.png', width: 22, height: 22),
                const SizedBox(width: 8),
                Text(
                  'Kayon',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: scheme.onSurface,
                  ),
                ),
              ],
            )
          : _SlimTopBarTitle(title: title),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      actions: [
        if (onNotifications != null)
          Padding(
            padding: EdgeInsets.only(right: isMobile ? 8 : 12),
            child: _HoverZoomContainer(
              onTap: onNotifications,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.4),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: _NotificationBell(
                    count: notificationCount,
                    iconColor: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        if (showMenu)
          Theme(
            data: Theme.of(context).copyWith(
              focusColor: Colors.transparent,
              hoverColor: Colors.transparent,
              highlightColor: Colors.transparent,
              splashColor: Colors.transparent,
            ),
            child: PopupMenuButton<_UserMenuAction>(
              offset: Offset(0, isMobile ? 52 : 56),
              color: scheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 8,
              onSelected: (value) {
                switch (value) {
                  case _UserMenuAction.profile:
                    onProfile?.call();
                  case _UserMenuAction.settings:
                    onSettings?.call();
                  case _UserMenuAction.logout:
                    onLogout?.call();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _UserMenuAction.profile,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Icon(Icons.person_outline, size: 20),
                      SizedBox(width: 12),
                      Text('Mon profil'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: _UserMenuAction.settings,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Icon(Icons.settings_outlined, size: 20),
                      SizedBox(width: 12),
                      Text('Paramètres'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: _UserMenuAction.logout,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Icon(Icons.logout, size: 20, color: Colors.red),
                      SizedBox(width: 12),
                      Text(
                        'Se déconnecter',
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
              child: _HoverZoomContainer(
                child: _UserAvatar(
                  avatarUrl: user?.avatarUrl,
                  userInitial: userInitial,
                  isMobile: isMobile,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SlimTopBarTitle extends StatelessWidget {
  const _SlimTopBarTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      constraints: const BoxConstraints(maxWidth: 320),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 3,
            height: 24,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: scheme.onSurface,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HoverZoomContainer extends StatefulWidget {
  const _HoverZoomContainer({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  State<_HoverZoomContainer> createState() => _HoverZoomContainerState();
}

class _HoverZoomContainerState extends State<_HoverZoomContainer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onEnter() {
    _animationController.forward();
  }

  void _onExit() {
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _onEnter(),
      onExit: (_) => _onExit(),
      child: widget.onTap != null
          ? GestureDetector(
              onTap: widget.onTap,
              child: ScaleTransition(
                scale: _scaleAnimation,
                alignment: Alignment.center,
                child: widget.child,
              ),
            )
          : ScaleTransition(
              scale: _scaleAnimation,
              alignment: Alignment.center,
              child: widget.child,
            ),
    );
  }
}

enum _UserMenuAction { profile, settings, logout }

class _NotificationBell extends StatelessWidget {
  const _NotificationBell({required this.count, required this.iconColor});

  final int count;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(Icons.notifications_none_rounded, color: iconColor),
        if (count > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  count > 9 ? '9+' : count.toString(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.slate,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({
    required this.avatarUrl,
    required this.userInitial,
    required this.isMobile,
  });

  final String? avatarUrl;
  final String userInitial;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasAvatar = avatarUrl != null && avatarUrl!.trim().isNotEmpty;

    return Container(
      margin: EdgeInsets.only(right: isMobile ? 12 : 16),
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        shape: BoxShape.circle,
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.4),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: hasAvatar
          ? ClipOval(
              child: Image.network(
                avatarUrl!,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Text(
                      userInitial,
                      style: TextStyle(
                        color:
                            Theme.of(
                              context,
                            ).appBarTheme.titleTextStyle?.color ??
                            Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  );
                },
              ),
            )
          : Center(
              child: Text(
                userInitial,
                style: TextStyle(
                  color:
                      Theme.of(context).appBarTheme.titleTextStyle?.color ??
                      Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
    );
  }
}
