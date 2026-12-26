import 'package:flutter/material.dart';

/// Flat surfaces, one tint. The same palette as Glaze.
///
/// bg: the page. surface: grouped cards. surface2: fills, tracks, icon tiles.
/// surface3: the lifted segment of a segmented control.
class ParclThemeColors extends ThemeExtension<ParclThemeColors> {
  final bool isDark;
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color surface3;
  final Color text;
  final Color text2;
  final Color text3;
  final Color separator;
  final Color tint;
  final Color primary;
  final Color onPrimary;
  final Color danger;
  final Color warning;
  final Color success;

  const ParclThemeColors({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.text,
    required this.text2,
    required this.text3,
    required this.separator,
    required this.tint,
    required this.primary,
    required this.onPrimary,
    required this.danger,
    required this.warning,
    required this.success,
  });

  static const light = ParclThemeColors(
    isDark: false,
    bg: Color(0xFFFFFFFF),
    surface: Color(0xFFF4F4F5),
    surface2: Color(0xFFE9E9EC),
    surface3: Color(0xFFFFFFFF),
    text: Color(0xFF111113),
    text2: Color(0xFF6B6B72),
    text3: Color(0xFFA2A2A9),
    separator: Color(0xFFE6E6EA),
    tint: Color(0xFF0A7AFF),
    primary: Color(0xFF111113),
    onPrimary: Color(0xFFFFFFFF),
    danger: Color(0xFFE5484D),
    warning: Color(0xFFB7791F),
    success: Color(0xFF2B9A66),
  );

  static const dark = ParclThemeColors(
    isDark: true,
    bg: Color(0xFF0B0B0C),
    surface: Color(0xFF18181A),
    surface2: Color(0xFF26262A),
    surface3: Color(0xFF353539),
    text: Color(0xFFF2F2F3),
    text2: Color(0xFF9A9AA1),
    text3: Color(0xFF606067),
    separator: Color(0xFF2A2A2E),
    tint: Color(0xFF3B8EFF),
    primary: Color(0xFFF2F2F3),
    onPrimary: Color(0xFF111113),
    danger: Color(0xFFFF6B70),
    warning: Color(0xFFF2B04A),
    success: Color(0xFF3DD68C),
  );

  @override
  ParclThemeColors copyWith() => this;

  @override
  ParclThemeColors lerp(ParclThemeColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return ParclThemeColors(
      isDark: t < 0.5 ? isDark : other.isDark,
      bg: l(bg, other.bg),
      surface: l(surface, other.surface),
      surface2: l(surface2, other.surface2),
      surface3: l(surface3, other.surface3),
      text: l(text, other.text),
      text2: l(text2, other.text2),
      text3: l(text3, other.text3),
      separator: l(separator, other.separator),
      tint: l(tint, other.tint),
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      danger: l(danger, other.danger),
      warning: l(warning, other.warning),
      success: l(success, other.success),
    );
  }
}
