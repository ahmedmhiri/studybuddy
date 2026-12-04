import 'package:flutter/material.dart';

/// "Nocturne Notebook" (Dark Ink) — tokens taken from the Stitch DESIGN.md.
class AppColors {
  const AppColors._();

  static const surface = Color(0xFF151311);
  static const surfaceLow = Color(0xFF1E1B19);
  static const surfaceContainer = Color(0xFF221F1D);
  static const surfaceHigh = Color(0xFF2D2927);
  static const surfaceHighest = Color(0xFF383432);
  static const surfaceLowest = Color(0xFF100E0C);
  static const onSurface = Color(0xFFE8E1DD);
  static const onSurfaceVariant = Color(0xFFDEC0B9);
  static const outline = Color(0xFFA58B84);
  static const outlineVariant = Color(0xFF57423D);
  static const primary = Color(0xFFFFB4A2);
  static const onPrimary = Color(0xFF621100);
  static const primaryContainer = Color(0xFFE76F51);
  static const onPrimaryContainer = Color(0xFF590F00);
  static const tertiary = Color(0xFFAFCDBD);
  static const mintContainer = Color(0xFF2C473B);
  static const error = Color(0xFFFFB4AB);
  static const onError = Color(0xFF690005);
  static const errorContainer = Color(0xFF93000A);

  /// Fixed palette of 8 colors offered when creating a subject (F2 AC2).
  static const subjectPalette = <Color>[
    Color(0xFFE76F51),
    Color(0xFFE9A23B),
    Color(0xFFD9C45A),
    Color(0xFF7FB88F),
    Color(0xFF5FB3B3),
    Color(0xFF6F9BE0),
    Color(0xFF9F86D9),
    Color(0xFFD97FA6),
  ];
}

class AppTheme {
  const AppTheme._();

  /// Headlines use a serif (Merriweather in the design); body uses a sans.
  /// Fonts are not bundled yet, so the platform serif/sans fallbacks apply.
  static const String serifFamily = 'Merriweather';
  static const String sansFamily = 'PlusJakartaSans';

  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.primaryContainer,
      onPrimary: AppColors.onPrimaryContainer,
      secondary: AppColors.primary,
      onSecondary: AppColors.onPrimary,
      tertiary: AppColors.tertiary,
      error: AppColors.error,
      onError: AppColors.onError,
      errorContainer: AppColors.errorContainer,
      surface: AppColors.surface,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      outline: AppColors.outline,
      outlineVariant: AppColors.outlineVariant,
      surfaceContainerLowest: AppColors.surfaceLowest,
      surfaceContainerLow: AppColors.surfaceLow,
      surfaceContainer: AppColors.surfaceContainer,
      surfaceContainerHigh: AppColors.surfaceHigh,
      surfaceContainerHighest: AppColors.surfaceHighest,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.surface,
      fontFamily: sansFamily,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineLarge: base.textTheme.headlineLarge?.copyWith(
          fontFamily: serifFamily,
          fontFamilyFallback: const ['Georgia', 'serif'],
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontFamily: serifFamily,
          fontFamilyFallback: const ['Georgia', 'serif'],
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primaryContainer),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryContainer,
          foregroundColor: AppColors.onPrimaryContainer,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceHighest,
        contentTextStyle: TextStyle(color: AppColors.onSurface),
      ),
    );
  }
}
