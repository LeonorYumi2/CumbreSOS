import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Marca minimalista original de Cumbre SOS: doble arista andina y baliza coral.
class CumbreBrandMark extends StatelessWidget {
  const CumbreBrandMark({
    super.key,
    this.size = 38,
    this.darkSurface = true,
  });

  final double size;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CumbreBrandPainter(darkSurface: darkSurface),
      ),
    );
  }
}

class _CumbreBrandPainter extends CustomPainter {
  const _CumbreBrandPainter({required this.darkSurface});

  final bool darkSurface;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgColor = darkSurface ? AppColors.pineGreen : AppColors.ivory;
    final primaryPeakColor =
        darkSurface ? AppColors.ivory : AppColors.pineGreen;
    final secondaryPeakColor = darkSurface
        ? AppColors.sageGreen.withValues(alpha: 0.55)
        : AppColors.sageGreen;

    final containerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(w * 0.28),
    );
    canvas.drawRRect(containerRect, Paint()..color = bgColor);

    // Cumbre secundaria en salvia (Chimborazo)
    final backPeak = Path()
      ..moveTo(w * 0.16, h * 0.74)
      ..lineTo(w * 0.62, h * 0.36)
      ..lineTo(w * 0.86, h * 0.74)
      ..close();
    canvas.drawPath(backPeak, Paint()..color = secondaryPeakColor);

    // Cumbre principal limpia (Cotopaxi)
    final frontPeak = Path()
      ..moveTo(w * 0.14, h * 0.74)
      ..lineTo(w * 0.44, h * 0.28)
      ..lineTo(w * 0.72, h * 0.74)
      ..close();
    canvas.drawPath(frontPeak, Paint()..color = primaryPeakColor);

    // Faceta sutil de luz
    final facet = Path()
      ..moveTo(w * 0.44, h * 0.28)
      ..lineTo(w * 0.54, h * 0.74)
      ..lineTo(w * 0.72, h * 0.74)
      ..close();
    canvas.drawPath(
      facet,
      Paint()
        ..color = (darkSurface ? AppColors.sageGreen : AppColors.pineGreen)
            .withValues(alpha: 0.26),
    );

    // Baliza coral de expedición
    canvas.drawCircle(
      Offset(w * 0.73, h * 0.27),
      w * 0.105,
      Paint()..color = AppColors.coral,
    );
  }

  @override
  bool shouldRepaint(covariant _CumbreBrandPainter oldDelegate) {
    return oldDelegate.darkSurface != darkSurface;
  }
}
