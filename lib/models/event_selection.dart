import 'dart:math';

import 'collision.dart';

/// Part of the detector, from the largest |eta| of the two muons. The worst
/// measured muon is the one that decides the quality of the mass.
enum DetectorRegion {
  all('All'),
  barrel('Barrel'),
  overlap('Overlap'),
  endcap('Endcap');

  final String label;

  const DetectorRegion(this.label);

  bool contains(double maxEta) => switch (this) {
    all => true,
    barrel => maxEta < 0.9,
    overlap => maxEta >= 0.9 && maxEta <= 1.4,
    endcap => maxEta > 1.4,
  };
}

/// Cuts that a collision must pass to be used.
class EventSelection {
  final double minPt; // GeV, for both muons
  final DetectorRegion region;
  final bool bothGlobal;

  const EventSelection({
    this.minPt = 0,
    this.region = DetectorRegion.all,
    this.bothGlobal = false,
  });

  EventSelection copyWith({
    double? minPt,
    DetectorRegion? region,
    bool? bothGlobal,
  }) {
    return EventSelection(
      minPt: minPt ?? this.minPt,
      region: region ?? this.region,
      bothGlobal: bothGlobal ?? this.bothGlobal,
    );
  }

  bool accepts(Collision collision) {
    final a = collision.muon1;
    final b = collision.muon2;
    if (min(a.pt, b.pt) < minPt) return false;
    if (bothGlobal && !(a.isGlobal && b.isGlobal)) return false;
    return region.contains(max(a.eta.abs(), b.eta.abs()));
  }

  List<Collision> apply(Iterable<Collision> collisions) {
    return collisions.where(accepts).toList();
  }
}
