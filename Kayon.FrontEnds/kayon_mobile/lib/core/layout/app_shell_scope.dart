import 'package:flutter/material.dart';

class AppShellController {
  final ValueNotifier<Widget?> topBarOverride = ValueNotifier<Widget?>(null);

  void setTopBar(Widget? topBar) {
    topBarOverride.value = topBar;
  }

  void clearTopBar() {
    topBarOverride.value = null;
  }

  void dispose() {
    topBarOverride.dispose();
  }
}

class AppShellScope extends InheritedWidget {
  const AppShellScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final AppShellController controller;

  static AppShellController? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AppShellScope>()
        ?.controller;
  }

  @override
  bool updateShouldNotify(AppShellScope oldWidget) {
    return controller != oldWidget.controller;
  }
}
