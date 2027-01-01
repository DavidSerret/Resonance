import 'dart:math';

import 'chi_square.dart';
import 'nelder_mead.dart';
import 'shapes.dart';

/// Shape of a signal for a peak mass, a detector resolution (sigma) and the
/// start of its tail (alpha). Shapes without a tail ignore alpha.
typedef SignalShape = double Function(
  double x,
  double mass,
  double sigma,
  double alpha,
);

/// Shape of the background from the start of the window.
typedef BackgroundShape = double Function(double x, double start, double slope);

/// What is fitted: a mass window, its bins, and the shapes of the signal
/// and the background.
class PeakModel {
  final String name;
  final double low; // GeV
  final double high;
  final double binWidth;
  final List<(double, double)> otherWindows; // for the systematics
  final SignalShape signal;
  final bool hasTail;
  final double? fixedAlpha; // null if the fit has to find alpha
  final BackgroundShape background;
  // Mass of each signal minus the mass of the first one.
  final List<double> offsets;
  final List<String> signalNames;
  final double pdgMass; // only to compare, the fit does not use it
  final double startSigma;

  const PeakModel({
    required this.name,
    required this.low,
    required this.high,
    required this.binWidth,
    required this.otherWindows,
    required this.signal,
    this.hasTail = false,
    this.fixedAlpha,
    this.background = exponential,
    this.offsets = const [0],
    required this.signalNames,
    required this.pdgMass,
    required this.startSigma,
  });

  // The same model with something changed.
  PeakModel copyWith({
    double? low,
    double? high,
    double? binWidth,
    SignalShape? signal,
    bool? hasTail,
    double? fixedAlpha,
    BackgroundShape? background,
  }) {
    return PeakModel(
      name: name,
      low: low ?? this.low,
      high: high ?? this.high,
      binWidth: binWidth ?? this.binWidth,
      otherWindows: otherWindows,
      signal: signal ?? this.signal,
      hasTail: hasTail ?? this.hasTail,
      fixedAlpha: fixedAlpha ?? this.fixedAlpha,
      background: background ?? this.background,
      offsets: offsets,
      signalNames: signalNames,
      pdgMass: pdgMass,
      startSigma: startSigma,
    );
  }

  bool get hasFreeAlpha => hasTail && fixedAlpha == null;

  int get binCount => ((high - low) / binWidth).round();

  List<int> fillBins(Iterable<double> masses) {
    final counts = List<int>.filled(binCount, 0);
    for (final mass in masses) {
      if (mass < low || mass >= high) continue;
      final bin = ((mass - low) / binWidth).floor();
      counts[min(bin, binCount - 1)]++;
    }
    return counts;
  }
}

/// A fitted value with its uncertainty.
class Measured {
  final double value;
  final double error;

  const Measured(this.value, this.error);

  // Distance to a reference, counted in uncertainties.
  double pull(double reference) => (value - reference) / error;
}

/// Result of a fit, with everything the chart needs.
class PeakFit {
  final PeakModel model;
  final List<int> counts;
  final Measured mass;
  final Measured sigma;
  final Measured? alpha; // null without a tail, with error 0 if it is fixed
  final List<Measured> yields; // collisions in each signal
  final double deviance; // like a chi-square, but for Poisson counts
  final int degreesOfFreedom;
  final bool converged;

  // Used when there is too little data to try a fit.
  const PeakFit.empty(this.model, this.counts)
    : mass = const Measured(double.nan, double.nan),
      sigma = const Measured(double.nan, double.nan),
      alpha = null,
      yields = const [],
      deviance = double.nan,
      degreesOfFreedom = 0,
      converged = false,
      totalCurve = const [],
      backgroundCurve = const [];

  // The peak must be clearly there: at least 5 uncertainties above zero, the
  // usual rule to claim a discovery.
  bool get isReliable =>
      converged && yields.first.value >= 5 * yields.first.error;

  double get pValue => chiSquarePValue(deviance, degreesOfFreedom);

