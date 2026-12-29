import 'dart:math';

/// One muon measured by the CMS detector.
class Muon {
  final String type; // G = global, T = tracker
  final double energy; // GeV
  final double px;
  final double py;
  final double pz;
  final double pt; // transverse momentum
  final double eta; // pseudorapidity
  final double phi; // angle around the beam, in radians
  final int charge; // +1 or -1

  const Muon({
    required this.type,
    required this.energy,
    required this.px,
    required this.py,
    required this.pz,
    required this.pt,
    required this.eta,
    required this.phi,
    required this.charge,
  });

  // Reads the 9 muon columns that begin at index start.
  factory Muon.fromColumns(List<String> cols, int start) {
    return Muon(
      type: cols[start].trim(),
      energy: double.parse(cols[start + 1]),
      px: double.parse(cols[start + 2]),
      py: double.parse(cols[start + 3]),
      pz: double.parse(cols[start + 4]),
      pt: double.parse(cols[start + 5]),
      eta: double.parse(cols[start + 6]),
      phi: double.parse(cols[start + 7]),
      charge: int.parse(cols[start + 8]),
    );
  }
}

/// A collision event with two muons.
class Collision {
  final int run;
  final int event;
  final Muon muon1;
  final Muon muon2;
  final double mass; // invariant mass from the file, in GeV

  const Collision({
    required this.run,
    required this.event,
    required this.muon1,
    required this.muon2,
    required this.mass,
  });

  // Columns: 0 run, 1 event, 2-10 muon 1, 11-19 muon 2, 20 mass.
  factory Collision.fromCsvLine(String line) {
    final cols = line.split(',');
    return Collision(
      run: int.parse(cols[0]),
      event: int.parse(cols[1]),
      muon1: Muon.fromColumns(cols, 2),
      muon2: Muon.fromColumns(cols, 11),
      mass: double.parse(cols[20]),
    );
  }

  bool get isOppositeCharge => muon1.charge != muon2.charge;

  // M^2 = E^2 - px^2 - py^2 - pz^2, using the sum of both muons.
  double get calculatedMass {
    final e = muon1.energy + muon2.energy;
    final px = muon1.px + muon2.px;
    final py = muon1.py + muon2.py;
    final pz = muon1.pz + muon2.pz;
    final m2 = e * e - px * px - py * py - pz * pz;
    // Rounded input could give a tiny negative value, and sqrt would be NaN.
    return sqrt(max(0.0, m2));
  }
}
