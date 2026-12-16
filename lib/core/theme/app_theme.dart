import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tema editorial de aventura moderna para Cumbre SOS con tipografía local Manrope.
abstract final class AppTheme {
  static const String fontFamily = 'Manrope';

  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
  static const double radiusXl = 26;
  static const double radiusPill = 999;

  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.pineGreen,
      onPrimary: AppColors.ivory,
      primaryContainer: AppColors.pineTint,
      onPrimaryContainer: AppColors.pineGreen,
      secondary: AppColors.sageGreen,
      onSecondary: AppColors.graphite,
      secondaryContainer: AppColors.sageTint,
      onSecondaryContainer: AppColors.graphite,
      tertiary: AppColors.coral,
      onTertiary: AppColors.ivory,
      tertiaryContainer: AppColors.coralTint,
      onTertiaryContainer: AppColors.coral,
      error: AppColors.emergencyRed,
      onError: AppColors.ivory,
      errorContainer: AppColors.redTint,
      onErrorContainer: AppColors.emergencyRed,
      surface: AppColors.ivory,
      onSurface: AppColors.graphite,
      surfaceContainerLowest: AppColors.surfacePure,
      surfaceContainerLow: AppColors.ivory,
      surfaceContainer: AppColors.surfaceSoft,
      surfaceContainerHigh: Color(0xFFE6E4DC),
      surfaceContainerHighest: Color(0xFFDCDCD3),
      onSurfaceVariant: AppColors.inkSecondary,
      outline: AppColors.borderSoft,
      outlineVariant: AppColors.dividerSubtle,
      shadow: Color(0x1F182723),
      scrim: Color(0x73182723),
      inverseSurface: AppColors.graphite,
      onInverseSurface: AppColors.ivory,
      inversePrimary: AppColors.sageGreen,
    );

    const textTheme = TextTheme(
      displayMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 40,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
        height: 1.05,
        color: AppColors.graphite,
      ),
      displaySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        height: 1.12,
        color: AppColors.graphite,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.2,
        color: AppColors.graphite,
      ),
      headlineSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
        color: AppColors.graphite,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.3,
        color: AppColors.graphite,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.35,
        color: AppColors.graphite,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        height: 1.3,
        color: AppColors.inkSecondary,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: AppColors.graphite,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.graphite,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: AppColors.inkSecondary,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        color: AppColors.graphite,
      ),
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        color: AppColors.inkSecondary,
      ),
      labelSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
        color: AppColors.inkMuted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.ivory,
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: AppColors.dividerSubtle,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.pineGreen,
          foregroundColor: AppColors.ivory,
          disabledBackgroundColor: AppColors.borderSoft,
          disabledForegroundColor: AppColors.inkMuted,
          elevation: 0,
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.pineGreen,
          side: const BorderSide(color: AppColors.borderSoft, width: 1.2),
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.pineGreen,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfacePure,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        hintStyle: const TextStyle(
          fontFamily: fontFamily,
          color: AppColors.inkMuted,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          borderSide: const BorderSide(color: AppColors.dividerSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          borderSide: const BorderSide(color: AppColors.dividerSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          borderSide: const BorderSide(color: AppColors.pineGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          borderSide: const BorderSide(
            color: AppColors.emergencyRed,
            width: 1.3,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          borderSide: const BorderSide(
            color: AppColors.emergencyRed,
            width: 1.5,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.ivory;
          }
          return AppColors.surfacePure;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.coral;
          }
          return AppColors.sageGreen.withValues(alpha: 0.55);
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.coral,
        inactiveTrackColor: AppColors.sageGreen.withValues(alpha: 0.45),
        thumbColor: AppColors.coral,
        overlayColor: AppColors.coral.withValues(alpha: 0.14),
        valueIndicatorColor: AppColors.graphite,
        valueIndicatorTextStyle: const TextStyle(
          fontFamily: fontFamily,
          color: AppColors.ivory,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        trackHeight: 4,
      ),
    );
  }

  /// Tipografía tabular expresiva para lecturas numéricas principales.
  static TextStyle telemetryNumber({
    double fontSize = 44,
    Color color = AppColors.graphite,
    FontWeight fontWeight = FontWeight.w800,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.0,
      letterSpacing: -1.2,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Tipografía tabular compacta para coordenadas, precisión, horas y clima.
  static TextStyle telemetryMono({
    double fontSize = 13,
    Color color = AppColors.graphite,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.35,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
