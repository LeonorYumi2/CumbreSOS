import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../viewmodels/session_view_model.dart';

/// Banner persistente de emergencia con indicador circular de cuenta regresiva.
///
/// Utiliza `alertState`, `secondsLeft` y `alertDelivery` del ViewModel para
/// reflejar con veracidad si Supabase confirmó o no el registro de la alerta.
class FallAlertBanner extends StatelessWidget {
  const FallAlertBanner({
    super.key,
    required this.alertState,
    required this.alertDelivery,
    required this.secondsLeft,
    required this.onConfirmSafe,
    this.totalSeconds = 20,
    this.isBusy = false,
  });

  final AlertState alertState;
  final AlertDeliveryState alertDelivery;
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
      final (bg, icon, text) = switch (alertDelivery) {
        AlertDeliveryState.sending => (
          AppColors.pineGreen,
          Icons.sync_rounded,
          'Registrando cancelación...',
        ),
        AlertDeliveryState.error => (
          AppColors.coral,
          Icons.warning_amber_rounded,
          'Alerta cancelada, pero no se pudo registrar en el servidor.',
        ),
        _ => (
          AppColors.pineGreen,
          Icons.check_circle_rounded,
          'Cancelación registrada. Confirmaste que estás bien.',
        ),
      };

      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.ivory, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: AppColors.ivory,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (alertState == AlertState.confirmed) {
      final isRegistered = alertDelivery == AlertDeliveryState.registered;
      final isSending =
          alertDelivery == AlertDeliveryState.sending ||
          alertDelivery == AlertDeliveryState.pending;

      final title = isRegistered
          ? 'Alerta registrada'
          : isSending
          ? 'Registrando alerta...'
          : 'No se pudo registrar la alerta';

      final subtitle = isRegistered
          ? 'Se guardó el evento de caída y el aviso del sistema en el servidor.'
          : isSending
          ? 'Esperando confirmación de escritura en el servidor.'
          : 'La caída ocurrió, pero falló la escritura en Supabase.';

      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isRegistered ? AppColors.emergencyRed : AppColors.graphite,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            border: isRegistered
                ? null
                : Border.all(color: AppColors.emergencyRed, width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isSending)
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.ivory,
                    ),
                  ),
                )
              else
                Icon(
                  isRegistered ? Icons.sos_rounded : Icons.cloud_off_rounded,
                  color: AppColors.ivory,
                  size: 26,
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        color: AppColors.ivory,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        color: AppColors.ivory.withValues(alpha: 0.92),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.38,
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

    // AlertState.countdown — cuenta regresiva circular prioritaria
    final clampedSeconds = secondsLeft.clamp(0, totalSeconds);
    final progress = totalSeconds > 0 ? clampedSeconds / totalSeconds : 0.0;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 80;

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 8, 18, keyboardOpen ? 4 : 6),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.emergencyRed,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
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
                  size: keyboardOpen ? 58 : 76,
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
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          height: 1.2,
                        ),
                      ),
                      if (!keyboardOpen) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Se registrará una alerta automática al llegar a cero.',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            color: AppColors.ivory.withValues(alpha: 0.92),
                            fontSize: 14,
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
              height: keyboardOpen ? 48 : 54,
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
                label: const Text('Estoy bien'),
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
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ivory.withValues(alpha: 0.9),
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
