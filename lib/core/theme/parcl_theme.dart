import 'package:flutter/material.dart';

import 'parcl_colors.dart';
import 'parcl_typography.dart';

/// Builds light and dark [ThemeData] for the app.
class ParclTheme {
  ParclTheme._();

  static ThemeData light() => _build(ParclThemeColors.light, Brightness.light);
  static ThemeData dark() => _build(ParclThemeColors.dark, Brightness.dark);

  static ThemeData _build(ParclThemeColors c, Brightness brightness) {
    final base = ThemeData(brightness: brightness, fontFamily: T.family);
    return base.copyWith(
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      splashFactory: InkSparkle.splashFactory,
      splashColor: c.text.withValues(alpha: 0.06),
      highlightColor: c.text.withValues(alpha: 0.04),
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.tint,
        onPrimary: Colors.white,
        secondary: c.tint,
        onSecondary: Colors.white,
        error: c.danger,
        onError: Colors.white,
        surface: c.bg,
        onSurface: c.text,
        surfaceContainerHigh: c.surface,
        onSurfaceVariant: c.text2,
        outline: c.separator,
      ),
      textTheme: base.textTheme
          .copyWith(
            bodyLarge: T.body,
            bodyMedium: T.callout,
            labelLarge: T.label,
            titleLarge: T.title,
          )
          .apply(
            fontFamily: T.family,
            bodyColor: c.text,
            displayColor: c.text,
          ),
      iconTheme: IconThemeData(color: c.text, size: 20),
      dividerColor: c.separator,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.tint,
        selectionColor: c.tint.withValues(alpha: 0.25),
        selectionHandleColor: c.tint,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.primary,
        contentTextStyle: T.callout.copyWith(color: c.onPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(R.inner),
        ),
        elevation: 0,
      ),
      extensions: [c],
    );
  }
}
