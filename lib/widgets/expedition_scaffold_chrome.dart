import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import 'mountain_header_art.dart';

/// Cabecera limpia y ligera de Cumbre SOS con rol activo y botón Salir.
///
/// Admite modo estándar sobre lienzo marfil o modo flotante (`floatingOverlay`)
/// sobre el mapa inmersivo del rescatista.
class ExpeditionTopBar extends StatelessWidget {
  const ExpeditionTopBar({
    super.key,
    required this.roleLabel,
    required this.onExit,
    this.isExiting = false,
    this.statusText,
    this.statusAccentColor,
    this.floatingOverlay = false,
  });

  final String roleLabel;
  final VoidCallback onExit;
  final bool isExiting;
  final String? statusText;
  final Color? statusAccentColor;
  final bool floatingOverlay;

  @override
  Widget build(BuildContext context) {
    if (floatingOverlay) {
      return SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 7, 14, 7),
                  decoration: BoxDecoration(
                    color: AppColors.ivory.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    border: Border.all(
                      color: AppColors.surfacePure.withValues(alpha: 0.8),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.graphite.withValues(alpha: 0.14),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CumbreBrandMark(size: 30, darkSurface: true),
                      const SizedBox(width: 9),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    'Cumbre SOS · $roleLabel',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.2,
                                      color: AppColors.graphite,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (statusText != null)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color:
                                          statusAccentColor ??
                                          AppColors.pineGreen,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      statusText!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.inkSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _FloatingExitButton(
                onExit: onExit,
                isExiting: isExiting,
                elevated: true,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      color: AppColors.ivory,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          child: Row(
            children: [
              const CumbreBrandMark(size: 34, darkSurface: true),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            roleLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                          ),
                        ),
                      ],
                    ),
                    if (statusText != null) ...[
                      const SizedBox(height: 1),
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: statusAccentColor ?? AppColors.pineGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              statusText!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              _FloatingExitButton(
                onExit: onExit,
                isExiting: isExiting,
                elevated: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingExitButton extends StatelessWidget {
  const _FloatingExitButton({
    required this.onExit,
    required this.isExiting,
    required this.elevated,
  });

  final VoidCallback onExit;
  final bool isExiting;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: elevated ? AppColors.ivory.withValues(alpha: 0.94) : AppColors.surfaceSoft,
      elevation: 0,
      shape: StadiumBorder(
        side: BorderSide(
          color: elevated
              ? AppColors.surfacePure.withValues(alpha: 0.9)
              : AppColors.dividerSubtle,
        ),
      ),
      child: InkWell(
        onTap: isExiting ? null : onExit,
        customBorder: const StadiumBorder(),
        child: Container(
          decoration: elevated
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.graphite.withValues(alpha: 0.14),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                )
              : null,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isExiting)
                const SizedBox(
                  width: 14,
                  height: 14,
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
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.graphite,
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

/// Barra inferior flotante estilo píldora, ligeramente separada de los bordes.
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
        padding: const EdgeInsets.fromLTRB(22, 6, 22, 12),
        child: Container(
          height: 60,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppColors.graphite,
            borderRadius: BorderRadius.circular(AppTheme.radiusPill),
            boxShadow: [
              BoxShadow(
                color: AppColors.graphite.withValues(alpha: 0.24),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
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
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.pineGreen
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Icon(
                              isSelected ? item.activeIcon : item.icon,
                              size: 20,
                              color: isSelected
                                  ? AppColors.ivory
                                  : AppColors.sageGreen,
                            ),
                            if (item.badgeCount > 0)
                              Positioned(
                                top: -5,
                                right: -8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4.5,
                                    vertical: 1,
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 15,
                                    minHeight: 15,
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
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      color: AppColors.ivory,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 13.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSelected
                                  ? AppColors.ivory
                                  : AppColors.inkOnDarkMuted,
                            ),
                          ),
                        ),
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
