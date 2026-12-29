import 'package:flutter/material.dart';

/// Colour palette. There is one set for light mode and one for dark mode.
class AppColors {
  final Color background;
  final Color surface; // cards, fields, bottom bar
  final Color border;
  final Color text;
  final Color textMuted;
  final Color accent; // links, icons, small titles
  final Color accentSoft; // tinted boxes
  final Color button;
  final Color buttonEdge; // darker strip under the button
  final Color positive; // text of the + charge, also used for delete
  final Color positiveSoft;
  final Color positiveTrack;
  final Color negative; // text of the - charge
  final Color negativeSoft;
  final Color negativeTrack;
  final Color detector;
  final Color detectorLine;
  final Color bar;
  final Color barPeak;

  const AppColors({
    required this.background,
    required this.surface,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.button,
    required this.buttonEdge,
    required this.positive,
    required this.positiveSoft,
    required this.positiveTrack,
    required this.negative,
    required this.negativeSoft,
    required this.negativeTrack,
    required this.detector,
    required this.detectorLine,
    required this.bar,
    required this.barPeak,
  });

  static const light = AppColors(
    background: Color(0xFFF8F7FC),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFE5E1EF),
    text: Color(0xFF1B1930),
    textMuted: Color(0xFF5F5A74),
    accent: Color(0xFF5835D9),
    accentSoft: Color(0xFFEEE9FF),
    button: Color(0xFF5835D9),
    buttonEdge: Color(0xFF3C239D),
    positive: Color(0xFFAC3B56),
    positiveSoft: Color(0xFFFDE8EE),
    positiveTrack: Color(0xFFD54166),
    negative: Color(0xFF08766B),
    negativeSoft: Color(0xFFDDF8F0),
    negativeTrack: Color(0xFF078574),
    detector: Color(0xFFF4F0FF),
    detectorLine: Color(0xFFC7BFE5),
    bar: Color(0xFFA79BD2),
    barPeak: Color(0xFF7049EB),
  );

  static const dark = AppColors(
    background: Color(0xFF161424),
    surface: Color(0xFF211E34),
    border: Color(0xFF3B3452),
    text: Color(0xFFF6F3FF),
    textMuted: Color(0xFFBDB5D3),
    accent: Color(0xFFBDABFF),
    accentSoft: Color(0xFF332657),
    button: Color(0xFF6946DF),
    buttonEdge: Color(0xFF452BA5),
    positive: Color(0xFFFF9DB3),
    positiveSoft: Color(0xFF442636),
    positiveTrack: Color(0xFFFF82A3),
    negative: Color(0xFF70DDC9),
    negativeSoft: Color(0xFF173A38),
    negativeTrack: Color(0xFF52D7BC),
    detector: Color(0xFF29223F),
    detectorLine: Color(0xFF584C7A),
    bar: Color(0xFF7B6BA5),
    barPeak: Color(0xFFBDABFF),
  );

  // Dark layer behind the dialogs.
  static const scrim = Color(0x7A19162E);

  // Returns the palette that matches the current theme.
  static AppColors of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? dark : light;
  }
}

/// Corner radii, from small badges to dialogs.
class AppRadius {
  static const double badge = 10;
  static const double field = 13;
  static const double card = 15;
  static const double button = 16;
  static const double largeCard = 20;
  static const double dialog = 23;
}

/// Sizes of the main button: a face with a darker edge below it.
class AppButton {
  static const double faceHeight = 51;
  static const double edgeHeight = 5;
  static const double secondaryHeight = 52;
  static const Duration pressTime = Duration(milliseconds: 80);
}

/// Text styles. The colour comes from the theme unless a widget changes it.
class AppText {
  static const String font = 'Inter';

  static const eyebrow = TextStyle(
    fontFamily: font,
    fontSize: 10,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.6,
    height: 1.2,
  );
  static const display = TextStyle(
    fontFamily: font,
    fontSize: 38,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    height: 1.2,
  );
  static const displaySmall = TextStyle(
    fontFamily: font,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    height: 1.2,
  );
  static final heading = _bold(22);
  static final brand = _bold(20);
  static final section = _bold(19);
  static final itemTitle = _bold(16);
  static final button = _bold(15);
  static final cardTitle = _bold(14);
  static final label = _bold(13);
  static final smallBold = _bold(12);
  static final badge = _bold(11);

  static final lead = _regular(15);
  static final body = _regular(14);
  static final bodySmall = _regular(13);
  static final small = _regular(12);
  static final caption = _regular(11);
  static final tiny = _regular(10);

  static TextStyle _bold(double size) => TextStyle(
    fontFamily: font,
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: 1.2,
  );

  static TextStyle _regular(double size) => TextStyle(
    fontFamily: font,
    fontSize: size,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.28,
  );
}

/// Builds the Material theme from the palette.
class AppTheme {
  static final light = _build(AppColors.light, Brightness.light);
  static final dark = _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    OutlineInputBorder fieldBorder(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    final base = ThemeData(
      brightness: brightness,
      fontFamily: AppText.font,
      scaffoldBackgroundColor: colors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.button,
        brightness: brightness,
        primary: colors.accent,
        surface: colors.surface,
        onSurface: colors.text,
        error: colors.positive,
      ),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: colors.text,
        displayColor: colors.text,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: AppText.body.copyWith(color: colors.textMuted),
        errorStyle: AppText.small.copyWith(color: colors.positive),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10, // Flutter adds 4 more
          vertical: 15.5,
        ),
        enabledBorder: fieldBorder(colors.border, 1),
        focusedBorder: fieldBorder(colors.accent, 2),
        errorBorder: fieldBorder(colors.positive, 1),
        focusedErrorBorder: fieldBorder(colors.positive, 2),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.text,
        contentTextStyle: AppText.body.copyWith(color: colors.background),
      ),
    );
  }
}
