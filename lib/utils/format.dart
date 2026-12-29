// 10000 -> 10,000
String formatCount(int value) {
  return value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (match) => ',',
  );
}

String formatMass(double mass) => '${mass.toStringAsFixed(2)} GeV';

// Uses a real minus sign, which is wider than a hyphen.
String formatSigned(double value) {
  return value.toStringAsFixed(2).replaceFirst('-', '\u2212');
}
