import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/session.dart';
import 'expedition_panel.dart';

/// Bloque protagonista y fluido de lectura de acelerómetro para Real o Simulada.
///
/// Da jerarquía a la magnitud en m/s² y a la gráfica suavizada sin encerrar
/// cada dato en tarjetas rígidas, manteniendo el indicador permanente de fuente.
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
    final accentColor = isSimulated ? AppColors.coral : AppColors.pineGreen;
    final pillBg = isSimulated ? AppColors.coralTint : AppColors.pineTint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cabecera limpia con indicador permanente de fuente
        Row(
          children: [
            Expanded(
              child: Text(
                'Acelerómetro',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.inkSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            StatusPill(
              label: sourceLabel,
              backgroundColor: pillBg,
              foregroundColor: accentColor,
              dotColor: accentColor,
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Lectura numérica protagonista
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
                        fontSize: 52,
                        color: reading != null
                            ? AppColors.graphite
                            : AppColors.inkMuted,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'm/s²',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.inkSecondary,
                        fontWeight: FontWeight.w700,
                      ),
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
                    'Pico reciente',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      color: AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${history.reduce(math.max).toStringAsFixed(1)} m/s²',
                    style: AppTheme.telemetryMono(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),

        if (errorMessage != null) ...[
          const SizedBox(height: 12),
          StateNoticeBanner(
            message: errorMessage!,
            severity: NoticeSeverity.error,
          ),
        ],

        const SizedBox(height: 16),

        // Gráfica protagonista amplia sobre lienzo suave
        Container(
          height: 152,
          decoration: BoxDecoration(
            color: AppColors.surfacePure,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: [
              BoxShadow(
                color: AppColors.graphite.withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(12, 14, 14, 12),
          child: history.isEmpty
              ? Center(
                  child: isLoading
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: accentColor,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Esperando lecturas del sensor...',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        )
                      : Text(
                          'Sin lecturas registradas todavía',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.inkMuted),
                        ),
                )
              : CustomPaint(
                  painter: _AccelerometerChartPainter(
                    samples: history,
                    lineColor: accentColor,
                  ),
                  child: const SizedBox.expand(),
                ),
        ),
      ],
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
    const topPad = 6.0;
    const bottomPad = 6.0;
    final chartRect = Rect.fromLTWH(
      leftAxisWidth,
      topPad,
      math.max(1, size.width - leftAxisWidth - 4),
      math.max(1, size.height - topPad - bottomPad),
    );

    final peak = samples.reduce(math.max);
    final maxY = math.max(30.0, ((peak / 10).ceil() * 10).toDouble());

    final gridPaint = Paint()
      ..color = AppColors.dividerSubtle.withValues(alpha: 0.8)
      ..strokeWidth = 0.9;

    const labelStyle = TextStyle(
      fontFamily: AppTheme.fontFamily,
      color: AppColors.inkMuted,
      fontSize: 10,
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

    // Referencia sutil de gravedad (~9.8 m/s²)
    final gravityY = chartRect.bottom - (9.8 / maxY) * chartRect.height;
    final gravityPaint = Paint()
      ..color = AppColors.sageGreen.withValues(alpha: 0.75)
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

    // Puntos normalizados
    final count = samples.length;
    final points = <Offset>[
      for (var i = 0; i < count; i++)
        Offset(
          count == 1
              ? chartRect.right
              : chartRect.left + (i / (count - 1)) * chartRect.width,
          chartRect.bottom - (samples[i].clamp(0.0, maxY) / maxY) * chartRect.height,
        ),
    ];

    // Curva orgánica suavizada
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

    // Relleno degradado suave bajo la curva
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
              lineColor.withValues(alpha: 0.20),
              lineColor.withValues(alpha: 0.01),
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

    // Punto activo final con halo sutil
    final last = points.last;
    canvas.drawCircle(
      last,
      7.5,
      Paint()..color = lineColor.withValues(alpha: 0.18),
    );
    canvas.drawCircle(last, 4.0, Paint()..color = lineColor);
  }

  @override
  bool shouldRepaint(covariant _AccelerometerChartPainter oldDelegate) {
    return oldDelegate.samples != samples || oldDelegate.lineColor != lineColor;
  }
}
