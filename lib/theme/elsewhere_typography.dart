import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'elsewhere_colors.dart';

/// Pairs geometric display typography (Space Grotesk) with crisp body text (Inter).
/// Falls back gracefully to system sans-serif when fonts are unavailable offline.
abstract final class ElsewhereTypography {
  static TextTheme buildTextTheme() {
    TextStyle display(
      double size,
      FontWeight weight, {
      double height = 1.12,
      double letterSpacing = -0.5,
      Color color = ElsewhereColors.textPrimary,
    }) {
      return GoogleFonts.spaceGrotesk(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: color,
      );
    }

    TextStyle body(
      double size,
      FontWeight weight, {
      double height = 1.45,
      double letterSpacing = -0.1,
      Color color = ElsewhereColors.textPrimary,
    }) {
      return GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: color,
      );
    }

    return TextTheme(
      displayLarge: display(40, FontWeight.w600, letterSpacing: -1.4),
      displayMedium: display(32, FontWeight.w600, letterSpacing: -1.0),
      displaySmall: display(26, FontWeight.w600, letterSpacing: -0.7),
      headlineLarge: display(24, FontWeight.w600, letterSpacing: -0.6),
      headlineMedium: display(20, FontWeight.w600, letterSpacing: -0.4),
      headlineSmall: display(18, FontWeight.w500, letterSpacing: -0.2),
      titleLarge: display(17, FontWeight.w600, letterSpacing: -0.2),
      titleMedium: body(15, FontWeight.w600, letterSpacing: -0.15),
      titleSmall: body(13, FontWeight.w600, letterSpacing: 0),
      bodyLarge: body(16, FontWeight.w400, height: 1.55),
      bodyMedium: body(
        14,
        FontWeight.w400,
        height: 1.5,
        color: ElsewhereColors.textSecondary,
      ),
      bodySmall: body(
        12,
        FontWeight.w400,
        height: 1.4,
        color: ElsewhereColors.textTertiary,
      ),
      labelLarge: body(14, FontWeight.w600, letterSpacing: 0.1),
      labelMedium: body(
        12,
        FontWeight.w500,
        letterSpacing: 0.3,
        color: ElsewhereColors.textSecondary,
      ),
      labelSmall: body(
        11,
        FontWeight.w500,
        letterSpacing: 0.6,
        color: ElsewhereColors.textTertiary,
      ),
    );
  }

  static TextStyle mono({
    double size = 13,
    FontWeight weight = FontWeight.w600,
    Color color = ElsewhereColors.lavender,
    double letterSpacing = 0.6,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle wordmark({
    double size = 22,
    Color color = ElsewhereColors.textPrimary,
    double letterSpacing = 4.5,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: color,
      letterSpacing: letterSpacing,
    );
  }
}
