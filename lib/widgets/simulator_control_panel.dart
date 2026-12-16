import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import 'expedition_panel.dart';

/// Sección independiente y accesible de controles del simulador.
///
/// Conserva interruptor visible, deslizador (0 a 40 m/s²) y botón "Simular caída",
/// con estética cálida y limpia alineada a la paleta marfil/salvia/coral.
class SimulatorControlPanel extends StatelessWidget {
  const SimulatorControlPanel({
    super.key,
    required this.isSimulated,
    required this.sliderValue,
    required this.isLockedByCountdown,
    required this.onToggleSimulated,
    required this.onSliderChanged,
    required this.onSimulateFall,
  });

  final bool isSimulated;
  final double sliderValue;
  final bool isLockedByCountdown;
  final ValueChanged<bool> onToggleSimulated;
  final ValueChanged<double> onSliderChanged;
  final VoidCallback onSimulateFall;

  @override
  Widget build(BuildContext context) {
    final controlsEnabled = isSimulated && !isLockedByCountdown;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isSimulated ? AppColors.surfacePure : AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: isSimulated
              ? AppColors.coral.withValues(alpha: 0.35)
              : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Simulador',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(width: 8),
                        StatusPill(
                          label: isSimulated ? 'Simulada' : 'Inactivo',
                          backgroundColor: isSimulated
                              ? AppColors.coralTint
                              : AppColors.ivory,
                          foregroundColor: isSimulated
                              ? AppColors.coral
                              : AppColors.inkMuted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isLockedByCountdown
                          ? 'Fuente bloqueada durante la cuenta regresiva.'
                          : isSimulated
                          ? 'Enviando aceleración manual a la lectura superior.'
                          : 'Activa para probar lecturas y simular una caída.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: isSimulated,
                onChanged: isLockedByCountdown ? null : onToggleSimulated,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aceleración simulada',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${sliderValue.toStringAsFixed(1)} m/s²',
                style: AppTheme.telemetryMono(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: controlsEnabled ? AppColors.coral : AppColors.inkMuted,
                ),
              ),
            ],
          ),
          Slider(
            value: sliderValue.clamp(0.0, 40.0),
            min: 0,
            max: 40,
            divisions: 80,
            label: '${sliderValue.toStringAsFixed(1)} m/s²',
            onChanged: controlsEnabled ? onSliderChanged : null,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0', style: Theme.of(context).textTheme.labelSmall),
              Text('9.8 m/s²', style: Theme.of(context).textTheme.labelSmall),
              Text('40', style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: isLockedByCountdown ? null : onSimulateFall,
            icon: const Icon(Icons.bolt_rounded, size: 19),
            label: const Text('Simular caída'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.coral,
              foregroundColor: AppColors.ivory,
            ),
          ),
        ],
      ),
    );
  }
}
