import 'package:flutter/material.dart';
import 'donation_screen.dart';

// Écran de test pour accéder directement aux dons
// Utilise cette route dans ton app : '/donation-test'
class DonationTestScreen extends StatelessWidget {
  const DonationTestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DonationScreen();
  }
}
