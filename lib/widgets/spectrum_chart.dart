import 'dart:math';

import 'package:flutter/material.dart';

import '../models/dimuon_histograms.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Draws the whole dimuon spectrum with both axes logarithmic.
class SpectrumPainter extends CustomPainter {
  final MassSpectrum spectrum;
  final AppColors colors;

  SpectrumPainter({required this.spectrum, required this.colors});

  // Name, mass in GeV, and where the label goes from the top of its peak.
  static const _peaks = [
    ('η', 0.548, Offset(0, -14)),
    ('ρ/ω', 0.78, Offset(-7, -24)),
    ('φ', 1.019, Offset(7, -14)),
    ('J/ψ', 3.097, Offset(0, -14)),
    ('ψ(2S)', 3.686, Offset(14, -14)),
    ('Υ(1S,2S,3S)', 9.46, Offset(12, -34)),
    ('Z', 91.19, Offset(0, -14)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(34, 24, size.width - 6, size.height - 40);
    final counts = spectrum.counts;

    // Powers of 10 of the axis. The labels need some space on top.
    final filled = counts.where((n) => n > 0);
    final bottom = (log(filled.reduce(min)) / ln10).floor();
    final top = log(filled.reduce(max)) / ln10 + 0.7;

    double xOf(double mass) {
      return plot.left + spectrum.position(mass) * plot.width;
    }

    double yOf(int count) {
      if (count == 0) return plot.bottom;
      final height = (log(count) / ln10 - bottom) / (top - bottom);
      return plot.bottom - height * plot.height;
    }

    final muted = AppText.tiny.copyWith(color: colors.textMuted);
    final grid = Paint()..color = colors.border;
    _text(canvas, 'Collisions', Offset.zero, muted);
    for (var power = bottom; power <= top; power++) {
      final value = pow(10, power).toInt();
      final y = yOf(value);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      _text(canvas, formatCompact(value), Offset(0, y - 6), muted);
    }
    for (final mass in [0.5, 1, 2, 5, 10, 20, 50, 100]) {
      final x = xOf(mass.toDouble());
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), grid);
      _text(
        canvas,
        formatNumber(mass.toDouble()),
        Offset(x, plot.bottom + 5),
        muted,
        centered: true,
      );
    }
    _text(
      canvas,
      'Mass (GeV)',
      Offset(plot.center.dx, plot.bottom + 21),
      muted,
      centered: true,
    );

    // One line through the middle of every bin, filled below.
    double middle(int bin) {
      return plot.left + (bin + 0.5) / counts.length * plot.width;
    }

    final line = Path()..moveTo(middle(0), yOf(counts.first));
    for (var bin = 1; bin < counts.length; bin++) {
      line.lineTo(middle(bin), yOf(counts[bin]));
    }
    final area = Path.from(line)
      ..lineTo(middle(counts.length - 1), plot.bottom)
      ..lineTo(middle(0), plot.bottom)
      ..close();
    canvas.drawPath(area, Paint()..color = colors.accentSoft);
    canvas.drawPath(
      line,
      Paint()
        ..color = colors.barPeak
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );

    final style = AppText.tiny.copyWith(
      color: colors.accent,
      fontWeight: FontWeight.w700,
    );
    final mark = Paint()..color = colors.accent;
    for (final (name, mass, offset) in _peaks) {
      // Highest bin close to the peak.
      final bin = (spectrum.position(mass) * counts.length).floor();
      final peak = counts.sublist(bin - 4, bin + 5).reduce(max);
      if (peak == 0) continue;
      final tip = Offset(xOf(mass), yOf(peak) - 3);
      final label = tip + offset;
      canvas.drawLine(tip, label + const Offset(0, 2), mark);
      _text(canvas, name, label - const Offset(0, 11), style, centered: true);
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
  bool shouldRepaint(SpectrumPainter old) {
    return old.spectrum != spectrum || old.colors != colors;
  }
}
