import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Logotipo oficial de Cumbre SOS renderizado desde el recurso local
/// `assets/icon/cumbre_sos.png` respetando su proporción 1:1.
class CumbreBrandMark extends StatelessWidget {
  const CumbreBrandMark({
    super.key,
    this.size = 52,
    this.darkSurface = true,
  });

  final double size;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.24);

    return SizedBox(
      width: size,
      height: size,
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: darkSurface
                  ? AppColors.borderSoft
                  : AppColors.ivory.withValues(alpha: 0.26),
              width: 1,
            ),
            boxShadow: darkSurface
                ? null
                : [
                    BoxShadow(
                      color: AppColors.graphite.withValues(alpha: 0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/icon/cumbre_sos.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            semanticLabel: 'Cumbre SOS',
          ),
        ),
      ),
    );
  }
}
