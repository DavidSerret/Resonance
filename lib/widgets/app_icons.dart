import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum AppIconType { logo, collision, histogram }

/// Icons of the design that do not exist in the Flutter icon sets.
class AppIcon extends StatelessWidget {
  final AppIconType type;
  final double size;
  final Color? color;

  const AppIcon(this.type, {super.key, this.size = 20, this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _AppIconPainter(type, color ?? AppColors.of(context).accent),
    );
  }
}

class _AppIconPainter extends CustomPainter {
  final AppIconType type;
  final Color color;

  _AppIconPainter(this.type, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s / 2, s / 2);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (type) {
      case AppIconType.logo:
        canvas.drawCircle(center, s * 0.4, line);
        canvas.drawCircle(center, s * 0.14, Paint()..color = color);
        // Two crossed tracks through the centre.
        for (final angle in [-0.33, 1.16]) {
          final end = Offset.fromDirection(angle, s * 0.47);
          canvas.drawLine(center - end, center + end, line);
        }
      case AppIconType.collision:
        canvas.drawCircle(center, s * 0.14, line);
        for (var i = 0; i < 8; i++) {
          final angle = i * pi / 4;
          canvas.drawLine(
            center + Offset.fromDirection(angle, s * 0.3),
            center + Offset.fromDirection(angle, s * 0.46),
            line,
          );
        }
      case AppIconType.histogram:
        final axes = Path()
          ..moveTo(s * 0.06, s * 0.06)
          ..lineTo(s * 0.06, s * 0.92)
          ..lineTo(s * 0.95, s * 0.92);
        canvas.drawPath(axes, line);
        const tops = [0.55, 0.36, 0.16, 0.48];
        for (var i = 0; i < tops.length; i++) {
          final x = s * (0.27 + i * 0.2);
          canvas.drawLine(Offset(x, s * tops[i]), Offset(x, s * 0.72), line);
        }
    }
  }

  @override
  bool shouldRepaint(_AppIconPainter old) {
    return old.type != type || old.color != color;
  }
}
