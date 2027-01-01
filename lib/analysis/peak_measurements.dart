import '../models/collision.dart';
import '../models/dimuon_histograms.dart';
import '../models/event_selection.dart';
import 'mass_source.dart';
import 'pdg.dart';
import 'peak_fit.dart';
import 'shapes.dart';
import 'systematics.dart';

// The natural width of the J/psi (93 keV) is tiny, so the peak has the shape
// of the detector resolution, a Gaussian. The tail on the left comes from
// muons that lost energy by emitting a photon.
const PeakModel jpsiModel = PeakModel(
  name: 'J/ψ',
  low: 2.6,
  high: 3.6,
  binWidth: 0.02,
  // Wider only to the left: the psi(2S) is at 3.69 GeV.
  otherWindows: [(2.8, 3.4), (2.4, 3.6)],
  signal: tailed,
  hasTail: true,
  signalNames: ['J/ψ'],
  pdgMass: Pdg.jpsiMass,
  startSigma: 0.04,
);

// Three states very close to each other, with the same sigma and alpha. Only
// the mass of the first one is free, the distances between them are known.
const PeakModel upsilonModel = PeakModel(
  name: 'Υ (Upsilon)',
  low: 8.5,
  high: 11.5,
  binWidth: 0.05,
  otherWindows: [(8.75, 11.25), (8, 12)],
  signal: tailed,
  hasTail: true,
  offsets: [
    0,
    Pdg.upsilon2Mass - Pdg.upsilon1Mass,
    Pdg.upsilon3Mass - Pdg.upsilon1Mass,
  ],
  signalNames: ['Υ(1S)', 'Υ(2S)', 'Υ(3S)'],
  pdgMass: Pdg.upsilon1Mass,
  startSigma: 0.1,
);

// The Z decays so fast that its natural width matters too.
const PeakModel zModel = PeakModel(
  name: 'Z boson',
  low: 70,
  high: 110,
  binWidth: 0.5,
  // The data ends at 110 GeV.
  otherWindows: [(75, 105), (60, 110)],
  signal: _zShape,
  signalNames: ['Z'],
  pdgMass: Pdg.zMass,
  startSigma: 1.5,
);

double _zShape(double x, double mass, double sigma, double alpha) {
  return voigtian(x, mass, sigma, Pdg.zWidth);
}

/// The J/psi, the upsilon and the Z are neutral, so only pairs with opposite
/// charge can come from them.
List<double> oppositeChargeMasses(List<Collision> collisions) {
  return [
    for (final collision in collisions)
      if (collision.isOppositeCharge) collision.mass,
  ];
}

/// Fits the three peaks.
List<PeakFit> measurePeaks(List<double> masses) => _fitPeaks(MassList(masses));

List<PeakFit> _fitPeaks(MassSource source) {
  return [
    for (final model in const [jpsiModel, upsilonModel, zModel])
      fitPeak(model, source.countsFor(model)),
  ];
}

/// A peak with both uncertainties of the mass.
class PeakMeasurement {
  final PeakFit fit;
  final Systematics? systematics; // null if the fit is not reliable

  const PeakMeasurement(this.fit, this.systematics);

  // Statistical and systematic together.
  Measured? get massWithTotalError {
    final systematics = this.systematics;
    if (systematics == null) return null;
    return Measured(
      fit.mass.value,
      quadratureSum([fit.mass.error, systematics.total]),
    );
  }
}

/// J/psi and upsilon fitted with the muons of one region of the detector.
class RegionFit {
  final DetectorRegion region;
  final PeakFit jpsi;
  final PeakFit upsilon;

  const RegionFit(this.region, this.jpsi, this.upsilon);
}

/// Data to fit: the collisions that pass the selection, and the same cuts
/// repeated in each region of the detector.
class MeasurementInput {
  final MassSource selected;
  final Map<DetectorRegion, MassSource> byRegion;

  const MeasurementInput(this.selected, this.byRegion);

  factory MeasurementInput.from(
    List<Collision> collisions,
    EventSelection selection,
  ) {
    MassSource masses(EventSelection selection) {
      return MassList(oppositeChargeMasses(selection.apply(collisions)));
    }

    return MeasurementInput(masses(selection), {
      for (final region in DetectorRegion.values)
        if (region != DetectorRegion.all)
          region: masses(selection.copyWith(region: region)),
    });
  }

  factory MeasurementInput.fromHistograms(
    DimuonHistograms histograms,
    DetectorRegion region,
  ) {
    return MeasurementInput(histograms.peaks[region]!, {
      for (final MapEntry(key: region, value: peaks)
          in histograms.peaks.entries)
        if (region != DetectorRegion.all) region: peaks,
    });
  }
}

class MeasurementResults {
  final List<PeakMeasurement> peaks;
  final List<RegionFit> regions;

  const MeasurementResults(this.peaks, this.regions);
}

/// Everything in the Measurement screen. It takes a moment, so the screen
/// calls it in another isolate.
MeasurementResults measureAll(MeasurementInput input) {
  return MeasurementResults(
    [
      for (final fit in _fitPeaks(input.selected))
        PeakMeasurement(
          fit,
          fit.isReliable ? massSystematics(fit, input.selected) : null,
        ),
    ],
    [
      for (final MapEntry(key: region, value: source) in input.byRegion.entries)
        RegionFit(
          region,
          fitPeak(jpsiModel, source.countsFor(jpsiModel)),
          fitPeak(upsilonModel, source.countsFor(upsilonModel)),
        ),
    ],
  );
}
