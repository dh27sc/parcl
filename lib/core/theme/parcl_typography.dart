import 'package:flutter/material.dart';

/// Apfel Grotezk (SIL OFL, by Luigi Gorlero for Collletttivo), self-hosted
/// in assets/fonts: Regular, Mittel (500) and Fett (600 and up).
///
/// Styles carry no colour: they inherit the theme's text colour, and callers
/// pass a colour only for secondary or status text.
class T {
  T._();

  static const family = 'Apfel Grotezk';

  static TextStyle _s(
    double size,
    double line,
    FontWeight weight, [
    double tracking = 0,
  ]) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: line / size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      letterSpacing: tracking,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  static final largeTitle = _s(32, 38, FontWeight.w600, -0.8);
  static final title = _s(22, 28, FontWeight.w600, -0.4);
  static final headline = _s(17, 22, FontWeight.w600, -0.3);
  static final body = _s(16, 22, FontWeight.w400);
  static final bodyMedium = _s(16, 22, FontWeight.w500);
  static final callout = _s(15, 20, FontWeight.w400);
  static final subhead = _s(14, 19, FontWeight.w400);
  static final label = _s(13, 18, FontWeight.w500, 0.05);
  static final footnote = _s(13, 18, FontWeight.w400);
  static final caption = _s(12, 16, FontWeight.w400, 0.1);

  /// Tracking numbers and times: tabular figures so digits line up.
  static final numbers = _s(14, 19, FontWeight.w500, 0.1).copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Corner radii.
class R {
  R._();

  static const double card = 16;
  static const double inner = 12;
  static const double control = 9;
  static const double dialog = 22;
}
