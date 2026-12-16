import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// Sección independiente y limpia de controles del simulador.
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Simulador',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isLockedByCountdown
                        ? 'Fuente bloqueada durante la cuenta regresiva.'
                        : isSimulated
                        ? 'Acelerómetro conectado a lectura manual.'
                        : 'Activa para ajustar lecturas y simular caída.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Switch(
              value: isSimulated,
              onChanged: isLockedByCountdown ? null : onToggleSimulated,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Aceleración simulada',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.inkSecondary,
              ),
            ),
            Text(
              '${sliderValue.toStringAsFixed(1)} m/s²',
              style: AppTheme.telemetryMono(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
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
            Text('0', style: Theme.of(context).textTheme.bodySmall),
            Text('9.8 m/s²', style: Theme.of(context).textTheme.bodySmall),
            Text('40', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: isLockedByCountdown ? null : onSimulateFall,
            icon: const Icon(Icons.bolt_rounded, size: 20),
            label: const Text('Simular caída'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.coral,
              foregroundColor: AppColors.ivory,
            ),
          ),
        ),
      ],
    );
  }
}
