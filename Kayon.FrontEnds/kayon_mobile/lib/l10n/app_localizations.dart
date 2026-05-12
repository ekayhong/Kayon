import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr')
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'Kayon'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to access your workspace.'**
  String get loginSubtitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get navProperties;

  /// No description provided for @navClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get navClients;

  /// No description provided for @navTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get navTransactions;

  /// No description provided for @homeHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Find the next premium listing'**
  String get homeHeroTitle;

  /// No description provided for @homeHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search across sales, rentals, and new developments with one view.'**
  String get homeHeroSubtitle;

  /// No description provided for @homeChipApartments.
  ///
  /// In en, this message translates to:
  /// **'Apartments'**
  String get homeChipApartments;

  /// No description provided for @homeChipVillas.
  ///
  /// In en, this message translates to:
  /// **'Villas'**
  String get homeChipVillas;

  /// No description provided for @homeChipRentals.
  ///
  /// In en, this message translates to:
  /// **'Rentals'**
  String get homeChipRentals;

  /// No description provided for @homeChipReadyToMove.
  ///
  /// In en, this message translates to:
  /// **'Ready to move'**
  String get homeChipReadyToMove;

  /// No description provided for @homeFeaturedTitle.
  ///
  /// In en, this message translates to:
  /// **'Featured listings'**
  String get homeFeaturedTitle;

  /// No description provided for @homeFeaturedViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get homeFeaturedViewAll;

  /// No description provided for @dashboardOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get dashboardOverviewTitle;

  /// No description provided for @dashboardRecentActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get dashboardRecentActivityTitle;

  /// No description provided for @dashboardLatestTransactionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Latest transactions'**
  String get dashboardLatestTransactionsTitle;

  /// No description provided for @dashboardErrorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get dashboardErrorPrefix;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @dashboardGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get dashboardGreetingMorning;

  /// No description provided for @dashboardGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get dashboardGreetingAfternoon;

  /// No description provided for @dashboardGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get dashboardGreetingEvening;

  /// No description provided for @dashboardHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your business at a glance'**
  String get dashboardHeroSubtitle;

  /// No description provided for @dashboardStatProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get dashboardStatProperties;

  /// No description provided for @dashboardStatActiveSuffix.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get dashboardStatActiveSuffix;

  /// No description provided for @dashboardStatContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get dashboardStatContacts;

  /// No description provided for @dashboardStatAgencies.
  ///
  /// In en, this message translates to:
  /// **'Agencies'**
  String get dashboardStatAgencies;

  /// No description provided for @dashboardStatOccupancy.
  ///
  /// In en, this message translates to:
  /// **'Occupancy'**
  String get dashboardStatOccupancy;

  /// No description provided for @dashboardStatusBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Status breakdown'**
  String get dashboardStatusBreakdown;

  /// No description provided for @dashboardStatusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get dashboardStatusAvailable;

  /// No description provided for @dashboardStatusUnderOffer.
  ///
  /// In en, this message translates to:
  /// **'Under offer'**
  String get dashboardStatusUnderOffer;

  /// No description provided for @dashboardStatusSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get dashboardStatusSold;

  /// No description provided for @dashboardStatusRented.
  ///
  /// In en, this message translates to:
  /// **'Rented'**
  String get dashboardStatusRented;

  /// No description provided for @dashboardStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get dashboardStatusArchived;

  /// No description provided for @dashboardStatusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get dashboardStatusWithdrawn;

  /// No description provided for @dashboardNoStatusData.
  ///
  /// In en, this message translates to:
  /// **'No status data available'**
  String get dashboardNoStatusData;

  /// No description provided for @dashboardQuickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get dashboardQuickActionsTitle;

  /// No description provided for @dashboardActionNewPropertyTitle.
  ///
  /// In en, this message translates to:
  /// **'New property'**
  String get dashboardActionNewPropertyTitle;

  /// No description provided for @dashboardActionNewPropertySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a property to your listings'**
  String get dashboardActionNewPropertySubtitle;

  /// No description provided for @dashboardActionNewContactTitle.
  ///
  /// In en, this message translates to:
  /// **'New contact'**
  String get dashboardActionNewContactTitle;

  /// No description provided for @dashboardActionNewContactSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a client or lead record'**
  String get dashboardActionNewContactSubtitle;

  /// No description provided for @dashboardActionNewTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get dashboardActionNewTransactionTitle;

  /// No description provided for @dashboardActionNewTransactionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record a sale or rental'**
  String get dashboardActionNewTransactionSubtitle;

  /// No description provided for @dashboardActionSupportKayonTitle.
  ///
  /// In en, this message translates to:
  /// **'Support Kayon'**
  String get dashboardActionSupportKayonTitle;

  /// No description provided for @dashboardActionSupportKayonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Contribute to app development'**
  String get dashboardActionSupportKayonSubtitle;

  /// No description provided for @contactsLoadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading contacts...'**
  String get contactsLoadingMessage;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeLabel;

  /// No description provided for @settingsThemeLightTitle.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLightTitle;

  /// No description provided for @settingsThemeLightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Light appearance'**
  String get settingsThemeLightSubtitle;

  /// No description provided for @settingsThemeDarkTitle.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDarkTitle;

  /// No description provided for @settingsThemeDarkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dark appearance'**
  String get settingsThemeDarkSubtitle;

  /// No description provided for @settingsThemeSystemTitle.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystemTitle;

  /// No description provided for @settingsThemeSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follows device settings'**
  String get settingsThemeSystemSubtitle;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// No description provided for @settingsLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsLanguageLabel;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a discreet language switch that applies instantly.'**
  String get settingsLanguageSubtitle;

  /// No description provided for @settingsLanguageFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get settingsLanguageFrench;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsSecuritySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecuritySection;

  /// No description provided for @settingsRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery without email'**
  String get settingsRecoveryTitle;

  /// No description provided for @settingsRecoverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable TOTP and backup codes for forgotten passwords'**
  String get settingsRecoverySubtitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsNavigationSection.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get settingsNavigationSection;

  /// No description provided for @settingsSidebarRightLabel.
  ///
  /// In en, this message translates to:
  /// **'Dock sidebar to the right'**
  String get settingsSidebarRightLabel;

  /// No description provided for @settingsSidebarRightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Applies on desktop layouts.'**
  String get settingsSidebarRightSubtitle;

  /// No description provided for @homeFeaturedError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load featured listings.'**
  String get homeFeaturedError;

  /// No description provided for @loginHeroTitleLead.
  ///
  /// In en, this message translates to:
  /// **'Run your portfolio'**
  String get loginHeroTitleLead;

  /// No description provided for @loginHeroTitleHighlight.
  ///
  /// In en, this message translates to:
  /// **'like a studio'**
  String get loginHeroTitleHighlight;

  /// No description provided for @loginHeroBody.
  ///
  /// In en, this message translates to:
  /// **'Smooth workflows for fast moving inventory and even faster decisions.'**
  String get loginHeroBody;

  /// No description provided for @loginHeroTag1.
  ///
  /// In en, this message translates to:
  /// **'Smart search'**
  String get loginHeroTag1;

  /// No description provided for @loginHeroTag2.
  ///
  /// In en, this message translates to:
  /// **'Instant comps'**
  String get loginHeroTag2;

  /// No description provided for @loginHeroTag3.
  ///
  /// In en, this message translates to:
  /// **'Deal radar'**
  String get loginHeroTag3;

  /// No description provided for @loginHeroTag4.
  ///
  /// In en, this message translates to:
  /// **'Auto alerts'**
  String get loginHeroTag4;

  /// No description provided for @loginHeroCallout.
  ///
  /// In en, this message translates to:
  /// **'Warning: may cause sudden bursts of productivity.'**
  String get loginHeroCallout;

  /// No description provided for @loginEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmailLabel;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get loginRememberMe;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot?'**
  String get loginForgotPassword;

  /// No description provided for @loginSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSignIn;

  /// No description provided for @loginFixFields.
  ///
  /// In en, this message translates to:
  /// **'Please fix the highlighted fields.'**
  String get loginFixFields;

  /// No description provided for @loginRecentEmailsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Recent emails'**
  String get loginRecentEmailsTooltip;

  /// No description provided for @loginRecentEmailsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get loginRecentEmailsClear;

  /// No description provided for @loginRecentEmailsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear recent emails?'**
  String get loginRecentEmailsConfirmTitle;

  /// No description provided for @loginRecentEmailsConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes all saved email suggestions on this device.'**
  String get loginRecentEmailsConfirmBody;

  /// No description provided for @loginRecentEmailsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get loginRecentEmailsCancel;

  /// No description provided for @loginRecentEmailsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get loginRecentEmailsConfirm;

  /// No description provided for @loginRecentEmailsClearedMessage.
  ///
  /// In en, this message translates to:
  /// **'History cleared.'**
  String get loginRecentEmailsClearedMessage;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to receive a reset link.'**
  String get forgotSubtitle;

  /// No description provided for @forgotSendCta.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get forgotSendCta;

  /// No description provided for @forgotFixFields.
  ///
  /// In en, this message translates to:
  /// **'Please fix the highlighted fields.'**
  String get forgotFixFields;

  /// No description provided for @forgotSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'If the email exists, a reset link was sent.'**
  String get forgotSuccessMessage;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
