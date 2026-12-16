import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/session.dart';
import 'expedition_panel.dart';

/// Componente unificado de lectura de acelerómetro para fuente Real o Simulada.
///
/// Muestra la magnitud actual en m/s², el indicador permanente de fuente
/// ("Real" o "Simulada") y una gráfica técnica sencilla de lecturas recientes.
class AccelerometerTelemetryPanel extends StatelessWidget {
  const AccelerometerTelemetryPanel({
    super.key,
    required this.source,
    required this.reading,
    required this.history,
    this.isLoading = false,
    this.errorMessage,
  });

  final SensorSource source;
  final double? reading;
  final List<double> history;
  final bool isLoading;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final isSimulated = source == SensorSource.simulated;
    final sourceLabel = isSimulated ? 'Simulada' : 'Real';
    final sourceColor =
        isSimulated ? AppColors.expeditionOrange : AppColors.forestGreen;
    final sourceBg =
        isSimulated ? AppColors.orangeTint : AppColors.greenTint;

    return ExpeditionPanel(
      title: 'Acelerómetro',
      icon: Icons.sensors_rounded,
      accentStripeColor: sourceColor,
      trailing: StatusPill(
        label: sourceLabel,
        backgroundColor: sourceBg,
        foregroundColor: sourceColor,
        borderColor: sourceColor.withValues(alpha: 0.45),
        icon: isSimulated ? Icons.tune_rounded : Icons.memory_rounded,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MAGNITUD ACTUAL',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          reading != null ? reading!.toStringAsFixed(2) : '--',
                          style: AppTheme.telemetryNumber(
                            fontSize: 34,
                            color: reading != null
                                ? AppColors.inkPrimary
                                : AppColors.inkMuted,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'm/s²',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.inkSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'FUENTE ACTIVA',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sourceLabel,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: sourceColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (history.isNotEmpty)
                    Text(
                      'Máx: ${history.reduce(math.max).toStringAsFixed(1)} m/s²',
                      style: AppTheme.telemetryMono(
                        fontSize: 11,
                        color: AppColors.inkSecondary,
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (errorMessage != null) ...[
            StateNoticeBanner(
              message: errorMessage!,
              severity: NoticeSeverity.error,
            ),
            const SizedBox(height: 10),
          ],
          Container(
            height: 118,
            decoration: BoxDecoration(
              color: AppColors.snowBackground,
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            padding: const EdgeInsets.fromLTRB(8, 10, 10, 8),
            child: history.isEmpty
                ? Center(
                    child: isLoading
                        ? const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.forestGreen,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Iniciando lectura del sensor...',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.inkSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            'Sin lecturas registradas todavía',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.inkMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  )
                : CustomPaint(
                    painter: _AccelerometerChartPainter(
                      samples: history,
                      lineColor: sourceColor,
                    ),
                    child: const SizedBox.expand(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AccelerometerChartPainter extends CustomPainter {
  const _AccelerometerChartPainter({
    required this.samples,
    required this.lineColor,
  });

  final List<double> samples;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty || size.width <= 0 || size.height <= 0) return;

    const leftAxisWidth = 28.0;
    const topPad = 4.0;
    const bottomPad = 4.0;
    final chartRect = Rect.fromLTWH(
      leftAxisWidth,
      topPad,
      math.max(1, size.width - leftAxisWidth),
      math.max(1, size.height - topPad - bottomPad),
    );

    final peak = samples.reduce(math.max);
    final maxY = math.max(30.0, ((peak / 10).ceil() * 10).toDouble());

    final gridPaint = Paint()
      ..color = AppColors.borderSubtle.withValues(alpha: 0.85)
      ..strokeWidth = 0.8;

    final labelStyle = const TextStyle(
      color: AppColors.inkMuted,
      fontSize: 10,
      fontWeight: FontWeight.w600,
      fontFeatures: [FontFeature.tabularFigures()],
    );

    // Guías horizontales: 0, mitad, máximo
    final ticks = [0.0, maxY / 2, maxY];
    for (final tick in ticks) {
      final y = chartRect.bottom - (tick / maxY) * chartRect.height;
      canvas.drawLine(
        Offset(chartRect.left, y),
        Offset(chartRect.right, y),
        gridPaint,
      );

      final tp = TextPainter(
        text: TextSpan(text: tick.toStringAsFixed(0), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: leftAxisWidth - 4);
      tp.paint(canvas, Offset(0, (y - tp.height / 2).clamp(0, size.height - tp.height)));
    }

    // Referencia de gravedad (~9.8 m/s²)
    final gravityY = chartRect.bottom - (9.8 / maxY) * chartRect.height;
    final gravityPaint = Paint()
      ..color = AppColors.secondaryGreen.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    const dashW = 4.0;
    const gapW = 4.0;
    var xCursor = chartRect.left;
    while (xCursor < chartRect.right) {
      canvas.drawLine(
        Offset(xCursor, gravityY),
        Offset(math.min(xCursor + dashW, chartRect.right), gravityY),
        gravityPaint,
      );
      xCursor += dashW + gapW;
    }

    // Curva de muestras
    final path = Path();
    final count = samples.length;
    for (var i = 0; i < count; i++) {
      final value = samples[i].clamp(0.0, maxY);
      final dx = count == 1
          ? chartRect.right
          : chartRect.left + (i / (count - 1)) * chartRect.width;
      final dy = chartRect.bottom - (value / maxY) * chartRect.height;
      if (i == 0) {
        path.moveTo(dx, dy);
      } else {
        path.lineTo(dx, dy);
      }
    }

    // Relleno suave debajo de la línea
    if (count > 1) {
      final fillPath = Path.from(path)
        ..lineTo(chartRect.right, chartRect.bottom)
        ..lineTo(chartRect.left, chartRect.bottom)
        ..close();
      canvas.drawPath(
        fillPath,
        Paint()
          ..color = lineColor.withValues(alpha: 0.12)
          ..style = PaintingStyle.fill,
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // Punto final resaltado
    final lastVal = samples.last.clamp(0.0, maxY);
    final lastPoint = Offset(
      chartRect.right,
      chartRect.bottom - (lastVal / maxY) * chartRect.height,
    );
    canvas.drawCircle(lastPoint, 3.6, Paint()..color = lineColor);
  }

  @override
  bool shouldRepaint(covariant _AccelerometerChartPainter oldDelegate) {
    return oldDelegate.samples != samples || oldDelegate.lineColor != lineColor;
  }
}
