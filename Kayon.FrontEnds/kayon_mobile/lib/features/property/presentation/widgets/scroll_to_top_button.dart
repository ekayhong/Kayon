import 'package:flutter/material.dart';

class ScrollToTopButton extends StatelessWidget {
  final ScrollController scrollController;
  final ValueNotifier<bool> showNotifier;

  const ScrollToTopButton({
    super.key,
    required this.scrollController,
    required this.showNotifier,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: showNotifier,
      builder: (context, show, child) {
        if (!show) return SizedBox.shrink();
        return FloatingActionButton(
          mini: true,
          onPressed: () {
            scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
            );
          },
          child: const Icon(Icons.arrow_upward),
        );
      },
    );
  }
}
