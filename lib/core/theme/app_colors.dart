import 'package:flutter/material.dart';

/// Paleta oficial de expedición de Cumbre SOS.
///
/// Colores de alta legibilidad pensados para monitoreo de alta montaña
/// en Cotopaxi y Chimborazo.
abstract final class AppColors {
  // Colores principales obligatorios
  static const Color forestGreen = Color(0xFF143D35);
  static const Color secondaryGreen = Color(0xFF204D42);
  static const Color snowBackground = Color(0xFFF2F3EE);
  static const Color expeditionOrange = Color(0xFFC34C23);
  static const Color alertRed = Color(0xFFAE2937);

  // Superficies e instrumentos (sin estética Material genérica)
  static const Color surfacePanel = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFE7EAE2);
  static const Color surfaceDarkPanel = Color(0xFF0E2B25);
  static const Color borderSubtle = Color(0xFFCDD4C8);
  static const Color borderStrong = Color(0xFF9EB0A8);

  // Tintas y contraste
  static const Color inkPrimary = Color(0xFF102520);
  static const Color inkSecondary = Color(0xFF445B55);
  static const Color inkMuted = Color(0xFF6B7F79);
  static const Color inkOnDark = Color(0xFFF2F3EE);
  static const Color inkOnDarkMuted = Color(0xFFBBD0C9);

  // Tintes funcionales suaves (fondos de estado sin gradientes arbitrarios)
  static const Color greenTint = Color(0xFFE3ECE9);
  static const Color orangeTint = Color(0xFFF9E9E2);
  static const Color redTint = Color(0xFFF8E5E7);
}
