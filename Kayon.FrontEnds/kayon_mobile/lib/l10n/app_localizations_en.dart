// ignore: unused_import
import 'dart:math';
import 'app_localizations.dart';

/// Message about registration token validity
String get registrationTokenInfo =>
    "The confirmation link sent by email is valid for 1 hour. After that, you will need to restart the registration process.";

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  int get _randomThemeIndex => Random().nextInt(5);

  static const List<List<String>> _heroTitleLeads = [
    ['Build deals, not chaos'],
    ['List, track, close'],
    ['Run your portfolio'],
    ['Move fast, stay'],
    ['Keep deals moving'],
  ];

  static const List<List<String>> _heroTitleHighlights = [
    ['in one calm hub'],
    ['with a grin'],
    ['like a studio'],
    ['beautifully organized'],
    ['and vibes high'],
  ];

  static const List<List<String>> _heroBodies = [
    [
      'Dashboards, listings, clients, and deals that move as fast as your pipeline.',
    ],
    [
      'The playful workspace for teams that ship listings and win offers daily.',
    ],
    ['Smooth workflows for fast moving inventory and even faster decisions.'],
    ['All the essentials in one crisp view so your team can focus on wins.'],
    [
      'Everything you need to run a modern real estate team without the clutter.',
    ],
  ];

  static const List<List<String>> _heroTags = [
    ['Fast setup', 'Live insights', 'Clean pipeline', 'Team focus'],
    ['No drama', 'Fast quotes', 'Happy clients', 'Auto followups'],
    ['Smart search', 'Instant comps', 'Deal radar', 'Auto alerts'],
    ['Clean ops', 'Team rhythm', 'Deal momentum', 'Playbook ready'],
    ['Easy setup', 'Zero noise', 'Quick wins', 'Calm CRM'],
  ];

  static const List<List<String>> _heroCallouts = [
    ['Your portfolio just got an espresso shot. No spills. Probably.'],
    ['Kayon tip: smile lines are a KPI too.'],
    ['Warning: may cause sudden bursts of productivity.'],
    ['Your future self just sent a thank you note.'],
    ['Nice. Your pipeline is about to glow up.'],
  ];

  @override
  String get appTitle => 'Kayon';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to access your workspace.';

  @override
  String get navHome => 'Home';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navProperties => 'Properties';

  @override
  String get navClients => 'Clients';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get homeHeroTitle => 'Find the next premium listing';

  @override
  String get homeHeroSubtitle =>
      'Search across sales, rentals, and new developments with one view.';

  @override
  String get homeChipApartments => 'Apartments';

  @override
  String get homeChipVillas => 'Villas';

  @override
  String get homeChipRentals => 'Rentals';

  @override
  String get homeChipReadyToMove => 'Ready to move';

  @override
  String get homeFeaturedTitle => 'Featured listings';

  @override
  String get homeFeaturedViewAll => 'View all';

  @override
  String get dashboardOverviewTitle => 'Overview';

  @override
  String get dashboardRecentActivityTitle => 'Recent activity';

  @override
  String get dashboardLatestTransactionsTitle => 'Latest transactions';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsNavigationSection => 'Navigation';

  @override
  String get settingsSidebarRightLabel => 'Dock sidebar to the right';

  @override
  String get settingsSidebarRightSubtitle => 'Applies on desktop layouts.';

  @override
  String get homeFeaturedError => 'Unable to load featured listings.';

  @override
  String get loginHeroTitleLead => _heroTitleLeads[_randomThemeIndex][0];

  @override
  String get loginHeroTitleHighlight =>
      _heroTitleHighlights[_randomThemeIndex][0];

  @override
  String get loginHeroBody => _heroBodies[_randomThemeIndex][0];

  @override
  String get loginHeroTag1 => _heroTags[_randomThemeIndex][0];

  @override
  String get loginHeroTag2 => _heroTags[_randomThemeIndex][1];

  @override
  String get loginHeroTag3 => _heroTags[_randomThemeIndex][2];

  @override
  String get loginHeroTag4 => _heroTags[_randomThemeIndex][3];

  @override
  String get loginHeroCallout => _heroCallouts[_randomThemeIndex][0];

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginRememberMe => 'Remember me';

  @override
  String get loginForgotPassword => 'Forgot?';

  @override
  String get loginSignIn => 'Sign in';

  @override
  String get loginFixFields => 'Please fix the highlighted fields.';

  @override
  String get loginRecentEmailsTooltip => 'Recent emails';

  @override
  String get loginRecentEmailsClear => 'Clear history';

  @override
  String get loginRecentEmailsConfirmTitle => 'Clear recent emails?';

  @override
  String get loginRecentEmailsConfirmBody =>
      'This removes all saved email suggestions on this device.';

  @override
  String get loginRecentEmailsCancel => 'Cancel';

  @override
  String get loginRecentEmailsConfirm => 'Clear';

  @override
  String get loginRecentEmailsClearedMessage => 'History cleared.';

  @override
  String get forgotTitle => 'Reset password';

  @override
  String get forgotSubtitle => 'Enter your email to receive a reset link.';

  @override
  String get forgotSendCta => 'Send reset link';

  @override
  String get forgotFixFields => 'Please fix the highlighted fields.';

  @override
  String get forgotSuccessMessage =>
      'If the email exists, a reset link was sent.';
}
