import 'package:flutter/material.dart';

/// ELSEWHERE nocturnal editorial palette:
/// deep charcoal canvas, obsidian black surfaces, muted violet & lavender accents.
abstract final class ElsewhereColors {
  static const Color background = Color(0xFF0E0E11);
  static const Color backgroundDeep = Color(0xFF09090C);
  static const Color surfaceBlack = Color(0xFF050507);
  static const Color surface = Color(0xFF141419);
  static const Color surfaceElevated = Color(0xFF1C1C23);
  static const Color surfaceOverlay = Color(0xFF22222B);

  static const Color border = Color(0xFF262631);
  static const Color borderStrong = Color(0xFF353545);
  static const Color divider = Color(0xFF1E1E27);

  static const Color violet = Color(0xFF8E7CE8);
  static const Color violetMuted = Color(0xFF6F60BF);
  static const Color lavender = Color(0xFFBAB1F7);
  static const Color lavenderSoft = Color(0xFFD6D0FC);
  static const Color violetWash = Color(0xFF1E1A31);
  static const Color violetGlow = Color(0x338E7CE8);

  static const Color textPrimary = Color(0xFFF3F2F7);
  static const Color textSecondary = Color(0xFF9F9DB0);
  static const Color textTertiary = Color(0xFF6A687B);
  static const Color textInverse = Color(0xFF0B0B0E);

  static const Color success = Color(0xFF7DC9A8);
  static const Color successWash = Color(0xFF162420);
  static const Color warning = Color(0xFFE5B97C);
  static const Color warningWash = Color(0xFF271F14);
  static const Color danger = Color(0xFFE37C88);
  static const Color dangerWash = Color(0xFF2A161A);

  // Content type subtle accents (all harmonized to dark editorial palette)
  static const Color typeText = Color(0xFFBAB1F7);
  static const Color typeMeme = Color(0xFFE5B97C);
  static const Color typeMusic = Color(0xFF7DC9A8);
  static const Color typeBook = Color(0xFF9DBEF5);
  static const Color typeMovie = Color(0xFFE39BB0);
  static const Color typeLocal = Color(0xFF9CD4CF);
  static const Color typeInterest = Color(0xFFC4A7F2);

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lavender, violet],
  );

  static const LinearGradient cardGlowGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1C182D), Color(0xFF121217)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF181526), background],
  );
}
