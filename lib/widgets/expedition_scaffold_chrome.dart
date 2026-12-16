import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import 'mountain_header_art.dart';

/// Cabecera clara de cartografía alpina compartida entre Andinista y Rescatista.
///
/// Usa fondo marfil con líneas topográficas discretas, logotipo oficial,
/// título en grafito de alto contraste y botón Salir limpio.
class ExpeditionTopBar extends StatelessWidget {
  const ExpeditionTopBar({
    super.key,
    required this.title,
    required this.onExit,
    this.statusText,
    this.statusColor,
    this.isExiting = false,
  });

  final String title;
  final VoidCallback onExit;
  final String? statusText;
  final Color? statusColor;
  final bool isExiting;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.ivory,
        border: Border(
          bottom: BorderSide(color: AppColors.dividerSubtle, width: 1),
        ),
      ),
      child: CustomPaint(
        painter: _AlpineHeaderContourPainter(),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const CumbreBrandMark(size: 38, darkSurface: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          height: 1.14,
                          color: AppColors.graphite,
                        ),
                      ),
                      if (statusText != null) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: statusColor ?? AppColors.pineGreen,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                statusText!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.inkSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: AppColors.surfacePure,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    side: const BorderSide(color: AppColors.borderSoft),
                  ),
                  child: InkWell(
                    onTap: isExiting ? null : onExit,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isExiting)
                            const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.pineGreen,
                              ),
                            )
                          else
                            const Icon(
                              Icons.logout_rounded,
                              size: 16,
                              color: AppColors.graphite,
                            ),
                          const SizedBox(width: 6),
                          const Text(
                            'Salir',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.graphite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AlpineHeaderContourPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.pineGreen.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (var i = 0; i < 3; i++) {
      final y = size.height * (0.30 + i * 0.26);
      final path = Path()
        ..moveTo(0, y)
        ..cubicTo(
          size.width * 0.30,
          y - 14,
          size.width * 0.68,
          y + 16,
          size.width,
          y - 5,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ExpeditionNavItem {
  const ExpeditionNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badgeCount = 0,
    this.badgeIsAlert = false,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badgeCount;
  final bool badgeIsAlert;
}

/// Barra inferior clara en marfil con selección suave en verde salvia.
class ExpeditionFloatingPillNav extends StatelessWidget {
  const ExpeditionFloatingPillNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<ExpeditionNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
        child: Container(
          height: 56,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.surfacePure,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            border: Border.all(color: AppColors.borderSoft, width: 1),
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == currentIndex;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelected(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.sageGreen
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isSelected ? item.activeIcon : item.icon,
                          size: 20,
                          color: isSelected
                              ? AppColors.pineGreen
                              : AppColors.inkSecondary,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 15,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSelected
                                  ? AppColors.graphite
                                  : AppColors.inkSecondary,
                            ),
                          ),
                        ),
                        if (item.badgeCount > 0) ...[
                          const SizedBox(width: 7),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6.5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: item.badgeIsAlert
                                  ? AppColors.emergencyRed
                                  : AppColors.coral,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusPill,
                              ),
                            ),
                            child: Text(
                              item.badgeCount > 99
                                  ? '99+'
                                  : '${item.badgeCount}',
                              style: const TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                color: AppColors.ivory,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
