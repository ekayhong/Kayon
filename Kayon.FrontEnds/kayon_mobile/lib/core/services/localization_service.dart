import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/app_preferences.dart';

enum AppLanguage { french, english }

extension AppLanguageX on AppLanguage {
  String get code => switch (this) {
    AppLanguage.french => 'fr',
    AppLanguage.english => 'en',
  };

  Locale get locale => Locale(code);

  static AppLanguage fromCode(String? code) {
    switch (code?.toLowerCase()) {
      case 'fr':
        return AppLanguage.french;
      case 'en':
      default:
        return AppLanguage.english;
    }
  }
}

class LocalizationService {
  static const Map<String, Map<AppLanguage, String>> _translations = {
    'welcome_back': {
      AppLanguage.french: 'Bon retour',
      AppLanguage.english: 'Welcome Back',
    },
    'sign_in_account': {
      AppLanguage.french: 'Connectez-vous à votre compte',
      AppLanguage.english: 'Sign in to your account',
    },
    'email': {AppLanguage.french: 'Email', AppLanguage.english: 'Email'},
    'password': {
      AppLanguage.french: 'Mot de passe',
      AppLanguage.english: 'Password',
    },
    'sign_in': {
      AppLanguage.french: 'Se connecter',
      AppLanguage.english: 'Sign In',
    },
    'dont_have_account': {
      AppLanguage.french: 'Pas de compte ? ',
      AppLanguage.english: 'Don\'t have an account? ',
    },
    'enter_email': {
      AppLanguage.french: 'Entrez votre email',
      AppLanguage.english: 'Enter your email',
    },
    'enter_password': {
      AppLanguage.french: 'Entrez votre mot de passe',
      AppLanguage.english: 'Enter your password',
    },
    'sign_up': {
      AppLanguage.french: 'S\'inscrire',
      AppLanguage.english: 'Sign up',
    },
    'civility': {
      AppLanguage.french: 'Civilité',
      AppLanguage.english: 'Civility',
    },
    'first_name': {
      AppLanguage.french: 'Prénom',
      AppLanguage.english: 'First Name',
    },
    'last_name': {AppLanguage.french: 'Nom', AppLanguage.english: 'Last Name'},
    'phone_number': {
      AppLanguage.french: 'Numéro de téléphone',
      AppLanguage.english: 'Phone Number',
    },
    'confirm_password': {
      AppLanguage.french: 'Confirmer le mot de passe',
      AppLanguage.english: 'Confirm Password',
    },
    'creating_account': {
      AppLanguage.french: 'Création du compte...',
      AppLanguage.english: 'Creating Account...',
    },
    'already_account': {
      AppLanguage.french: 'Déjà un compte ? ',
      AppLanguage.english: 'Already have an account? ',
    },
    'login': {AppLanguage.french: 'Connexion', AppLanguage.english: 'Login'},
    'registration': {
      AppLanguage.french: 'Inscription',
      AppLanguage.english: 'Registration',
    },
    'welcome_tagline': {
      AppLanguage.french:
          'Gérez votre patrimoine immobilier en toute simplicité',
      AppLanguage.english: 'Manage your real estate portfolio with ease',
    },
    'feature_agency_title': {
      AppLanguage.french: 'Gestion d\'agence',
      AppLanguage.english: 'Agency Management',
    },
    'feature_agency_desc': {
      AppLanguage.french: 'Gérez plusieurs agences et équipes efficacement',
      AppLanguage.english: 'Manage multiple agencies and teams efficiently',
    },
    'feature_property_title': {
      AppLanguage.french: 'Propriétés',
      AppLanguage.english: 'Properties',
    },
    'feature_property_desc': {
      AppLanguage.french: 'Catalogue complet avec photos et documents',
      AppLanguage.english: 'Complete catalog with photos and documents',
    },
    'feature_analytics_title': {
      AppLanguage.french: 'Analyses',
      AppLanguage.english: 'Analytics',
    },
    'feature_analytics_desc': {
      AppLanguage.french: 'Tableaux de bord et rapports en temps réel',
      AppLanguage.english: 'Real-time dashboards and reports',
    },
    'dashboard': {
      AppLanguage.french: 'Tableau de bord',
      AppLanguage.english: 'Dashboard',
    },
    'welcome_back_user': {
      AppLanguage.french: 'Bon retour !',
      AppLanguage.english: 'Welcome back!',
    },
    'quick_actions': {
      AppLanguage.french: 'Actions rapides',
      AppLanguage.english: 'Quick Actions',
    },
    'products': {
      AppLanguage.french: 'Produits',
      AppLanguage.english: 'Products',
    },
    'contacts': {
      AppLanguage.french: 'Contacts',
      AppLanguage.english: 'Contacts',
    },
    'tools': {AppLanguage.french: 'Outils', AppLanguage.english: 'Tools'},
    'profile': {AppLanguage.french: 'Profil', AppLanguage.english: 'Profile'},
    'language': {AppLanguage.french: 'Langue', AppLanguage.english: 'Language'},
    'french': {AppLanguage.french: 'Français', AppLanguage.english: 'French'},
    'english': {AppLanguage.french: 'Anglais', AppLanguage.english: 'English'},
  };

  static String translate(String key, AppLanguage language) {
    return _translations[key]?[language] ?? key;
  }
}

class LanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() {
    _loadLanguage();
    final systemLanguage =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return AppLanguageX.fromCode(systemLanguage);
  }

  Future<void> _loadLanguage() async {
    try {
      final code = await AppPreferences.getLanguageCode();
      if (code == null || code.isEmpty) return;
      state = AppLanguageX.fromCode(code);
    } catch (_) {
      // Ignore persistence errors and keep the fallback language.
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    try {
      await AppPreferences.setLanguageCode(language.code);
    } catch (_) {
      // Ignore persistence errors and keep the in-memory language.
    }
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, AppLanguage>(
  LanguageNotifier.new,
);

extension LocalizationExtension on String {
  String tr(WidgetRef ref) {
    final language = ref.watch(languageProvider);
    return LocalizationService.translate(this, language);
  }
}
