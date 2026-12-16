import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import 'expedition_panel.dart';

/// Panel independiente de controles del simulador del andinista.
///
/// Incluye interruptor visible para activar la fuente simulada, deslizador de
/// magnitud en m/s² (0 a 40) y botón destacado "Simular caída".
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

    return ExpeditionPanel(
      title: 'Controles del simulador',
      icon: Icons.science_outlined,
      backgroundColor:
          isSimulated ? AppColors.surfacePanel : AppColors.surfaceMuted,
      borderColor: isSimulated
          ? AppColors.expeditionOrange.withValues(alpha: 0.6)
          : AppColors.borderSubtle,
      trailing: StatusPill(
        label: isSimulated ? 'ACTIVO' : 'INACTIVO',
        backgroundColor:
            isSimulated ? AppColors.orangeTint : AppColors.snowBackground,
        foregroundColor:
            isSimulated ? AppColors.expeditionOrange : AppColors.inkSecondary,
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
                    Text(
                      'Usar acelerómetro simulado',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isLockedByCountdown
                          ? 'Cambio bloqueado durante la cuenta regresiva.'
                          : isSimulated
                          ? 'El panel superior recibe lecturas del simulador.'
                          : 'Activa el interruptor para enviar lecturas simuladas.',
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
          const Divider(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ACELERACIÓN SIMULADA',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              Text(
                '${sliderValue.toStringAsFixed(1)} m/s²',
                style: AppTheme.telemetryMono(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: controlsEnabled
                      ? AppColors.expeditionOrange
                      : AppColors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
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
              Text('0 m/s²', style: Theme.of(context).textTheme.bodySmall),
              Text('9.8 m/s²', style: Theme.of(context).textTheme.bodySmall),
              Text('40 m/s²', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: isLockedByCountdown ? null : onSimulateFall,
            icon: const Icon(Icons.bolt_rounded, size: 19),
            label: const Text('Simular caída'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.expeditionOrange,
              foregroundColor: AppColors.inkOnDark,
            ),
          ),
        ],
      ),
    );
  }
}
