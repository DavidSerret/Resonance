import 'dart:math';

/// Chance of getting a deviance this large or larger when the model is right.
///
/// It is the area of the chi-square distribution from the deviance to
/// infinity, added up with Simpson's rule.
double chiSquarePValue(double deviance, int degreesOfFreedom) {
  final k = degreesOfFreedom;
  final logNorm = k / 2 * ln2 + _logGammaOfHalf(k);
  double density(double x) {
    if (x <= 0) return 0;
    return exp((k / 2 - 1) * log(x) - x / 2 - logNorm);
  }

  // Far enough for the rest of the area to be negligible.
  final end = max(deviance, k.toDouble()) + 20 * sqrt(2 * k) + 100;
  const steps = 4000; // must be even
  final h = (end - deviance) / steps;
  var sum = density(deviance) + density(end);
  for (var i = 1; i < steps; i++) {
    sum += (i.isOdd ? 4 : 2) * density(deviance + i * h);
  }
  return min(1, sum * h / 3);
}

// Logarithm of gamma(k / 2), from gamma(x + 1) = x gamma(x).
double _logGammaOfHalf(int k) {
  var result = k.isOdd ? log(pi) / 2 : 0.0; // gamma(1/2) or gamma(1)
  for (var x = k.isOdd ? 0.5 : 1.0; x < k / 2; x++) {
    result += log(x);
  }
  return result;
}