  // With a p-value this small the shape is wrong, and the uncertainties mean
  // little because they assume that it is right.
  bool get isTooSimple => pValue < 0.001;

  // Curves in collisions per bin, at equally spaced masses of the window.
  final List<double> totalCurve;
  final List<double> backgroundCurve;

  const PeakFit({
    required this.model,
    required this.counts,
    required this.mass,
    required this.sigma,
    required this.alpha,
    required this.yields,
    required this.deviance,
    required this.degreesOfFreedom,
    required this.converged,
    required this.totalCurve,
    required this.backgroundCurve,
  });
}

// Order of the parameters. The number of collisions of each signal follows,
// and alpha is the last one if it is free.
const int _mass = 0;
const int _sigma = 1;
const int _slope = 2;
const int _background = 3;
const int _firstSignal = 4;

double _alpha(PeakModel model, List<double> p) {
  return model.hasFreeAlpha ? p.last : model.fixedAlpha ?? 0;
}

// The uncertainty of N collisions is at least sqrt(N), so a peak with fewer
// than 25 can never be 5 uncertainties above zero.
const int _minCollisions = 25;

/// Binned maximum likelihood fit with Poisson statistics.
///
/// With few collisions the tail can be impossible to measure: alpha has a
/// huge error, or it depends on where the search starts. Then alpha is fixed
/// to the value that describes the data best.
PeakFit fitPeak(PeakModel model, List<int> counts) {
  final total = counts.fold(0, (sum, n) => sum + n);
  if (total < _minCollisions) return PeakFit.empty(model, counts);

  if (!model.hasFreeAlpha) return _fit(model, counts);
  final fit = _fit(model, counts, startAlpha: 1);
  final other = _fit(model, counts, startAlpha: 2);
  final alpha = fit.alpha!;
  final agree = (alpha.value - other.alpha!.value).abs() < alpha.error;
  if (fit.converged && agree && alpha.error < alpha.value / 2) return fit;
  return _fit(model.copyWith(fixedAlpha: bestAlpha(model, counts)), counts);
}

/// Most likely alpha between 0.8 and 3. It tries steps of 0.1, and then the
/// two values at 0.05 from the best one.
double bestAlpha(PeakModel model, List<int> counts) {
  var best = 0;
  var lowest = double.infinity;
  // Each fit starts from the last one, which is very close. It needs less
  // precision than the final fit, because it only compares values.
  List<double>? last;
  // The steps are whole numbers of 0.05, to avoid rounding.
  void tryStep(int step) {
    final alpha = step / 20;
    final fixed = model.copyWith(fixedAlpha: alpha);
    final minimum = _findMinimum(fixed, counts, alpha, near: last).minimum;
    last = minimum.point;
    if (minimum.value < lowest) {
      lowest = minimum.value;
      best = step;
    }
  }

  for (var step = 16; step <= 60; step += 2) {
    tryStep(step);
  }
  final coarse = best;
  for (final step in [coarse - 1, coarse + 1]) {
    if (step >= 16 && step <= 60) tryStep(step);
  }
  return best / 20;
}

PeakFit _fit(PeakModel model, List<int> counts, {double startAlpha = 1.5}) {
  final signalCount = model.offsets.length;
  final (:minimum, :steps) = _findMinimum(model, counts, startAlpha);
  final p = minimum.point;
  final errors = _errors(
    (p) => _negativeLogLikelihood(model, counts, p),
    minimum,
    steps,
  );
  Measured measured(int i) => Measured(p[i], errors?[i] ?? double.nan);

  final fixedAlpha = model.hasTail ? Measured(_alpha(model, p), 0) : null;

  const curvePoints = 300;
  final curves = _curves(model, p, curvePoints);
  return PeakFit(
    model: model,
    counts: counts,
    mass: measured(_mass),
    sigma: measured(_sigma),
    alpha: model.hasFreeAlpha ? measured(p.length - 1) : fixedAlpha,
    yields: [for (var i = 0; i < signalCount; i++) measured(_firstSignal + i)],
    deviance: 2 * minimum.value,
    degreesOfFreedom: counts.length - p.length,
    converged: minimum.converged && errors != null,
    totalCurve: curves.total,
    backgroundCurve: curves.background,
  );
}

