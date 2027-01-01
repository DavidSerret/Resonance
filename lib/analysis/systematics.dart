import 'dart:math';

import 'mass_source.dart';
import 'peak_fit.dart';
import 'shapes.dart';

/// How much the mass moves when the choices of the fit change, in GeV.
class Systematics {
  final double window;
  final double binning;
  final double background;
  final double shape;

  const Systematics({
    required this.window,
    required this.binning,
    required this.background,
    required this.shape,
  });

  double get total => quadratureSum([window, binning, background, shape]);
}

// Way to add uncertainties that do not depend on each other.
double quadratureSum(List<double> values) {
  return sqrt(values.fold(0.0, (sum, v) => sum + v * v));
}

// The tail falling more slowly and faster than in the nominal fit (n = 4).
const List<double> _otherPowers = [2, 10];

double _gaussianShape(double x, double mass, double sigma, double alpha) {
  return gaussian(x, mass, sigma);
}

/// Repeats the fit with other choices. Each source counts with its largest
/// change of the mass. Returns null if one of the fits fails.
Systematics? massSystematics(PeakFit nominal, MassSource source) {
  final model = nominal.model;

  double? largestShift(List<PeakModel> variations) {
    var largest = 0.0;
    for (final variation in variations) {
      // It starts from the nominal tail, close to the answer.
      final mass = fitMass(
        variation,
        source.countsFor(variation),
        startAlpha: nominal.alpha?.value ?? 1.5,
      );
      if (mass == null) return null;
      largest = max(largest, (mass - nominal.mass.value).abs());
    }
    return largest;
  }

  // Each power has its own best alpha, also when alpha is fixed.
  PeakModel withPower(double n) {
    final variation = model.copyWith(
      signal: (x, mass, sigma, alpha) => crystalBall(x, mass, sigma, alpha, n),
    );
    if (model.hasFreeAlpha) return variation;
    final alpha = bestAlpha(variation, source.countsFor(variation));
    return variation.copyWith(fixedAlpha: alpha);
  }

  final window = largestShift([
    for (final (low, high) in model.otherWindows)
      model.copyWith(low: low, high: high),
  ]);
  final binning = largestShift([
    model.copyWith(binWidth: model.binWidth / 2),
    model.copyWith(binWidth: model.binWidth * 2),
  ]);
  final background = largestShift([model.copyWith(background: linear)]);
  final shape = largestShift([
    model.copyWith(signal: _gaussianShape, hasTail: false),
    if (model.hasTail)
      for (final n in _otherPowers) withPower(n),
  ]);

  if (window == null ||
      binning == null ||
      background == null ||
      shape == null) {
    return null;
  }
  return Systematics(
    window: window,
    binning: binning,
    background: background,
    shape: shape,
  );
}
