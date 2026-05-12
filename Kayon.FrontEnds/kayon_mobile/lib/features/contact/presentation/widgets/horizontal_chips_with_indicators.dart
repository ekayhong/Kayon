import 'package:flutter/material.dart';

class HorizontalChipsWithIndicators extends StatefulWidget {
  const HorizontalChipsWithIndicators({
    super.key,
    required this.children,
    this.height = 44,
  });

  final List<Widget> children;
  final double height;

  @override
  State<HorizontalChipsWithIndicators> createState() =>
      _HorizontalChipsWithIndicatorsState();
}

class _HorizontalChipsWithIndicatorsState
    extends State<HorizontalChipsWithIndicators> {
  final ScrollController _scrollController = ScrollController();
  bool _showLeftIndicator = false;
  bool _showRightIndicator = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateIndicators);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicators());
  }

  @override
  void didUpdateWidget(covariant HorizontalChipsWithIndicators oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicators());
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateIndicators)
      ..dispose();
    super.dispose();
  }

  void _updateIndicators() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;
    final nextShowLeft = position.pixels > 4;
    final nextShowRight = position.pixels < position.maxScrollExtent - 4;

    if (nextShowLeft != _showLeftIndicator ||
        nextShowRight != _showRightIndicator) {
      setState(() {
        _showLeftIndicator = nextShowLeft;
        _showRightIndicator = nextShowRight;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          ListView.separated(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(right: 44),
            itemBuilder: (context, index) => widget.children[index],
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemCount: widget.children.length,
          ),
          if (_showLeftIndicator)
            _ScrollIndicatorOverlay(
              alignment: Alignment.centerLeft,
              icon: Icons.chevron_left_rounded,
              colorScheme: colorScheme,
            ),
          if (_showRightIndicator)
            _ScrollIndicatorOverlay(
              alignment: Alignment.centerRight,
              icon: Icons.chevron_right_rounded,
              colorScheme: colorScheme,
            ),
        ],
      ),
    );
  }
}

class _ScrollIndicatorOverlay extends StatelessWidget {
  const _ScrollIndicatorOverlay({
    required this.alignment,
    required this.icon,
    required this.colorScheme,
  });

  final Alignment alignment;
  final IconData icon;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final isLeft = alignment == Alignment.centerLeft;

    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: Container(
          width: 48,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: isLeft ? Alignment.centerRight : Alignment.centerLeft,
              end: isLeft ? Alignment.centerLeft : Alignment.centerRight,
              colors: [
                colorScheme.surface.withValues(alpha: 0.0),
                colorScheme.surface,
              ],
            ),
          ),
          child: Align(
            alignment: alignment,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: colorScheme.surface.withValues(alpha: 0.96),
                shape: BoxShape.circle,
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Icon(icon, size: 18, color: colorScheme.primary),
            ),
          ),
        ),
      ),
    );
  }
}