/// Only the mass, without uncertainties. Null if the fit does not converge.
double? fitMass(PeakModel model, List<int> counts, {double startAlpha = 1.5}) {
  final minimum = _findMinimum(model, counts, startAlpha).minimum;
  return minimum.converged ? minimum.point[_mass] : null;
}

({Minimum minimum, List<double> steps}) _findMinimum(
  PeakModel model,
  List<int> counts,
  double startAlpha, { // not used if alpha is fixed
  List<double>? near, // a point close to the minimum, if there is one
}) {
  final total = counts.fold(0, (sum, n) => sum + n).toDouble();
  final signalCount = model.offsets.length;

  // First guess: the peak is at the tallest bin, half of the collisions are
  // background and half are signal.
  final tallest = counts.indexOf(counts.reduce(max));
  final window = model.high - model.low;
  final start = [
    model.low + (tallest + 0.5) * model.binWidth,
    model.startSigma,
    0.5 / window,
    total / 2,
    for (var i = 0; i < signalCount; i++) total / 2 / signalCount,
    if (model.hasFreeAlpha) startAlpha,
  ];
  final steps = [
    model.startSigma / 2,
    model.startSigma / 4,
    0.5 / window,
    total / 10,
    for (var i = 0; i < signalCount; i++) total / 10 / signalCount,
    if (model.hasFreeAlpha) 0.3,
  ];
  final minimum = minimize(
    (p) => _negativeLogLikelihood(model, counts, p),
    near ?? start,
    near == null ? steps : [for (final step in steps) step / 10],
    tolerance: near == null ? 1e-9 : 1e-6,
  );
  return (minimum: minimum, steps: steps);
}

// -log L for Poisson counts: the sum of mu - n + n log(n / mu). The terms
// that only depend on n do not move the minimum, they make a perfect fit 0.
double _negativeLogLikelihood(
  PeakModel model,
  List<int> counts,
  List<double> p,
) {
  if (p[_sigma] <= 0) return double.infinity;
  final alpha = _alpha(model, p);
  if (model.hasFreeAlpha && alpha <= 0) return double.infinity;

  final expected = List<double>.filled(counts.length, 0);
  void add(double Function(double) shape, double collisions) {
    final areas = _binAreas(model, shape);
    final sum = areas.fold(0.0, (a, b) => a + b);
    for (var i = 0; i < areas.length; i++) {
      expected[i] += collisions * areas[i] / sum;
    }
  }

  add((x) => model.background(x, model.low, p[_slope]), p[_background]);
  for (var i = 0; i < model.offsets.length; i++) {
    add(
      (x) => model.signal(x, p[_mass] + model.offsets[i], p[_sigma], alpha),
      p[_firstSignal + i],
    );
  }

  var result = 0.0;
  for (var i = 0; i < counts.length; i++) {
    final mu = expected[i];
    final n = counts[i];
    // Negative predictions are impossible. The ! also rejects NaN.
    if (!(mu > 0)) return double.infinity;
    result += mu - n;
    if (n > 0) result += n * log(n / mu);
  }
  return result;
}

// Area of a shape in every bin, with Simpson's rule. Using only the centre of
// the bin would make the peak look wider than it is.
List<double> _binAreas(PeakModel model, double Function(double) shape) {
  final width = model.binWidth;
  final areas = <double>[];
  var left = shape(model.low);
  for (var i = 0; i < model.binCount; i++) {
    final start = model.low + i * width;
    final right = shape(start + width);
    areas.add(width / 6 * (left + 4 * shape(start + width / 2) + right));
    left = right;
  }
  return areas;
}

