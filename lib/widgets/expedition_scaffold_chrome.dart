import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import 'mountain_header_art.dart';

/// Barra superior personalizada de Cumbre SOS con rol activo y botón Salir.
class ExpeditionTopBar extends StatelessWidget {
  const ExpeditionTopBar({
    super.key,
    required this.roleLabel,
    required this.onExit,
    this.isExiting = false,
    this.statusText,
    this.statusAccentColor,
  });

  final String roleLabel;
  final VoidCallback onExit;
  final bool isExiting;
  final String? statusText;
  final Color? statusAccentColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.forestGreen,
      child: SafeArea(
        bottom: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.surfaceDarkPanel, width: 1),
            ),
          ),
          child: Row(
            children: [
              const CumbreBrandMark(size: 32, onDark: true),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Flexible(
                          child: Text(
                            'CUMBRE SOS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.inkOnDark,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryGreen,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            roleLabel.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.inkOnDark,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (statusText != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: statusAccentColor ?? AppColors.inkOnDarkMuted,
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
                                color: AppColors.inkOnDarkMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: isExiting ? null : onExit,
                icon: isExiting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.inkOnDark,
                        ),
                      )
                    : const Icon(Icons.logout_rounded, size: 16),
                label: const Text('Salir'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.inkOnDark,
                  side: BorderSide(
                    color: AppColors.inkOnDark.withValues(alpha: 0.36),
                  ),
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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

/// Navegación inferior personalizada con indicador superior de expedición.
class ExpeditionBottomNav extends StatelessWidget {
  const ExpeditionBottomNav({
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
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfacePanel,
        border: Border(
          top: BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == currentIndex;
              final activeColor = AppColors.forestGreen;
              final inactiveColor = AppColors.inkMuted;

              return Expanded(
                child: InkWell(
                  onTap: () => onSelected(index),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 0,
                        left: 16,
                        right: 16,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 3,
                          color: isSelected ? activeColor : Colors.transparent,
                        ),
                      ),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    isSelected ? item.activeIcon : item.icon,
                                    size: 22,
                                    color: isSelected
                                        ? activeColor
                                        : inactiveColor,
                                  ),
                                  if (item.badgeCount > 0)
                                    Positioned(
                                      top: -5,
                                      right: -10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                          vertical: 1,
                                        ),
                                        constraints: const BoxConstraints(
                                          minWidth: 16,
                                          minHeight: 16,
                                        ),
                                        decoration: BoxDecoration(
                                          color: item.badgeIsAlert
                                              ? AppColors.alertRed
                                              : AppColors.expeditionOrange,
                                          borderRadius: BorderRadius.circular(
                                            AppTheme.radiusSm,
                                          ),
                                        ),
                                        child: Text(
                                          item.badgeCount > 99
                                              ? '99+'
                                              : '${item.badgeCount}',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: AppColors.inkOnDark,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  letterSpacing: 0.3,
                                  color: isSelected
                                      ? activeColor
                                      : inactiveColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
