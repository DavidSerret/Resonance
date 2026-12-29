import 'collision.dart';

/// Counts how many opposite charge collisions fall in each mass bin.
class MassHistogram {
  static const double minMass = 2;
  static const double maxMass = 110;
  static const double binWidth = 0.5;
  static const int binCount = 216; // (110 - 2) / 0.5

  final List<int> counts;

  const MassHistogram(this.counts);

  factory MassHistogram.fromCollisions(Iterable<Collision> collisions) {
    final counts = List<int>.filled(binCount, 0);
    for (final collision in collisions) {
      if (!collision.isOppositeCharge) continue;
      final bin = ((collision.mass - minMass) / binWidth).floor();
      if (bin >= 0 && bin < binCount) counts[bin]++;
    }
    return MassHistogram(counts);
  }

  // Mass at the left side of a bin.
  static double binStart(int bin) => minMass + bin * binWidth;
}
