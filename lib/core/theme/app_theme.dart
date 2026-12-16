import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tema de expedición para Cumbre SOS.
///
/// Prioriza jerarquía tipográfica clara, bordes precisos, alto contraste
/// y evita redondeos exagerados o elevaciones genéricas.
abstract final class AppTheme {
  static const double radiusSm = 6;
  static const double radiusMd = 8;
  static const double radiusLg = 10;

  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.forestGreen,
      onPrimary: AppColors.inkOnDark,
      primaryContainer: AppColors.greenTint,
      onPrimaryContainer: AppColors.forestGreen,
      secondary: AppColors.secondaryGreen,
      onSecondary: AppColors.inkOnDark,
      secondaryContainer: AppColors.surfaceMuted,
      onSecondaryContainer: AppColors.inkPrimary,
      tertiary: AppColors.expeditionOrange,
      onTertiary: AppColors.inkOnDark,
      tertiaryContainer: AppColors.orangeTint,
      onTertiaryContainer: AppColors.expeditionOrange,
      error: AppColors.alertRed,
      onError: AppColors.inkOnDark,
      errorContainer: AppColors.redTint,
      onErrorContainer: AppColors.alertRed,
      surface: AppColors.snowBackground,
      onSurface: AppColors.inkPrimary,
      surfaceContainerLowest: AppColors.surfacePanel,
      surfaceContainerLow: AppColors.snowBackground,
      surfaceContainer: AppColors.surfaceMuted,
      surfaceContainerHigh: Color(0xFFDFE4DA),
      surfaceContainerHighest: Color(0xFFD5DBD0),
      onSurfaceVariant: AppColors.inkSecondary,
      outline: AppColors.borderSubtle,
      outlineVariant: Color(0xFFDCE1D8),
      shadow: Color(0x140E2B25),
      scrim: Color(0x660E2B25),
      inverseSurface: AppColors.forestGreen,
      onInverseSurface: AppColors.inkOnDark,
      inversePrimary: AppColors.greenTint,
    );

    const textTheme = TextTheme(
      displaySmall: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.1,
        color: AppColors.inkPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.2,
        color: AppColors.inkPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.25,
        color: AppColors.inkPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        height: 1.3,
        color: AppColors.inkPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: AppColors.inkPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        height: 1.3,
        color: AppColors.inkSecondary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.inkPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: AppColors.inkPrimary,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: AppColors.inkSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: AppColors.inkPrimary,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: AppColors.inkSecondary,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
        color: AppColors.inkSecondary,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.snowBackground,
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: AppColors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.forestGreen,
        foregroundColor: AppColors.inkOnDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: AppColors.inkOnDark,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.forestGreen,
          foregroundColor: AppColors.inkOnDark,
          disabledBackgroundColor: AppColors.borderSubtle,
          disabledForegroundColor: AppColors.inkMuted,
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.forestGreen,
          side: const BorderSide(color: AppColors.forestGreen, width: 1.5),
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.forestGreen,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusSm),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfacePanel,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        hintStyle: const TextStyle(
          color: AppColors.inkMuted,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.forestGreen, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.alertRed, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: const BorderSide(color: AppColors.alertRed, width: 1.6),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.inkOnDark;
          }
          return AppColors.inkSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.expeditionOrange;
          }
          return AppColors.surfaceMuted;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.expeditionOrange;
          }
          return AppColors.borderStrong;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.expeditionOrange,
        inactiveTrackColor: AppColors.borderSubtle,
        thumbColor: AppColors.expeditionOrange,
        overlayColor: AppColors.expeditionOrange.withValues(alpha: 0.14),
        valueIndicatorColor: AppColors.forestGreen,
        valueIndicatorTextStyle: const TextStyle(
          color: AppColors.inkOnDark,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        trackHeight: 4,
      ),
    );
  }

  /// Estilo tipográfico tabular para telemetría numérica (m/s², coordenadas, reloj).
  static TextStyle telemetryNumber({
    double fontSize = 32,
    Color color = AppColors.inkPrimary,
    FontWeight fontWeight = FontWeight.w800,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.05,
      letterSpacing: -0.5,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Estilo compacto tabular para coordenadas, horas y etiquetas técnicas.
  static TextStyle telemetryMono({
    double fontSize = 13,
    Color color = AppColors.inkPrimary,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.3,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
