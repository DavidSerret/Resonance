import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:resonance/analysis/chi_square.dart';
import 'package:resonance/analysis/pdg.dart';
import 'package:resonance/analysis/peak_fit.dart';
import 'package:resonance/analysis/peak_measurements.dart';
import 'package:resonance/analysis/shapes.dart';
import 'package:resonance/data/collision_loader.dart';

/// Invents collisions with known values (toy Monte Carlo), to check that the
/// fit finds them again.
class Toy {
  final Random random;

  Toy(int seed) : random = Random(seed);

  // Box-Muller method: two uniform numbers give a Gaussian one.
  double gauss(double mean, double sigma) {
    final radius = sqrt(-2 * log(1 - random.nextDouble()));
    return mean + sigma * radius * cos(2 * pi * random.nextDouble());
  }

  // Inverse of the cumulative Breit-Wigner, which is a tangent.
  double breitWigner(double mean, double width) {
    return mean + width / 2 * tan(pi * (random.nextDouble() - 0.5));
  }

  // Crystal Ball with n = 4. A random mass is kept with a probability equal
  // to the height of the peak there.
  double tailedPeak(PeakModel model, double mean, double sigma, double alpha) {
    while (true) {
      final x = model.low + (model.high - model.low) * random.nextDouble();
      if (random.nextDouble() < tailed(x, mean, sigma, alpha)) return x;
    }
  }

  // Falling exponential.
  double background(double low, double slope) {
    return low - log(1 - random.nextDouble()) / slope;
  }

  // Values inside the window. The amount changes from one experiment to
  // another like in real life, with a spread of sqrt(mean).
  List<double> sample(PeakModel model, int mean, double Function() next) {
    final amount = gauss(mean.toDouble(), sqrt(mean)).round();
    final values = <double>[];
    while (values.length < amount) {
      final value = next();
      if (value >= model.low && value < model.high) values.add(value);
    }
    return values;
  }
}

