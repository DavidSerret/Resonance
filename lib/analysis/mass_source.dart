import 'peak_fit.dart';

/// Where the fits get their data. It can be a list of masses (2010) or
/// histograms that already come counted (2012).
abstract interface class MassSource {
  /// Collisions in each bin of the model.
  List<int> countsFor(PeakModel model);
}

class MassList implements MassSource {
  final List<double> masses; // GeV

  const MassList(this.masses);

  @override
  List<int> countsFor(PeakModel model) => model.fillBins(masses);
}

/// Histogram with small bins of the same width.
class FineHistogram {
  final double low; // GeV
  final double high;
  final List<int> counts;

  const FineHistogram({
    required this.low,
    required this.high,
    required this.counts,
  });

  double get binWidth => (high - low) / counts.length;

  bool covers(PeakModel model) => low <= model.low && model.high <= high;

  /// Joins small bins until they are as wide as the ones of the model.
  List<int> rebin(PeakModel model) {
    final first = _whole((model.low - low) / binWidth);
    final group = _whole(model.binWidth / binWidth);
    return [
      for (var i = 0; i < model.binCount; i++)
        counts
            .skip(first + i * group)
            .take(group)
            .fold(0, (sum, count) => sum + count),
    ];
  }

  // A small bin cannot be divided, so the edges of both must match.
  static int _whole(double value) {
    final rounded = value.round();
    if ((value - rounded).abs() > 1e-6) {
      throw ArgumentError('The bins of the model do not match the histogram');
    }
    return rounded;
  }
}

/// One fine histogram around each peak.
class PeakHistograms implements MassSource {
  final List<FineHistogram> histograms;

  const PeakHistograms(this.histograms);

  @override
  List<int> countsFor(PeakModel model) {
    return histograms.firstWhere((h) => h.covers(model)).rebin(model);
  }
}
