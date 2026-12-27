import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'elsewhere_colors.dart';
import 'elsewhere_spacing.dart';
import 'elsewhere_typography.dart';

abstract final class ElsewhereTheme {
  static ThemeData dark() {
    final textTheme = ElsewhereTypography.buildTextTheme();

    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: ElsewhereColors.lavender,
      onPrimary: ElsewhereColors.textInverse,
      primaryContainer: ElsewhereColors.violetWash,
      onPrimaryContainer: ElsewhereColors.lavenderSoft,
      secondary: ElsewhereColors.violet,
      onSecondary: ElsewhereColors.textInverse,
      secondaryContainer: ElsewhereColors.surfaceElevated,
      onSecondaryContainer: ElsewhereColors.textPrimary,
      surface: ElsewhereColors.surface,
      onSurface: ElsewhereColors.textPrimary,
      onSurfaceVariant: ElsewhereColors.textSecondary,
      error: ElsewhereColors.danger,
      onError: ElsewhereColors.textInverse,
      errorContainer: ElsewhereColors.dangerWash,
      onErrorContainer: ElsewhereColors.danger,
      outline: ElsewhereColors.border,
      outlineVariant: ElsewhereColors.divider,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ElsewhereColors.background,
      canvasColor: ElsewhereColors.background,
      textTheme: textTheme,
      splashColor: ElsewhereColors.violetGlow,
      highlightColor: const Color(0x14BAB1F7),
      dividerColor: ElsewhereColors.divider,
      appBarTheme: AppBarTheme(
        backgroundColor: ElsewhereColors.background,
        foregroundColor: ElsewhereColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: ElsewhereColors.surfaceBlack,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: ElsewhereColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: ElsewhereColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusLg),
          side: const BorderSide(color: ElsewhereColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ElsewhereColors.surfaceBlack,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: ElsewhereColors.textTertiary,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: ElsewhereColors.textSecondary,
        ),
        floatingLabelStyle: textTheme.labelMedium?.copyWith(
          color: ElsewhereColors.lavender,
        ),
        prefixIconColor: ElsewhereColors.textTertiary,
        suffixIconColor: ElsewhereColors.textSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
          borderSide: const BorderSide(color: ElsewhereColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
          borderSide: const BorderSide(color: ElsewhereColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
          borderSide: const BorderSide(
            color: ElsewhereColors.lavender,
            width: 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
          borderSide: const BorderSide(color: ElsewhereColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
          borderSide: const BorderSide(
            color: ElsewhereColors.danger,
            width: 1.4,
          ),
        ),
        errorStyle: textTheme.bodySmall?.copyWith(
          color: ElsewhereColors.danger,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ElsewhereColors.lavender,
          foregroundColor: ElsewhereColors.textInverse,
          disabledBackgroundColor: ElsewhereColors.surfaceElevated,
          disabledForegroundColor: ElsewhereColors.textTertiary,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ElsewhereColors.textPrimary,
          side: const BorderSide(color: ElsewhereColors.borderStrong),
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ElsewhereColors.lavender,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusSm),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: ElsewhereColors.surface,
        selectedColor: ElsewhereColors.violetWash,
        disabledColor: ElsewhereColors.surfaceBlack,
        side: const BorderSide(color: ElsewhereColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusPill),
        ),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: ElsewhereColors.textPrimary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: ElsewhereColors.surfaceBlack,
        selectedItemColor: ElsewhereColors.lavender,
        unselectedItemColor: ElsewhereColors.textTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ElsewhereColors.surfaceElevated,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: ElsewhereColors.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusMd),
          side: const BorderSide(color: ElsewhereColors.borderStrong),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: ElsewhereColors.surface,
        modalBackgroundColor: ElsewhereColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(ElsewhereSpacing.radiusXl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ElsewhereColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusLg),
          side: const BorderSide(color: ElsewhereColors.border),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return ElsewhereColors.textInverse;
          }
          return ElsewhereColors.textSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return ElsewhereColors.lavender;
          }
          return ElsewhereColors.surfaceElevated;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return ElsewhereColors.lavender;
          }
          return ElsewhereColors.borderStrong;
        }),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: ElsewhereColors.lavender,
        linearTrackColor: ElsewhereColors.surfaceElevated,
      ),
      dividerTheme: const DividerThemeData(
        color: ElsewhereColors.divider,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
