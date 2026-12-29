import 'dart:math';

import 'package:flutter/material.dart';

import '../models/mass_histogram.dart';
import '../models/resonance.dart';
import '../theme/app_theme.dart';

/// Draws the mass histogram with a logarithmic vertical axis.
class HistogramPainter extends CustomPainter {
  final MassHistogram histogram;
  final AppColors colors;

  HistogramPainter({required this.histogram, required this.colors});

  // The axis goes from 1 to 10,000: log10(10,000) = 4.
  static const _maxLog = 4;

  // Where each particle name goes, measured from the top of its peak.
  static const _labelOffsets = [
    Offset(22, -24),
    Offset(26, -36),
    Offset(-4, -54),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Space for the numbers on the left and at the bottom.
    final plot = Rect.fromLTRB(34, 24, size.width - 6, size.height - 40);

    double xOf(double mass) {
      const range = MassHistogram.maxMass - MassHistogram.minMass;
      return plot.left + (mass - MassHistogram.minMass) / range * plot.width;
    }

    // log10(count) decides the height, so 1, 10, 100 and 1000 are equally
    // spaced.
    double yOf(num count) {
      final log10 = log(count) / ln10;
      return plot.bottom - log10 / _maxLog * plot.height;
    }

    final muted = AppText.tiny.copyWith(color: colors.textMuted);
    _text(canvas, 'Collisions', const Offset(0, 0), muted);

    // Horizontal lines and their numbers.
    final grid = Paint()..color = colors.border;
    for (final (value, label) in [
      (1, '1'),
      (10, '10'),
      (100, '100'),
      (1000, '1k'),
      (10000, '10k'),
    ]) {
      final y = yOf(value);
      _text(canvas, label, Offset(0, y - 6), muted);
      if (value > 1) {
        _dashedLine(canvas, Offset(plot.left, y), Offset(plot.right, y), grid);
      }
    }
    canvas.drawLine(plot.topLeft, plot.bottomLeft, grid);
    canvas.drawLine(plot.bottomLeft, plot.bottomRight, grid);

    // Bars.
    final width = plot.width / MassHistogram.binCount;
    for (var bin = 0; bin < histogram.counts.length; bin++) {
      final count = histogram.counts[bin];
      if (count == 0) continue;
      final mass = MassHistogram.binStart(bin);
      final isPeak = resonances.any((r) => r.contains(mass));
      // log(1) is 0, so a single collision still gets a 1 point bar.
      final top = min(yOf(count), plot.bottom - 1);
      canvas.drawRect(
        Rect.fromLTRB(xOf(mass), top, xOf(mass) + width * 0.85, plot.bottom),
        Paint()..color = isPeak ? colors.barPeak : colors.bar,
      );
    }

    // Mass axis.
    for (final mass in [2, 20, 40, 60, 80, 100, 110]) {
      final x = xOf(mass.toDouble());
      _text(canvas, '$mass', Offset(x, plot.bottom + 5), muted, centered: true);
    }
    _text(
      canvas,
      'Mass (GeV)',
      Offset(plot.center.dx, plot.bottom + 21),
      muted,
      centered: true,
    );

    for (var i = 0; i < resonances.length; i++) {
      _drawPeakLabel(canvas, resonances[i], _labelOffsets[i], xOf, yOf);
    }
  }

  // Dot on the highest bar of the region, joined to the particle name.
  void _drawPeakLabel(
    Canvas canvas,
    Resonance resonance,
    Offset labelOffset,
    double Function(double) xOf,
    double Function(num) yOf,
  ) {
    var best = -1;
    for (var bin = 0; bin < histogram.counts.length; bin++) {
      if (!resonance.contains(MassHistogram.binStart(bin))) continue;
      if (histogram.counts[bin] == 0) continue;
      if (best == -1 || histogram.counts[bin] > histogram.counts[best]) {
        best = bin;
      }
    }
    if (best == -1) return; // nothing there yet

    final middle = MassHistogram.binStart(best) + MassHistogram.binWidth / 2;
    final dot = Offset(xOf(middle), yOf(histogram.counts[best]) - 4);
    final label = dot + labelOffset;
    final paint = Paint()..color = colors.accent;

    canvas.drawCircle(dot, 2.2, paint);
    _dashedLine(canvas, dot, label + const Offset(0, 6), paint);
    _text(
      canvas,
      resonance.name,
      label - const Offset(0, 7),
      AppText.badge.copyWith(color: colors.accent),
      centered: true,
    );
  }

  void _dashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    final length = (end - start).distance;
    final direction = (end - start) / length;
    for (var d = 0.0; d < length; d += 6) {
      canvas.drawLine(
        start + direction * d,
        start + direction * min(d + 3.5, length),
        paint,
      );
    }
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
  bool shouldRepaint(HistogramPainter old) {
    return old.histogram != histogram || old.colors != colors;
  }
}
