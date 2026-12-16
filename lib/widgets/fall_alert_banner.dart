import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/session.dart';

/// Alerta persistente de posible caída del andinista.
///
/// Permanece visible sobre la navegación activa incluso si el usuario cambia
/// a la sección de chat durante la cuenta regresiva de 20 segundos.
class FallAlertBanner extends StatelessWidget {
  const FallAlertBanner({
    super.key,
    required this.alertState,
    required this.secondsLeft,
    required this.onConfirmSafe,
    this.totalSeconds = 20,
    this.isBusy = false,
  });

  final AlertState alertState;
  final int secondsLeft;
  final int totalSeconds;
  final VoidCallback onConfirmSafe;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    if (alertState == AlertState.idle) {
      return const SizedBox.shrink();
    }

    if (alertState == AlertState.cancelled) {
      return Container(
        width: double.infinity,
        color: AppColors.secondaryGreen,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: const Row(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              color: AppColors.inkOnDark,
              size: 18,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Confirmaste que estás bien. Alerta cancelada.',
                style: TextStyle(
                  color: AppColors.inkOnDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (alertState == AlertState.confirmed) {
      return Container(
        width: double.infinity,
        color: AppColors.alertRed,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: const Row(
          children: [
            Icon(
              Icons.sos_rounded,
              color: AppColors.inkOnDark,
              size: 24,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'ALERTA DE CAÍDA CONFIRMADA',
                    style: TextStyle(
                      color: AppColors.inkOnDark,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Se notificó al equipo de rescate con tu última posición disponible.',
                    style: TextStyle(
                      color: AppColors.inkOnDark,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // AlertState.countdown
    final clampedSeconds = secondsLeft.clamp(0, totalSeconds);
    final progress = totalSeconds > 0 ? clampedSeconds / totalSeconds : 0.0;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 80;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.alertRed,
        border: Border(
          bottom: BorderSide(color: Color(0xFF7B1A24), width: 2),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        14,
        keyboardOpen ? 8 : 12,
        14,
        keyboardOpen ? 8 : 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(keyboardOpen ? 5 : 7),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Icon(
                  Icons.warning_rounded,
                  color: AppColors.inkOnDark,
                  size: keyboardOpen ? 18 : 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'POSIBLE CAÍDA DETECTADA',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.inkOnDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                    if (!keyboardOpen) ...[
                      const SizedBox(height: 2),
                      const Text(
                        'Se enviará alerta automática al rescatista al finalizar la cuenta.',
                        style: TextStyle(
                          color: AppColors.inkOnDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Text(
                  '${clampedSeconds}s',
                  style: AppTheme.telemetryNumber(
                    fontSize: keyboardOpen ? 18 : 22,
                    color: AppColors.inkOnDark,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: keyboardOpen ? 6 : 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: Colors.black.withValues(alpha: 0.26),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.inkOnDark,
              ),
            ),
          ),
          SizedBox(height: keyboardOpen ? 8 : 10),
          SizedBox(
            height: keyboardOpen ? 46 : 52,
            child: FilledButton.icon(
              onPressed: isBusy ? null : onConfirmSafe,
              icon: isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.alertRed,
                      ),
                    )
                  : const Icon(Icons.check_circle_rounded, size: 22),
              label: const Text(
                'Estoy bien',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.snowBackground,
                foregroundColor: AppColors.alertRed,
                disabledBackgroundColor:
                    AppColors.snowBackground.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
