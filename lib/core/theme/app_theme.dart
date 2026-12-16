import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tema de cartografía alpina contemporánea con Plus Jakarta Sans local (500–700).
abstract final class AppTheme {
  static const String fontFamily = 'PlusJakartaSans';

  static const double radiusSm = 8;
  static const double radiusMd = 10;
  static const double radiusLg = 14;
  static const double radiusXl = 20;
  static const double radiusPill = 999;

  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.pineGreen,
      onPrimary: AppColors.ivory,
      primaryContainer: AppColors.sageGreen,
      onPrimaryContainer: AppColors.graphite,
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
      surfaceContainerHigh: Color(0xFFE7E5DD),
      surfaceContainerHighest: Color(0xFFDCDAD2),
      onSurfaceVariant: AppColors.inkSecondary,
      outline: AppColors.borderSoft,
      outlineVariant: AppColors.dividerSubtle,
      shadow: Color(0x1426332F),
      scrim: Color(0x6626332F),
      inverseSurface: AppColors.graphite,
      onInverseSurface: AppColors.ivory,
      inversePrimary: AppColors.sageGreen,
    );

    const textTheme = TextTheme(
      displaySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.14,
        color: AppColors.graphite,
      ),
      headlineSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.24,
        color: AppColors.graphite,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.26,
        color: AppColors.graphite,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        height: 1.3,
        color: AppColors.graphite,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.32,
        color: AppColors.graphite,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.42,
        color: AppColors.graphite,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.42,
        color: AppColors.graphite,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        height: 1.38,
        color: AppColors.inkSecondary,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.graphite,
      ),
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.inkSecondary,
      ),
      labelSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.inkSecondary,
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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.graphite,
          side: const BorderSide(color: AppColors.borderSoft, width: 1.2),
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.pineGreen,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfacePure,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
        hintStyle: const TextStyle(
          fontFamily: fontFamily,
          color: AppColors.inkMuted,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.borderSoft),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.borderSoft),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.pineGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(
            color: AppColors.emergencyRed,
            width: 1.4,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(
            color: AppColors.emergencyRed,
            width: 1.6,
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
          return AppColors.borderSoft;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.coral,
        inactiveTrackColor: AppColors.sageGreen,
        thumbColor: AppColors.coral,
        overlayColor: AppColors.coral.withValues(alpha: 0.14),
        valueIndicatorColor: AppColors.graphite,
        valueIndicatorTextStyle: const TextStyle(
          fontFamily: fontFamily,
          color: AppColors.ivory,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        trackHeight: 4,
      ),
    );
  }

  /// Cifra protagonista para acelerómetro (44–48 sp, peso 700, tabular).
  static TextStyle telemetryNumber({
    double fontSize = 46,
    Color color = AppColors.graphite,
    FontWeight fontWeight = FontWeight.w700,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.04,
      letterSpacing: -1.0,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Cifras tabulares para coordenadas, clima, precisión y horarios.
  static TextStyle telemetryMono({
    double fontSize = 15,
    Color color = AppColors.graphite,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.32,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
