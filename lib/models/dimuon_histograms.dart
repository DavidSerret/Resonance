import 'dart:math';

import '../analysis/mass_source.dart';
import 'event_selection.dart';

/// Histograms of the 61 million collisions of 2012. They are made by the
/// Python program in the pipeline folder, because the collisions themselves
/// take 2 GB.
class DimuonHistograms {
  final int eventsRead;
  final Map<DetectorRegion, int> selected; // two muons of opposite charge
  final Map<DetectorRegion, MassSpectrum> spectrum;
  final Map<DetectorRegion, PeakHistograms> peaks;

  const DimuonHistograms({
    required this.eventsRead,
    required this.selected,
    required this.spectrum,
    required this.peaks,
  });

  factory DimuonHistograms.fromJson(Map<String, dynamic> json) {
    final selected = json['events_selected'] as Map<String, dynamic>;
    final spectrum = json['spectrum'] as Map<String, dynamic>;
    final peaks = json['peaks'] as Map<String, dynamic>;
    // The names of the regions are the same in both programs.
    return DimuonHistograms(
      eventsRead: json['events_read'] as int,
      selected: {
        for (final region in DetectorRegion.values)
          region: selected[region.name] as int,
      },
      spectrum: {
        for (final region in DetectorRegion.values)
          region: MassSpectrum(
            low: (spectrum['low'] as num).toDouble(),
            high: (spectrum['high'] as num).toDouble(),
            counts: _counts(spectrum, region),
          ),
      },
      peaks: {
        for (final region in DetectorRegion.values)
          region: PeakHistograms([
            for (final peak in peaks.values.cast<Map<String, dynamic>>())
              FineHistogram(
                low: (peak['low'] as num).toDouble(),
                high: (peak['high'] as num).toDouble(),
                counts: _counts(peak, region),
              ),
          ]),
      },
    );
  }

  static List<int> _counts(
    Map<String, dynamic> histogram,
    DetectorRegion region,
  ) {
    final counts = histogram['counts'] as Map<String, dynamic>;
    return (counts[region.name] as List).cast<int>();
  }
}

/// Every mass from 0.25 to 150 GeV. The bins have the same width in log(mass),
/// so the narrow peaks at low mass and the wide Z fit in one chart.
class MassSpectrum {
  final double low; // GeV
  final double high;
  final List<int> counts;

  const MassSpectrum({
    required this.low,
    required this.high,
    required this.counts,
  });

  // Position of a mass in the chart: 0 is the start and 1 the end.
  double position(double mass) => log(mass / low) / log(high / low);
}
