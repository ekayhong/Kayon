import 'package:flutter/material.dart';

enum AppNavKey {
  dashboard,
  properties,
  contacts,
  transactions,
  agency,
  documents,
  tools,
}

class AppNavItem {
  const AppNavItem(this.key, this.icon, this.label);

  final AppNavKey key;
  final IconData icon;
  final String label;
}

const List<AppNavItem> appNavItems = [
  AppNavItem(AppNavKey.dashboard, Icons.dashboard_rounded, 'Dashboard'),
  AppNavItem(AppNavKey.properties, Icons.home_work_outlined, 'Propriétés'),
  AppNavItem(AppNavKey.contacts, Icons.people_alt_rounded, 'Contacts'),
  AppNavItem(AppNavKey.transactions, Icons.handshake_outlined, 'Transactions'),
  AppNavItem(AppNavKey.agency, Icons.business, 'Agence'),
  AppNavItem(AppNavKey.documents, Icons.description, 'Documents'),
  AppNavItem(AppNavKey.tools, Icons.build, 'Outils'),
];
