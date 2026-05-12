import 'package:flutter/material.dart';
import 'dart:math' as math;

class DonutChart extends StatefulWidget {
  final List<ChartData> data;
  final double size;

  const DonutChart({super.key, required this.data, this.size = 200});

  @override
  State<DonutChart> createState() => _DonutChartState();
}

class _DonutChartState extends State<DonutChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _DonutChartPainter(
            data: widget.data,
            progress: _animation.value,
          ),
        );
      },
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<ChartData> data;
  final double progress;
  final List<TextPainter> _textPainters;

  _DonutChartPainter({required this.data, required this.progress})
      : _textPainters = data.map((item) {
          final tp = TextPainter(
            text: TextSpan(
              text: '${item.value.toInt()}',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          return tp;
        }).toList();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = radius * 0.3;

    double total = data.fold(0, (sum, item) => sum + item.value);
    double startAngle = -math.pi / 2;

    for (var i = 0; i < data.length; i++) {
      final item = data[i];
      final sweepAngle = (item.value / total) * 2 * math.pi * progress;

      final paint = Paint()
        ..color = item.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      if (item.value > 0 && progress > 0.5) {
        final middleAngle = startAngle + sweepAngle / 2;
        final labelRadius = radius - strokeWidth / 2;
        final labelX = center.dx + labelRadius * math.cos(middleAngle);
        final labelY = center.dy + labelRadius * math.sin(middleAngle);
        final tp = _textPainters[i];
        tp.paint(
          canvas,
          Offset(labelX - tp.width / 2, labelY - tp.height / 2),
        );
      }

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(_DonutChartPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class ChartData {
  final String label;
  final double value;
  final Color color;

  ChartData({required this.label, required this.value, required this.color});
}