// Repeats the same experiment many times. The distance between the fitted
// and the true value, divided by the uncertainty, must have mean 0 and
// spread 1. Only then the values and their uncertainties are right.
void checkFit(
  PeakModel model, {
  required double mass,
  required double sigma,
  double? alpha, // only if the fit has to find it
  required List<int> yields,
  required List<double> Function(Toy toy) generate,
}) {
  const experiments = 200;
  final toy = Toy(700);
  final pulls = List.generate(
    2 + yields.length + (alpha == null ? 0 : 1),
    (_) => <double>[],
  );

  for (var i = 0; i < experiments; i++) {
    final fit = fitPeak(model, model.fillBins(generate(toy)));
    expect(fit.converged, isTrue, reason: '${model.name}, experiment $i');
    pulls[0].add(fit.mass.pull(mass));
    pulls[1].add(fit.sigma.pull(sigma));
    for (var k = 0; k < yields.length; k++) {
      pulls[2 + k].add(fit.yields[k].pull(yields[k].toDouble()));
    }
    if (alpha != null) pulls.last.add(fit.alpha!.pull(alpha));
  }

  for (final (index, values) in pulls.indexed) {
    final reason = '${model.name}, parameter $index';
    // About 68% of the experiments are within one uncertainty of the truth.
    final close = values.where((v) => v.abs() < 1).length / experiments;
    expect(close, closeTo(0.68, 0.1), reason: reason);

    final mean = values.reduce((a, b) => a + b) / experiments;
    final variance =
        values.fold(0.0, (sum, v) => sum + pow(v - mean, 2)) / experiments;
    expect(mean.abs(), lessThan(0.3), reason: reason);
    expect(sqrt(variance), inInclusiveRange(0.8, 1.2), reason: reason);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('toy data: the J/psi fit finds the true values', () {
    checkFit(
      jpsiModel,
      mass: 3.08,
      sigma: 0.032,
      alpha: 1.4,
      yields: [3850],
      generate: (toy) => [
        ...toy.sample(
          jpsiModel,
          3850,
          () => toy.tailedPeak(jpsiModel, 3.08, 0.032, 1.4),
        ),
        ...toy.sample(jpsiModel, 3600, () => toy.background(2.6, 0.8)),
      ],
    );
  });

  test('toy data: the upsilon fit finds the true values', () {
    const mass = 9.43;
    const second = mass + Pdg.upsilon2Mass - Pdg.upsilon1Mass;
    const third = mass + Pdg.upsilon3Mass - Pdg.upsilon1Mass;
    // With this amount of data, the app fixes alpha too.
    const alpha = 1.25;
    checkFit(
      upsilonModel.copyWith(fixedAlpha: alpha),
      mass: mass,
      sigma: 0.1,
      yields: [700, 150, 130],
      generate: (toy) => [
        for (final (mean, amount) in [(mass, 700), (second, 150), (third, 130)])
          ...toy.sample(
            upsilonModel,
            amount,
            () => toy.tailedPeak(upsilonModel, mean, 0.1, alpha),
          ),
        ...toy.sample(upsilonModel, 4000, () => toy.background(8.5, 0.2)),
      ],
    );
  });

  test('toy data: the Z fit finds the true values', () {
    checkFit(
      zModel,
      mass: 90.5,
      sigma: 1.6,
      yields: [135],
      generate: (toy) => [
        ...toy.sample(
          zModel,
          135,
          () => toy.gauss(toy.breitWigner(90.5, Pdg.zWidth), 1.6),
        ),
        ...toy.sample(zModel, 135, () => toy.background(70, 0.02)),
      ],
    );
  });

  test('real data: the J/psi mass is close to the accepted value', () async {
    final collisions = await loadCollisions();
    final fits = measurePeaks(oppositeChargeMasses(collisions));
    for (final fit in fits) {
      expect(fit.converged, isTrue, reason: fit.model.name);
    }

    // Compared in percent and not in sigmas: the uncertainty of the fit is
    // only statistical, and here it is smaller than the detector effects.
    final mass = fits.first.mass;
    expect(mass.value, closeTo(Pdg.jpsiMass, 0.002 * Pdg.jpsiMass));
    expect(mass.error, inInclusiveRange(0.0005, 0.001));
  });

  test('real data: alpha comes from the quality of the fit', () async {
    final masses = oppositeChargeMasses(await loadCollisions());
    final jpsiCounts = jpsiModel.fillBins(masses);
    final jpsi = fitPeak(jpsiModel, jpsiCounts);
    // The J/psi finds its own alpha, and a scan agrees with it.
    expect(jpsi.model.hasFreeAlpha, isTrue);
    expect(bestAlpha(jpsiModel, jpsiCounts), closeTo(jpsi.alpha!.value, 0.05));
    // The upsilon has too few collisions, so it uses the value of the scan.
    final upsilonCounts = upsilonModel.fillBins(masses);
    final upsilon = fitPeak(upsilonModel, upsilonCounts);
    expect(upsilon.model.hasFreeAlpha, isFalse);
    expect(upsilon.alpha!.value, bestAlpha(upsilonModel, upsilonCounts));
    expect(upsilon.alpha!.value, closeTo(1.25, 0.001));
  });

  test('p-value of the chi-square distribution', () {
    // With 2 degrees of freedom it is exactly exp(-x / 2).
    expect(chiSquarePValue(6, 2), closeTo(exp(-3), 1e-6));
    // Critical values of the usual tables.
    expect(chiSquarePValue(18.307, 10), closeTo(0.05, 1e-4));
    expect(chiSquarePValue(63.691, 40), closeTo(0.01, 1e-4));
    expect(chiSquarePValue(24.996, 15), closeTo(0.05, 1e-4));
    expect(chiSquarePValue(50000, 75), lessThan(1e-300));
  });
}
