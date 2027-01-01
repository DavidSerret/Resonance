import 'dart:math';

import 'package:flutter/material.dart';

import '../analysis/peak_fit.dart';
import '../analysis/peak_measurements.dart';
import '../theme/app_theme.dart';

/// Bars with the resolution of the J/psi and the upsilon in each region of
/// the detector, in MeV.
class ResolutionPainter extends CustomPainter {
  final List<RegionFit> regions;
  final AppColors colors;

  ResolutionPainter({required this.regions, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(34, 20, size.width - 6, size.height - 20);

    // Lines every 50 MeV, up to the top of the tallest error bar.
    const step = 50;
    var highest = 1.0;
    for (final region in regions) {
      for (final fit in [region.jpsi, region.upsilon]) {
        if (!fit.isReliable) continue;
        highest = max(highest, (fit.sigma.value + fit.sigma.error) * 1000);
      }
    }
    final top = (highest / step).ceil() * step;
    double yOf(num mev) => plot.bottom - mev / top * plot.height;

    final muted = AppText.tiny.copyWith(color: colors.textMuted);
    final grid = Paint()..color = colors.border;
    _text(canvas, 'Resolution (MeV)', Offset.zero, muted);
    for (var value = 0; value <= top; value += step) {
      final y = yOf(value);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      _text(canvas, '$value', Offset(0, y - 6), muted);
    }

    final group = plot.width / regions.length;
    for (final (index, region) in regions.indexed) {
      final center = plot.left + (index + 0.5) * group;
      _bar(canvas, region.jpsi, center - 17, yOf, colors.barPeak);
      _bar(canvas, region.upsilon, center + 17, yOf, colors.bar);
      _text(
        canvas,
        region.region.label,
        Offset(center, plot.bottom + 5),
        muted,
        centered: true,
      );
    }
  }

  // Bar with its error bar. Nothing is drawn without a good fit.
  void _bar(
    Canvas canvas,
    PeakFit fit,
    double x,
    double Function(num) yOf,
    Color color,
  ) {
    if (!fit.isReliable) return;
    final value = fit.sigma.value * 1000;
    final error = fit.sigma.error * 1000;
    canvas.drawRect(
      Rect.fromLTRB(x - 14, yOf(value), x + 14, yOf(0)),
      Paint()..color = color,
    );
    canvas.drawLine(
      Offset(x, yOf(value - error)),
      Offset(x, yOf(value + error)),
      Paint()
        ..color = colors.text
        ..strokeWidth = 1.5,
    );
  }

  void _text(
    Canvas canvas,
    String text,
    Offset position,
    TextStyle style, {
    bool centered = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final shift = centered ? painter.width / 2 : 0.0;
    painter.paint(canvas, position - Offset(shift, 0));
    painter.dispose();
  }

  @override
  bool shouldRepaint(ResolutionPainter old) {
    return old.regions != regions || old.colors != colors;
  }
}
