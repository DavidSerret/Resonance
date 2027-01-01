import 'dart:math';

import 'package:flutter/material.dart';

import '../analysis/peak_fit.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// Draws the data of one peak with its error bars and the fitted curves, on
/// a linear scale.
class PeakPainter extends CustomPainter {
  final PeakFit fit;
  final AppColors colors;

  PeakPainter({required this.fit, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final model = fit.model;
    final plot = Rect.fromLTRB(34, 20, size.width - 6, size.height - 34);

    // Enough height for the tallest error bar.
    final highest = fit.counts.map((n) => n + sqrt(n)).reduce(max);
    final step = _niceStep(highest / 4);
    final top = (highest / step).ceil() * step;

    double xOf(double mass) {
      return plot.left +
          (mass - model.low) / (model.high - model.low) * plot.width;
    }

    double yOf(num count) => plot.bottom - count / top * plot.height;

    final muted = AppText.tiny.copyWith(color: colors.textMuted);
    final grid = Paint()..color = colors.border;
    _text(
      canvas,
      'Collisions / ${formatNumber(model.binWidth)} GeV',
      Offset.zero,
      muted,
    );
    for (var value = 0; value <= top; value += step) {
      final y = yOf(value);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      _text(canvas, formatCompact(value), Offset(0, y - 6), muted);
    }
    for (var i = 0; i <= 4; i++) {
      final mass = model.low + (model.high - model.low) * i / 4;
      _text(
        canvas,
        formatNumber(mass),
        Offset(xOf(mass), plot.bottom + 5),
        muted,
        centered: true,
      );
    }
    _text(
      canvas,
      'Mass (GeV)',
      Offset(plot.center.dx, plot.bottom + 19),
      muted,
      centered: true,
    );

    final line = Paint()
      ..color = colors.barPeak
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    _curve(canvas, plot, fit.backgroundCurve, yOf, line, dashed: true);
    _curve(canvas, plot, fit.totalCurve, yOf, line);

    // Data: a point in the middle of each bin. The uncertainty of a count n
    // is its square root.
    final data = Paint()
      ..color = colors.text
      ..strokeWidth = 1;
    for (final (bin, n) in fit.counts.indexed) {
      final x = xOf(model.low + (bin + 0.5) * model.binWidth);
      canvas.drawLine(
        Offset(x, yOf(n - sqrt(n))),
        Offset(x, yOf(n + sqrt(n))),
        data,
      );
      canvas.drawCircle(Offset(x, yOf(n)), 1.6, data);
    }
  }

  void _curve(
    Canvas canvas,
    Rect plot,
    List<double> values,
    double Function(num) yOf,
    Paint paint, {
    bool dashed = false,
  }) {
    Offset point(int i) {
      return Offset(
        plot.left + plot.width * i / (values.length - 1),
        yOf(values[i]),
      );
    }

    final path = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < values.length; i++) {
      // For the dashed line, 4 pieces are drawn and 3 are skipped.
      if (dashed && i % 7 > 4) {
        path.moveTo(point(i).dx, point(i).dy);
      } else {
        path.lineTo(point(i).dx, point(i).dy);
      }
    }
    canvas.drawPath(path, paint);
  }

  // Rounds up to 1, 2 or 5 followed by zeros, for a clean axis.
  int _niceStep(double value) {
    var power = 1;
    while (true) {
      for (final digit in [1, 2, 5]) {
        if (digit * power >= value) return digit * power;
      }
      power *= 10;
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
  bool shouldRepaint(PeakPainter old) {
    return old.fit != fit || old.colors != colors;
  }
}
