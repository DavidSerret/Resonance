import 'dart:math';

// 10000 -> 10,000
String formatCount(int value) {
  return value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (match) => ',',
  );
}

// For the axes of the charts: 5,000 stays the same, 200000 -> 200k.
String formatCompact(int value) {
  if (value >= 1000000) return '${formatNumber(value / 1000000)}M';
  if (value >= 10000) return '${formatNumber(value / 1000)}k';
  return formatCount(value);
}

String formatMass(double mass) => '${mass.toStringAsFixed(2)} GeV';

// Uses a real minus sign, which is wider than a hyphen.
String formatSigned(double value, {int decimals = 2}) {
  return value.toStringAsFixed(decimals).replaceFirst('-', '\u2212');
}

// Value and uncertainty with the same decimals. The uncertainty keeps two
// significant digits by default: 3.09267 ± 0.00068.
String formatMeasured(double value, double error, {int digits = 2}) {
  final firstDigit = (log(error) / ln10).floor(); // 0.03 -> -2
  final decimals = max(0, digits - 1 - firstDigit);
  return '${value.toStringAsFixed(decimals)} ± '
      '${error.toStringAsFixed(decimals)}';
}

// Value ± statistical ± systematic. The decimals are the ones needed to see
// the smallest of the two uncertainties: 3.0927 ± 0.0007 ± 0.0023.
String formatWithSystematic(double value, double stat, double syst) {
  final firstDigit = (log(min(stat, syst)) / ln10).floor();
  final decimals = max(0, -firstDigit);
  return [
    value,
    stat,
    syst,
  ].map((v) => v.toStringAsFixed(decimals)).join(' ± ');
}

String formatPValue(double p) {
  return p < 0.001 ? 'p < 0.001' : 'p = ${p.toStringAsFixed(3)}';
}

// Same for a number of collisions: 3,700 ± 69.
String formatMeasuredCount(double value, double error) {
  return '${formatCount(value.round())} ± ${formatCount(error.round())}';
}

// Up to four decimals, without zeros at the end: 70, 2.6, 3.0969.
String formatNumber(double value) {
  return value.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
}
