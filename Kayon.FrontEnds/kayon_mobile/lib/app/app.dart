import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_provider.dart';
import '../l10n/app_localizations.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/login/presentation/screens/login_screen.dart';
import '../features/login/presentation/screens/forgot_password_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/transaction/presentation/transactions_screen.dart';
import '../features/setting/presentation/settings_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/property/presentation/screens/property_list_screen.dart';
import '../features/property/presentation/property_detail_screen.dart';
import '../features/property/presentation/property_form_screen.dart';
import '../features/social_media/presentation/screens/social_calendar_screen.dart';
import '../features/social_media/presentation/screens/social_multidiffusion_screen.dart';
import '../features/social_media/presentation/screens/social_post_editor_screen.dart';
import '../core/ui/auth_guard.dart';
import '../features/notification/presentation/services/notification_realtime_service.dart';
import '../features/user/presentation/screens/email_confirmation_handler.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class KayonApp extends ConsumerStatefulWidget {
  const KayonApp({super.key, this.initialUri});

  final Uri? initialUri;

  static void setLocale(BuildContext context, Locale locale) {
    final state = context.findAncestorStateOfType<_KayonAppState>();
    state?._setLocale(locale);
  }

  @override
  ConsumerState<KayonApp> createState() => _KayonAppState();
}

class _KayonAppState extends ConsumerState<KayonApp> {
  Locale? _locale;
  late final Uri _initialUri;
  late final String _initialRoute;

  @override
  void initState() {
    super.initState();
    _initialUri = widget.initialUri ?? (kIsWeb ? Uri.base : Uri(path: '/'));
    final path = _initialUri.path.toLowerCase();
    _initialRoute =
        (path == '/confirm-email' || path == '/confirm-email.html')
            ? '/confirm-email'
            : '/';
  }

  void _setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    // Intercepte toutes les interactions utilisateur au niveau racine
    // pour réinitialiser le timer d'inactivité SignalR (scale-to-zero Azure)
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) =>
          NotificationRealtimeService.instance.resetInactivityTimer(),
      child: MaterialApp(
        navigatorKey: navigatorKey,
        locale: _locale,
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) =>
            AppLocalizations.of(context)?.appTitle ?? 'Kayon Immobilier',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        initialRoute: _initialRoute,
        routes: {
          '/login': (context) => const LoginScreen(),
          '/forgot-password': (context) => const ForgotPasswordScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/transactions': (context) => const TransactionsScreen(),
          '/settings': (context) => SettingsScreen(
            sidebarRight: false,
            onSidebarRightChanged: (_) {},
          ),
          '/profile': (context) => const ProfileScreen(),
          '/properties': (context) => const PropertyListScreen(),
          '/properties-sale': (context) => const SalePropertiesScreen(),
          '/properties-rental': (context) => const RentalPropertiesScreen(),
          '/property-form': (context) => const PropertyFormScreen(),
          '/social/calendar': (context) => const SocialCalendarScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/confirm-email' ||
              settings.name == '/confirm-email.html') {
            return MaterialPageRoute(
              builder: (_) => EmailConfirmationHandler(initialUri: _initialUri),
              settings: settings,
            );
          }
          if (settings.name == '/property-detail') {
            final propertyId = settings.arguments is String
                ? settings.arguments as String
                : '';
            return MaterialPageRoute(
              builder: (context) => AuthGuardWidget(
                child: PropertyDetailScreen(propertyId: propertyId),
              ),
              settings: settings,
            );
          }
          if (settings.name == '/social/multidiffusion') {
            final args = settings.arguments as Map<String, dynamic>?;
            final propertyId =
                args?['propertyId'] as String? ?? 'demo-property';
            final propertyReference = args?['propertyReference'] as String?;
            return MaterialPageRoute(
              builder: (context) => AuthGuardWidget(
                child: SocialMultidiffusionScreen(
                  propertyId: propertyId,
                  propertyReference: propertyReference,
                ),
              ),
              settings: settings,
            );
          }
          if (settings.name == '/social/editor') {
            final args = settings.arguments as Map<String, dynamic>?;
            final propertyId =
                args?['propertyId'] as String? ?? 'demo-property';
            return MaterialPageRoute(
              builder: (context) => AuthGuardWidget(
                child: SocialPostEditorScreen(propertyId: propertyId),
              ),
              settings: settings,
            );
          }
          if (settings.name == Navigator.defaultRouteName ||
              settings.name == '/') {
            return MaterialPageRoute(
              builder: (_) => const SplashScreen(),
              settings: settings,
            );
          }
          return null;
        },
      ),
    );
  }
}
