import 'package:flutter/material.dart';

/// Widget de base pour les écrans enfants du MainLayout
/// Gère l'AppBar et le contenu sans créer un Scaffold supplémentaire
///
/// Utilisation :
/// ```dart
/// ScreenBase(
///   title: 'Ma Page',
///   actions: [...],  // Actions optionnelles pour l'AppBar
///   body: MyContent(),
/// )
/// ```
class ScreenBase extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool centerTitle;
  final Color? backgroundColor;
  final Widget? floatingActionButton;

  const ScreenBase({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.bottom,
    this.centerTitle = false,
    this.backgroundColor,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            AppBar(
              title: Text(title),
              elevation: 0,
              actions: actions,
              bottom: bottom,
              centerTitle: centerTitle,
              backgroundColor: backgroundColor,
            ),
            Expanded(child: body),
          ],
        ),
        if (floatingActionButton != null)
          Positioned(bottom: 16, right: 16, child: floatingActionButton!),
      ],
    );
  }
}