// Uncertainties: square root of the diagonal of the inverse Hessian. Returns
// null if the point found is not a real minimum.
List<double>? _errors(
  double Function(List<double>) f,
  Minimum minimum,
  List<double> steps,
) {
  final p = minimum.point;
  final n = p.length;

  double at(int i, double di, [int j = 0, double dj = 0]) {
    final q = List.of(p);
    q[i] += di;
    q[j] += dj;
    return f(q);
  }

  // Step where -log L grows by about 0.1. Smaller steps suffer from rounding
  // and bigger ones leave the region that looks like a parabola.
  final h = <double>[];
  for (var i = 0; i < n; i++) {
    var step = steps[i] / 10;
    for (var k = 0; k < 20; k++) {
      final rise = (at(i, step) + at(i, -step)) / 2 - minimum.value;
      if (rise.isFinite && rise > 0.05 && rise < 0.2) break;
      if (rise.isFinite && rise > 0) {
        step *= sqrt(0.1 / rise).clamp(0.1, 10);
      } else {
        step *= rise.isFinite ? 10 : 0.1;
      }
    }
    h.add(step);
  }

  // Second derivatives from differences.
  final hessian = [for (var i = 0; i < n; i++) List<double>.filled(n, 0)];
  for (var i = 0; i < n; i++) {
    hessian[i][i] =
        (at(i, h[i]) - 2 * minimum.value + at(i, -h[i])) / (h[i] * h[i]);
    for (var j = 0; j < i; j++) {
      final value =
          (at(i, h[i], j, h[j]) -
              at(i, h[i], j, -h[j]) -
              at(i, -h[i], j, h[j]) +
              at(i, -h[i], j, -h[j])) /
          (4 * h[i] * h[j]);
      hessian[i][j] = value;
      hessian[j][i] = value;
    }
  }

  final covariance = _inverse(hessian);
  if (covariance == null) return null;
  final variances = [for (var i = 0; i < n; i++) covariance[i][i]];
  if (variances.any((v) => !v.isFinite || v <= 0)) return null;
  return [for (final v in variances) sqrt(v)];
}

// Gauss-Jordan elimination. Returns null if there is no inverse.
List<List<double>>? _inverse(List<List<double>> matrix) {
  final n = matrix.length;
  // The matrix with the identity on its right.
  final rows = [
    for (var i = 0; i < n; i++)
      [...matrix[i], for (var j = 0; j < n; j++) i == j ? 1.0 : 0.0],
  ];
  for (var col = 0; col < n; col++) {
    // At a minimum every pivot is positive.
    final pivot = rows[col][col];
    if (!pivot.isFinite || pivot <= 0) return null;
    for (var j = 0; j < 2 * n; j++) {
      rows[col][j] /= pivot;
    }
    for (var i = 0; i < n; i++) {
      if (i == col) continue;
      final factor = rows[i][col];
      for (var j = 0; j < 2 * n; j++) {
        rows[i][j] -= factor * rows[col][j];
      }
    }
  }
  return [for (final row in rows) row.sublist(n)];
}

({List<double> total, List<double> background}) _curves(
  PeakModel model,
  List<double> p,
  int points,
) {
  final alpha = _alpha(model, p);
  final total = List<double>.filled(points + 1, 0);
  List<double> add(double Function(double) shape, double collisions) {
    final sum = _binAreas(model, shape).fold(0.0, (a, b) => a + b);
    final curve = [
      for (var i = 0; i <= points; i++)
        collisions *
            model.binWidth /
            sum *
            shape(model.low + (model.high - model.low) * i / points),
    ];
    for (var i = 0; i <= points; i++) {
      total[i] += curve[i];
    }
    return curve;
  }

  final background = add(
    (x) => model.background(x, model.low, p[_slope]),
    p[_background],
  );
  for (var i = 0; i < model.offsets.length; i++) {
    add(
      (x) => model.signal(x, p[_mass] + model.offsets[i], p[_sigma], alpha),
      p[_firstSignal + i],
    );
  }
  return (total: total, background: background);
}
