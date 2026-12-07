import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class FocusRing extends StatelessWidget {
  const FocusRing({
    required this.progress,
    required this.label,
    super.key,
  });

  final double progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SizedBox(
      width: 260,
      height: 260,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress,
          color: scheme.primary,
          track: scheme.surfaceContainerHighest,
        ),
        child: Center(
          child: Text(label, style: theme.textTheme.displayMedium),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide / 2) - stroke;
    final bounds = Rect.fromCircle(center: center, radius: radius);
    final background = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    final foreground = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;

    canvas
      ..drawArc(bounds, 0, math.pi * 2, false, background)
      ..drawArc(
        bounds,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        foreground,
      );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.track != track;
  }
}
