import 'dart:math';

import 'package:flutter/material.dart';

import '../models/collision.dart';
import '../theme/app_theme.dart';

/// Schematic drawing of the detector seen along the beam. Each muon leaves
/// the centre at its phi angle.
class DetectorPainter extends CustomPainter {
  final Collision collision;
  final AppColors colors;

  DetectorPainter({required this.collision, required this.colors});

  // Layers as a fraction of the outer radius.
  static const _rings = [0.18, 0.37, 0.54, 0.71];
  static const _dashedRing = 0.83;
  static const _trackLength = 0.88;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    // Leaves some space for the axes, which are longer than the radius.
    final radius = min(size.width, size.height) / 2 / 1.04;

    final line = Paint()
      ..color = colors.detectorLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, radius, Paint()..color = colors.detector);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = colors.border
        ..style = PaintingStyle.stroke,
    );
    for (final ring in _rings) {
      canvas.drawCircle(center, radius * ring, line);
    }
    _drawDashedRing(canvas, center, radius * _dashedRing, line);
    _drawAxesAndTicks(canvas, center, radius);

    _drawMuon(canvas, center, radius, collision.muon1);
    _drawMuon(canvas, center, radius, collision.muon2);

    // Collision point.
    canvas.drawCircle(center, 5.5, Paint()..color = colors.surface);
    canvas.drawCircle(center, 4, Paint()..color = colors.text);
  }

  void _drawDashedRing(Canvas canvas, Offset center, double r, Paint paint) {
    const dashes = 90;
    const step = 2 * pi / dashes;
    final rect = Rect.fromCircle(center: center, radius: r);
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * step, step / 2, false, paint);
    }
  }

  void _drawAxesAndTicks(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = colors.bar
      ..strokeWidth = 0.8;

    // Dashed axes, a bit longer than the radius.
    final length = radius * 1.04;
    for (var d = -length; d < length; d += 7) {
      final end = min(d + 3.5, length);
      canvas.drawLine(center + Offset(d, 0), center + Offset(end, 0), paint);
      canvas.drawLine(center + Offset(0, d), center + Offset(0, end), paint);
    }

    // One tick every 10 degrees, longer every 30.
    for (var degrees = 0; degrees < 360; degrees += 10) {
      final angle = degrees * pi / 180;
      final inner = degrees % 30 == 0 ? 0.92 : 0.96;
      canvas.drawLine(
        center + Offset.fromDirection(angle, radius * inner),
        center + Offset.fromDirection(angle, radius * 0.99),
        paint,
      );
    }
  }

  void _drawMuon(Canvas canvas, Offset center, double radius, Muon muon) {
    final positive = muon.charge > 0;
    final color = positive ? colors.positiveTrack : colors.negativeTrack;

    // On screen y grows downwards, so phi changes sign.
    final angle = -muon.phi;
    final end = center + Offset.fromDirection(angle, radius * _trackLength);

    canvas.drawLine(
      center,
      end,
      Paint()
        ..color = color
        ..strokeWidth = 3.5,
    );

    // Hits where the track crosses the layers.
    for (final ring in _rings.skip(1)) {
      final hit = center + Offset.fromDirection(angle, radius * ring);
      canvas.drawCircle(hit, 3.8, Paint()..color = color);
      canvas.drawCircle(hit, 2.2, Paint()..color = colors.surface);
    }
    canvas.drawCircle(end, 5, Paint()..color = colors.surface);
    canvas.drawCircle(end, 3.6, Paint()..color = color);

    final label = TextPainter(
      text: TextSpan(
        text: positive ? 'μ⁺' : 'μ⁻',
        style: AppText.cardTitle.copyWith(
          color: positive ? colors.positive : colors.negative,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final position = end + Offset.fromDirection(angle, 17);
    label.paint(canvas, position - label.size.center(Offset.zero));
    label.dispose();
  }

  @override
  bool shouldRepaint(DetectorPainter old) {
    return old.collision != collision || old.colors != colors;
  }
}
