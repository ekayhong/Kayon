import 'package:flutter/material.dart';

class AppShellController {
  final ValueNotifier<Widget?> topBarOverride = ValueNotifier<Widget?>(null);
  void Function(int index)? _onNavigateToIndex;

  void setTopBar(Widget? topBar) {
    topBarOverride.value = topBar;
  }

  void clearTopBar() {
    topBarOverride.value = null;
  }

  void bindNavigateToIndex(void Function(int index) handler) {
    _onNavigateToIndex = handler;
  }

  void clearNavigateToIndexHandler() {
    _onNavigateToIndex = null;
  }

  bool navigateToIndex(int index) {
    final handler = _onNavigateToIndex;
    if (handler == null) {
      return false;
    }
    handler(index);
    return true;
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
