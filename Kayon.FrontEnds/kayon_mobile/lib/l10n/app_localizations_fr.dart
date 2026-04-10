// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

/// Message sur la validité du lien d'inscription
String get registrationTokenInfo =>
    "Le lien de confirmation envoyé par email est valable 1 heure. Passé ce délai, il faudra recommencer l'inscription.";

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Kayon';

  @override
  String get loginTitle => 'Bon retour';

  @override
  String get loginSubtitle =>
      'Connectez-vous pour accéder à votre espace de travail.';

  @override
  String get navHome => 'Accueil';

  @override
  String get navDashboard => 'Tableau de bord';

  @override
  String get navProperties => 'Biens';

  @override
  String get navClients => 'Clients';

  @override
  String get navTransactions => 'Transactions';

  @override
  String get homeHeroTitle => 'Trouvez votre prochain bien d\'exception';

  @override
  String get homeHeroSubtitle =>
      'Recherchez ventes, locations et programmes neufs en une seule vue.';

  @override
  String get homeChipApartments => 'Appartements';

  @override
  String get homeChipVillas => 'Villas';

  @override
  String get homeChipRentals => 'Locations';

  @override
  String get homeChipReadyToMove => 'Prêt à emménager';

  @override
  String get homeFeaturedTitle => 'Biens mis en avant';

  @override
  String get homeFeaturedViewAll => 'Voir tout';

  @override
  String get dashboardOverviewTitle => 'Vue d\'ensemble';

  @override
  String get dashboardRecentActivityTitle => 'Activité récente';

  @override
  String get dashboardLatestTransactionsTitle => 'Dernières transactions';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsNavigationSection => 'Navigation';

  @override
  String get settingsSidebarRightLabel => 'Ancrer la barre latérale à droite';

  @override
  String get settingsSidebarRightSubtitle =>
      'S\'applique aux mises en page bureau.';

  @override
  String get homeFeaturedError =>
      'Impossible de charger les biens mis en avant.';

  @override
  String get loginHeroTitleLead => 'Gérez votre portefeuille';

  @override
  String get loginHeroTitleHighlight => 'comme un studio';

  @override
  String get loginHeroBody =>
      'Des workflows fluides pour un inventaire qui bouge vite et des décisions encore plus rapides.';

  @override
  String get loginHeroTag1 => 'Recherche intelligente';

  @override
  String get loginHeroTag2 => 'Estimations instantanées';

  @override
  String get loginHeroTag3 => 'Radar de deals';

  @override
  String get loginHeroTag4 => 'Alertes automatiques';

  @override
  String get loginHeroCallout =>
      'Attention : peut provoquer des pics soudains de productivité.';

  @override
  String get loginEmailLabel => 'Email';

  @override
  String get loginPasswordLabel => 'Mot de passe';

  @override
  String get loginRememberMe => 'Se souvenir de moi';

  @override
  String get loginForgotPassword => 'Mot de passe oublié ?';

  @override
  String get loginSignIn => 'Se connecter';

  @override
  String get loginFixFields => 'Veuillez corriger les champs en surbrillance.';

  @override
  String get loginRecentEmailsTooltip => 'Emails recents';

  @override
  String get loginRecentEmailsClear => 'Effacer l\'historique';

  @override
  String get loginRecentEmailsConfirmTitle => 'Effacer les emails recents ?';

  @override
  String get loginRecentEmailsConfirmBody =>
      'Cela supprime toutes les suggestions d\'email enregistrees sur cet appareil.';

  @override
  String get loginRecentEmailsCancel => 'Annuler';

  @override
  String get loginRecentEmailsConfirm => 'Effacer';

  @override
  String get loginRecentEmailsClearedMessage => 'Historique efface.';

  @override
  String get forgotTitle => 'Reinitialiser le mot de passe';

  @override
  String get forgotSubtitle =>
      'Saisissez votre email pour recevoir un lien de reinitialisation.';

  @override
  String get forgotSendCta => 'Envoyer le lien';

  @override
  String get forgotFixFields => 'Veuillez corriger les champs en surbrillance.';

  @override
  String get forgotSuccessMessage =>
      'Si l\'email existe, un lien a ete envoye.';
}
