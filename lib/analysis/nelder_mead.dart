import 'dart:math';

/// Lowest point found by the minimizer.
class Minimum {
  final List<double> point;
  final double value;
  final bool converged;

  const Minimum(this.point, this.value, this.converged);
}

/// Finds the minimum of a function without using derivatives.
///
/// The search is repeated from the best point until it stops improving,
/// because Nelder-Mead can sometimes stop too early. It ends when all its
/// points have the same value, except for the tolerance.
Minimum minimize(
  double Function(List<double>) f,
  List<double> start,
  List<double> steps, {
  double tolerance = 1e-9,
}) {
  var best = _nelderMead(f, start, steps, tolerance);
  for (var i = 0; i < 20; i++) {
    final next = _nelderMead(f, best.point, steps, tolerance);
    final improvement = best.value - next.value;
    if (next.value <= best.value) best = next;
    if (improvement < 100 * tolerance) return best;
  }
  return Minimum(best.point, best.value, false);
}

// With n parameters it moves a group of n + 1 points (a simplex) downhill.
Minimum _nelderMead(
  double Function(List<double>) f,
  List<double> start,
  List<double> steps,
  double tolerance,
) {
  const maxIterations = 5000;
  final n = start.length;

  // The start point and one more point along each parameter.
  final points = [List.of(start)];
  for (var i = 0; i < n; i++) {
    points.add(List.of(start)..[i] += steps[i]);
  }
  var simplex = [for (final p in points) (point: p, value: f(p))];

  for (var iteration = 0; iteration < maxIterations; iteration++) {
    simplex.sort((a, b) => a.value.compareTo(b.value));
    final best = simplex.first;
    final worst = simplex.last;
    if (worst.value - best.value < tolerance) {
      return Minimum(best.point, best.value, true);
    }

    // Centre of all the points except the worst one.
    final centre = [
      for (var i = 0; i < n; i++)
        simplex.take(n).fold(0.0, (sum, s) => sum + s.point[i]) / n,
    ];
    // Point on the line from the worst point through the centre.
    ({List<double> point, double value}) along(double t) {
      final p = [
        for (var i = 0; i < n; i++)
          centre[i] + t * (centre[i] - worst.point[i]),
      ];
      return (point: p, value: f(p));
    }

    final reflected = along(1);
    if (reflected.value < best.value) {
      // Good direction, so it tries to go further.
      final expanded = along(2);
      simplex[n] = expanded.value < reflected.value ? expanded : reflected;
    } else if (reflected.value < simplex[n - 1].value) {
      simplex[n] = reflected;
    } else {
      final contracted = along(reflected.value < worst.value ? 0.5 : -0.5);
      if (contracted.value < min(reflected.value, worst.value)) {
        simplex[n] = contracted;
      } else {
        // Nothing worked: every point moves halfway to the best one.
        simplex = [
          best,
          for (final s in simplex.skip(1))
            () {
              final p = [
                for (var i = 0; i < n; i++) (s.point[i] + best.point[i]) / 2,
              ];
              return (point: p, value: f(p));
            }(),
        ];
      }
    }
  }
  return Minimum(simplex.first.point, simplex.first.value, false);
}
