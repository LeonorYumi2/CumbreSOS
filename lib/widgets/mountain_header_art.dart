import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Emblema geométrico de Cumbre SOS: silueta bicumbre (Cotopaxi / Chimborazo)
/// con baliza de rescate en naranja de expedición.
class CumbreBrandMark extends StatelessWidget {
  const CumbreBrandMark({
    super.key,
    this.size = 40,
    this.onDark = true,
  });

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CumbreBrandPainter(onDark: onDark),
      ),
    );
  }
}

class _CumbreBrandPainter extends CustomPainter {
  const _CumbreBrandPainter({required this.onDark});

  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final framePaint = Paint()
      ..color = onDark
          ? AppColors.inkOnDark.withValues(alpha: 0.22)
          : AppColors.forestGreen.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, w * 0.035);

    final bgPaint = Paint()
      ..color = onDark ? AppColors.surfaceDarkPanel : AppColors.forestGreen
      ..style = PaintingStyle.fill;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(w * 0.18),
    );
    canvas.drawRRect(rrect, bgPaint);
    canvas.drawRRect(rrect, framePaint);

    // Silueta trasera (Chimborazo)
    final secondaryPeak = Path()
      ..moveTo(w * 0.14, h * 0.78)
      ..lineTo(w * 0.42, h * 0.34)
      ..lineTo(w * 0.62, h * 0.62)
      ..lineTo(w * 0.72, h * 0.48)
      ..lineTo(w * 0.88, h * 0.78)
      ..close();

    canvas.drawPath(
      secondaryPeak,
      Paint()
        ..color = AppColors.secondaryGreen
        ..style = PaintingStyle.fill,
    );

    // Silueta frontal (Cotopaxi) con cresta de nieve
    final mainPeak = Path()
      ..moveTo(w * 0.12, h * 0.78)
      ..lineTo(w * 0.45, h * 0.30)
      ..lineTo(w * 0.76, h * 0.78)
      ..close();

    canvas.drawPath(
      mainPeak,
      Paint()
        ..color = AppColors.inkOnDark
        ..style = PaintingStyle.fill,
    );

    // Sombra geométrica en ladera derecha de la cumbre
    final shadowSlope = Path()
      ..moveTo(w * 0.45, h * 0.30)
      ..lineTo(w * 0.56, h * 0.78)
      ..lineTo(w * 0.76, h * 0.78)
      ..close();

    canvas.drawPath(
      shadowSlope,
      Paint()
        ..color = AppColors.snowBackground.withValues(alpha: 0.72)
        ..style = PaintingStyle.fill,
    );

    // Baliza SOS sobre la cumbre principal
    final beaconCenter = Offset(w * 0.72, h * 0.28);
    final beaconRadius = w * 0.11;
    canvas.drawCircle(
      beaconCenter,
      beaconRadius,
      Paint()..color = AppColors.expeditionOrange,
    );
    canvas.drawCircle(
      beaconCenter,
      beaconRadius * 1.45,
      Paint()
        ..color = AppColors.expeditionOrange.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, w * 0.03),
    );
  }

  @override
  bool shouldRepaint(covariant _CumbreBrandPainter oldDelegate) {
    return oldDelegate.onDark != onDark;
  }
}

/// Fondo topográfico sobrio inspirado en cartas del Cotopaxi y Chimborazo.
class TopographicMountainCanvas extends StatelessWidget {
  const TopographicMountainCanvas({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TopographicPainter(),
      child: child,
    );
  }
}

class _TopographicPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Fondo sólido verde bosque
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.forestGreen,
    );

    // Curvas de nivel topográficas muy sutiles
    final contourPaint = Paint()
      ..color = AppColors.inkOnDark.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (var i = 0; i < 6; i++) {
      final yOffset = h * (0.14 + i * 0.11);
      final path = Path()..moveTo(0, yOffset);
      path.cubicTo(
        w * 0.26,
        yOffset - 22 + i * 4,
        w * 0.56,
        yOffset + 26 - i * 3,
        w,
        yOffset - 10,
      );
      canvas.drawPath(path, contourPaint);
    }

    // Silueta de cordillera trasera (Chimborazo)
    final backRidge = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.72)
      ..lineTo(w * 0.18, h * 0.58)
      ..lineTo(w * 0.35, h * 0.68)
      ..lineTo(w * 0.62, h * 0.44)
      ..lineTo(w * 0.80, h * 0.61)
      ..lineTo(w, h * 0.52)
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(
      backRidge,
      Paint()..color = AppColors.secondaryGreen.withValues(alpha: 0.88),
    );

    // Silueta delantera (Cotopaxi)
    final frontRidge = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.82)
      ..lineTo(w * 0.24, h * 0.56)
      ..lineTo(w * 0.46, h * 0.78)
      ..lineTo(w * 0.76, h * 0.64)
      ..lineTo(w, h * 0.79)
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(
      frontRidge,
      Paint()..color = AppColors.surfaceDarkPanel.withValues(alpha: 0.72),
    );

    // Arista de glaciar minimalista
    final snowLine = Paint()
      ..color = AppColors.snowBackground.withValues(alpha: 0.26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final ridgeHighlight = Path()
      ..moveTo(w * 0.17, h * 0.64)
      ..lineTo(w * 0.24, h * 0.56)
      ..lineTo(w * 0.31, h * 0.63);
    canvas.drawPath(ridgeHighlight, snowLine);

    final secondHighlight = Path()
      ..moveTo(w * 0.54, h * 0.51)
      ..lineTo(w * 0.62, h * 0.44)
      ..lineTo(w * 0.69, h * 0.51);
    canvas.drawPath(secondHighlight, snowLine);

    // Línea de horizonte inferior
    canvas.drawLine(
      Offset(0, h - 1),
      Offset(w, h - 1),
      Paint()
        ..color = AppColors.expeditionOrange
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
