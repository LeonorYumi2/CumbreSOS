import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/session.dart';

/// Banner persistente de posible caída con indicador circular de cuenta regresiva.
///
/// Se conecta directamente a `alertState` y `secondsLeft` del ViewModel y
/// permanece visible incluso si el usuario cambia a Chat durante la cuenta.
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
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.pineGreen,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.sageGreen,
                size: 18,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Confirmaste que estás bien. Alerta cancelada.',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: AppColors.ivory,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (alertState == AlertState.confirmed) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.emergencyRed,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: [
              BoxShadow(
                color: AppColors.emergencyRed.withValues(alpha: 0.28),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Row(
            children: [
              Icon(Icons.sos_rounded, color: AppColors.ivory, size: 26),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Alerta de caída enviada',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        color: AppColors.ivory,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'El equipo de rescate fue notificado con tu última ubicación disponible.',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        color: AppColors.ivory,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // AlertState.countdown — protagonismo visual a la cuenta regresiva circular
    final clampedSeconds = secondsLeft.clamp(0, totalSeconds);
    final progress = totalSeconds > 0 ? clampedSeconds / totalSeconds : 0.0;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 80;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 4, 16, keyboardOpen ? 4 : 8),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.emergencyRed,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          boxShadow: [
            BoxShadow(
              color: AppColors.emergencyRed.withValues(alpha: 0.30),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: EdgeInsets.fromLTRB(
          16,
          keyboardOpen ? 10 : 16,
          16,
          keyboardOpen ? 10 : 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _CircularCountdownRing(
                  secondsLeft: clampedSeconds,
                  progress: progress,
                  size: keyboardOpen ? 56 : 74,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Posible caída detectada',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          color: AppColors.ivory,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          height: 1.2,
                        ),
                      ),
                      if (!keyboardOpen) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Se notificará al rescatista cuando la cuenta llegue a cero.',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            color: AppColors.ivory.withValues(alpha: 0.9),
                            fontSize: 12.5,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: keyboardOpen ? 10 : 14),
            SizedBox(
              height: keyboardOpen ? 46 : 54,
              child: FilledButton.icon(
                onPressed: isBusy ? null : onConfirmSafe,
                icon: isBusy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppColors.emergencyRed,
                        ),
                      )
                    : const Icon(Icons.check_circle_rounded, size: 22),
                label: const Text(
                  'Estoy bien',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ivory,
                  foregroundColor: AppColors.emergencyRed,
                  disabledBackgroundColor:
                      AppColors.ivory.withValues(alpha: 0.72),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircularCountdownRing extends StatelessWidget {
  const _CircularCountdownRing({
    required this.secondsLeft,
    required this.progress,
    required this.size,
  });

  final int secondsLeft;
  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _CountdownRingPainter(progress: progress),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$secondsLeft',
                style: AppTheme.telemetryNumber(
                  fontSize: size >= 70 ? 25 : 20,
                  color: AppColors.ivory,
                ),
              ),
              Text(
                'seg',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ivory.withValues(alpha: 0.85),
                  height: 1.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountdownRingPainter extends CustomPainter {
  const _CountdownRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.095;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - stroke) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = AppColors.ivory
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CountdownRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
