import 'package:flutter/material.dart';

/// Paleta de cartografía alpina contemporánea de Cumbre SOS.
abstract final class AppColors {
  // Paleta definitiva
  static const Color ivory = Color(0xFFF6F4EF);
  static const Color graphite = Color(0xFF26332F);
  static const Color sageGreen = Color(0xFFDCE5DB);
  static const Color pineGreen = Color(0xFF31564A);
  static const Color coral = Color(0xFFCC694F);
  static const Color emergencyRed = Color(0xFFAE2937);

  // Superficies y líneas cartográficas sobrias
  static const Color surfacePure = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFEEECE5);
  static const Color surfacePineDeep = Color(0xFF1F3830);
  static const Color dividerSubtle = Color(0xFFDDE1D8);
  static const Color borderSoft = Color(0xFFCCD4CB);

  // Tintas con alto contraste
  static const Color inkPrimary = graphite;
  static const Color inkSecondary = Color(0xFF53635E);
  static const Color inkMuted = Color(0xFF70807A);
  static const Color inkOnDark = ivory;
  static const Color inkOnDarkMuted = Color(0xFFD5DDD8);

  // Tintes funcionales discretos
  static const Color pineTint = sageGreen;
  static const Color sageTint = Color(0xFFEAF0E9);
  static const Color coralTint = Color(0xFFF7E7E1);
  static const Color redTint = Color(0xFFF8E5E7);
}
