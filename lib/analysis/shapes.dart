import 'dart:math';

// Shapes of the peaks and the background. Their total area does not matter,
// because the fit scales every shape to a number of collisions.

double gaussian(double x, double mean, double sigma) {
  final u = (x - mean) / sigma;
  return exp(-0.5 * u * u);
}

/// Gaussian with a longer tail on the left, for muons that lost some energy.
/// The tail starts alpha sigmas below the peak and falls like a power n.
double crystalBall(
  double x,
  double mean,
  double sigma,
  double alpha,
  double n,
) {
  final u = (x - mean) / sigma;
  if (u > -alpha) return exp(-0.5 * u * u);
  // Same height and slope as the Gaussian where both parts meet.
  return exp(-0.5 * alpha * alpha) *
      pow(1 + alpha / n * (-alpha - u), -n).toDouble();
}

/// The Crystal Ball of the J/psi and the upsilon. The power of the tail is
/// fixed, because the data cannot tell alpha and n apart.
double tailed(double x, double mean, double sigma, double alpha) {
  return crystalBall(x, mean, sigma, alpha, 4);
}

// Natural shape of a particle that decays very fast. The width is the full
// width at half of the maximum.
double breitWigner(double x, double mean, double width) {
  final d = x - mean;
  return 1 / (d * d + width * width / 4);
}

// Backgrounds. Both are 1 at the start of the window and then fall.
double exponential(double x, double start, double slope) {
  return exp(-slope * (x - start));
}

double linear(double x, double start, double slope) {
  return max(0, 1 - slope * (x - start));
}

// The Gaussian smearing is added up in 61 steps, from -5 to +5 sigmas.
const int _steps = 60;
const double _range = 5;
final List<double> _offsets = [
  for (var i = 0; i <= _steps; i++) -_range + 2 * _range * i / _steps,
];
final List<double> _weights = [for (final u in _offsets) gaussian(u, 0, 1)];

/// Breit-Wigner smeared by the detector: every possible true mass
/// contributes, weighted by the chance of measuring it as x.
double voigtian(double x, double mean, double sigma, double width) {
  var sum = 0.0;
  for (var i = 0; i < _offsets.length; i++) {
    sum += _weights[i] * breitWigner(x - _offsets[i] * sigma, mean, width);
  }
  return sum;
}
