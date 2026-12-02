import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A compass card with north at the top and an arrow pointing to the Qibla.
class QiblaCompass extends StatelessWidget {
  const QiblaCompass({super.key, required this.bearing, this.size = 132});

  final double bearing;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Qibla is ${bearing.toStringAsFixed(0)} degrees from north',
      child: CustomPaint(
        size: Size.square(size),
        painter: _CompassPainter(
          bearing: bearing,
          ring: scheme.outlineVariant,
          text: scheme.onSurfaceVariant,
          arrow: scheme.primary,
        ),
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter({required this.bearing, required this.ring, required this.text, required this.arrow});

  final double bearing;
  final Color ring;
  final Color text;
  final Color arrow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 2;
    final ringPaint = Paint()
      ..color = ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, ringPaint);

    for (var i = 0; i < 360; i += 30) {
      final a = i * math.pi / 180;
      final inner = radius - (i % 90 == 0 ? 10 : 5);
      canvas.drawLine(
        center + Offset(math.sin(a), -math.cos(a)) * inner,
        center + Offset(math.sin(a), -math.cos(a)) * radius,
        ringPaint,
      );
    }

    const labels = {'N': 0.0, 'E': 90.0, 'S': 180.0, 'W': 270.0};
    labels.forEach((label, deg) {
      final a = deg * math.pi / 180;
      final tp = TextPainter(
        text: TextSpan(text: label, style: TextStyle(color: text, fontSize: 11, fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
      )..layout();
      final pos = center + Offset(math.sin(a), -math.cos(a)) * (radius - 20);
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    });

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(bearing * math.pi / 180);
    final arrowPaint = Paint()..color = arrow;
    final path = Path()
      ..moveTo(0, -radius + 26)
      ..lineTo(9, 6)
      ..lineTo(0, 0)
      ..lineTo(-9, 6)
      ..close();
    canvas.drawPath(path, arrowPaint);
    canvas.drawCircle(Offset.zero, 4, arrowPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CompassPainter old) =>
      old.bearing != bearing || old.ring != ring || old.text != text || old.arrow != arrow;
}
