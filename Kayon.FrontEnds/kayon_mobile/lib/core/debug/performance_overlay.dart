import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class PerformanceOverlay extends StatefulWidget {
  final Widget child;
  final String componentName;

  const PerformanceOverlay({
    super.key,
    required this.child,
    required this.componentName,
  });

  @override
  State<PerformanceOverlay> createState() => _PerformanceOverlayState();
}

class _PerformanceOverlayState extends State<PerformanceOverlay> {
  final Stopwatch _stopwatch = Stopwatch();
  int _buildCount = 0;
  Offset? _overlayPosition;

  static const double _overlayPadding = 8;
  static const double _overlayMaxWidth = 240;

  @override
  void initState() {
    super.initState();
    _stopwatch.start();
  }

  @override
  Widget build(BuildContext context) {
    _buildCount++;
    final elapsed = _stopwatch.elapsedMilliseconds;
    final label = '${widget.componentName}: ${elapsed}ms (${_buildCount}x)';

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxLeft =
            (constraints.maxWidth - _overlayMaxWidth - _overlayPadding).clamp(
              _overlayPadding,
              double.infinity,
            );
        final maxTop = (constraints.maxHeight - 40 - _overlayPadding).clamp(
          _overlayPadding,
          double.infinity,
        );

        _overlayPosition ??= Offset(maxLeft, _overlayPadding);

        final currentPosition = Offset(
          _overlayPosition!.dx.clamp(_overlayPadding, maxLeft),
          _overlayPosition!.dy.clamp(_overlayPadding, maxTop),
        );
        _overlayPosition = currentPosition;

        return Stack(
          children: [
            widget.child,
            if (kDebugMode)
              Positioned(
                left: currentPosition.dx,
                top: currentPosition.dy,
                child: GestureDetector(
                  onPanUpdate: (details) {
                    setState(() {
                      _overlayPosition = Offset(
                        (_overlayPosition!.dx + details.delta.dx).clamp(
                          _overlayPadding,
                          maxLeft,
                        ),
                        (_overlayPosition!.dy + details.delta.dy).clamp(
                          _overlayPadding,
                          maxTop,
                        ),
                      );
                    });
                  },
                  child: MouseRegion(
                    cursor: SystemMouseCursors.move,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _overlayMaxWidth,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.drag_indicator,
                              size: 14,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _stopwatch.stop();
    super.dispose();
  }
}
