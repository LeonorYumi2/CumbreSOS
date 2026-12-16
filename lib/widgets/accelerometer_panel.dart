import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/session.dart';
import 'expedition_panel.dart';

/// Instrumento técnico de acelerómetro sobre superficie clara de cartografía alpina.
///
/// Combina lectura numérica grande en grafito, gráfica en verde salvia / bosque
/// con acentos terracota y el indicador permanente de fuente Real o Simulada.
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
    final traceColor = isSimulated ? AppColors.coral : AppColors.pineGreen;
    final fillColor = isSimulated
        ? AppColors.coral.withValues(alpha: 0.16)
        : AppColors.sageGreen.withValues(alpha: 0.72);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfacePure,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: isSimulated
              ? AppColors.coral.withValues(alpha: 0.55)
              : AppColors.borderSoft,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cabecera instrumental limpia con indicador permanente Real / Simulada
          Row(
            children: [
              const Icon(
                Icons.sensors_rounded,
                size: 18,
                color: AppColors.pineGreen,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Acelerómetro',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label: sourceLabel,
                backgroundColor:
                    isSimulated ? AppColors.coralTint : AppColors.sageGreen,
                foregroundColor:
                    isSimulated ? AppColors.coral : AppColors.graphite,
                dotColor: isSimulated ? AppColors.coral : AppColors.pineGreen,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Lectura numérica grande + pico reciente con acento terracota
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        reading != null ? reading!.toStringAsFixed(2) : '--',
                        style: AppTheme.telemetryNumber(
                          fontSize: 46,
                          color: reading != null
                              ? AppColors.graphite
                              : AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'm/s²',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: AppColors.inkSecondary),
                      ),
                    ],
                  ),
                ),
              ),
              if (history.isNotEmpty) ...[
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Pico',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${history.reduce(math.max).toStringAsFixed(1)} m/s²',
                      style: AppTheme.telemetryMono(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.coral,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),

          if (errorMessage != null) ...[
            const SizedBox(height: 10),
            StateNoticeBanner(
              message: errorMessage!,
              severity: NoticeSeverity.error,
            ),
          ],

          const SizedBox(height: 12),

          // Gráfica técnica sobre superficie marfil clara con trazado salvia y detalles terracota
          Container(
            height: 124,
            decoration: BoxDecoration(
              color: AppColors.ivory,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: AppColors.dividerSubtle),
            ),
            padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
            child: history.isEmpty
                ? Center(
                    child: isLoading
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 17,
                                height: 17,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: traceColor,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Esperando lecturas del sensor...',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: AppColors.inkSecondary),
                              ),
                            ],
                          )
                        : Text(
                            'Sin lecturas registradas todavía',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: AppColors.inkMuted),
                          ),
                  )
                : CustomPaint(
                    painter: _AlpineInstrumentChartPainter(
                      samples: history,
                      lineColor: traceColor,
                      fillColor: fillColor,
                    ),
                    child: const SizedBox.expand(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AlpineInstrumentChartPainter extends CustomPainter {
  const _AlpineInstrumentChartPainter({
    required this.samples,
    required this.lineColor,
    required this.fillColor,
  });

  final List<double> samples;
  final Color lineColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty || size.width <= 0 || size.height <= 0) return;

    const leftAxisWidth = 28.0;
    const topPad = 4.0;
    const bottomPad = 4.0;
    final chartRect = Rect.fromLTWH(
      leftAxisWidth,
      topPad,
      math.max(1, size.width - leftAxisWidth - 4),
      math.max(1, size.height - topPad - bottomPad),
    );

    final peak = samples.reduce(math.max);
    final maxY = math.max(30.0, ((peak / 10).ceil() * 10).toDouble());

    final gridPaint = Paint()
      ..color = AppColors.dividerSubtle
      ..strokeWidth = 1.0;

    const labelStyle = TextStyle(
      fontFamily: AppTheme.fontFamily,
      color: AppColors.inkSecondary,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      fontFeatures: [FontFeature.tabularFigures()],
    );

    for (final tick in [0.0, maxY / 2, maxY]) {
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
      tp.paint(
        canvas,
        Offset(0, (y - tp.height / 2).clamp(0, size.height - tp.height)),
      );
    }

    // Referencia técnica de gravedad (~9.8 m/s²) con acento terracota sutil
    final gravityY = chartRect.bottom - (9.8 / maxY) * chartRect.height;
    final gravityPaint = Paint()
      ..color = AppColors.coral.withValues(alpha: 0.45)
      ..strokeWidth = 1.1;
    var xCursor = chartRect.left;
    while (xCursor < chartRect.right) {
      canvas.drawLine(
        Offset(xCursor, gravityY),
        Offset(math.min(xCursor + 4, chartRect.right), gravityY),
        gravityPaint,
      );
      xCursor += 9;
    }

    final count = samples.length;
    final points = <Offset>[
      for (var i = 0; i < count; i++)
        Offset(
          count == 1
              ? chartRect.right
              : chartRect.left + (i / (count - 1)) * chartRect.width,
          chartRect.bottom -
              (samples[i].clamp(0.0, maxY) / maxY) * chartRect.height,
        ),
    ];

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final mid = Offset((prev.dx + curr.dx) / 2, (prev.dy + curr.dy) / 2);
      linePath.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
    }
    if (points.length > 1) {
      linePath.lineTo(points.last.dx, points.last.dy);
    }

    if (points.length > 1) {
      final fillPath = Path.from(linePath)
        ..lineTo(chartRect.right, chartRect.bottom)
        ..lineTo(chartRect.left, chartRect.bottom)
        ..close();

      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              fillColor,
              fillColor.withValues(alpha: 0.04),
            ],
          ).createShader(chartRect),
      );
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Punto final técnico en terracota para lectura instantánea
    final last = points.last;
    canvas.drawCircle(
      last,
      7.0,
      Paint()..color = AppColors.coral.withValues(alpha: 0.22),
    );
    canvas.drawCircle(last, 4.0, Paint()..color = AppColors.coral);
  }

  @override
  bool shouldRepaint(covariant _AlpineInstrumentChartPainter oldDelegate) {
    return oldDelegate.samples != samples ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillColor != fillColor;
  }
}
