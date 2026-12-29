import 'collision.dart';

/// A particle that shows up as a peak in the dimuon mass.
class Resonance {
  final String name; // short, used in the histogram and the tags
  final String? fullName; // used in Home when the short one is not clear
  final double mass; // GeV
  final String description;
  final double peakStart; // mass region highlighted in the histogram
  final double peakEnd;

  const Resonance({
    required this.name,
    this.fullName,
    required this.mass,
    required this.description,
    required this.peakStart,
    required this.peakEnd,
  });

  bool contains(double value) => value >= peakStart && value < peakEnd;
}

const List<Resonance> resonances = [
  Resonance(
    name: 'J/ψ',
    mass: 3.10,
    description: 'Charm pair',
    peakStart: 3.0,
    peakEnd: 3.5,
  ),
  Resonance(
    name: 'Υ',
    fullName: 'Υ (Upsilon)',
    mass: 9.46,
    description: 'Bottom pair',
    peakStart: 8.5,
    peakEnd: 10.0,
  ),
  Resonance(
    name: 'Z boson',
    mass: 91.19,
    description: 'Weak force',
    peakStart: 89.0,
    peakEnd: 93.0,
  ),
];

// Suggested tag for a collision. These particles are neutral, so both muons
// must have opposite charge.
String suggestTag(Collision collision) {
  if (!collision.isOppositeCharge) return '';
  for (final resonance in resonances) {
    if (resonance.contains(collision.mass)) {
      return '${resonance.name.split(' ').first} candidate';
    }
  }
  return '';
}
