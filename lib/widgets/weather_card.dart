import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/session.dart';

/// Bloque compacto de clima horizontal con cifras destacadas para Rescatista.
///
/// Muestra temperatura (°C) y viento (km/h). Si la API falla, muestra
/// exactamente "No se pudo obtener el clima" junto al botón "Reintentar".
class WeatherCard extends StatelessWidget {
  const WeatherCard({
    super.key,
    required this.weather,
    required this.hasError,
    required this.isLoading,
    required this.onRetry,
    this.hasLocation = false,
  });

  final Weather? weather;
  final bool hasError;
  final bool isLoading;
  final bool hasLocation;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(
              Icons.air_rounded,
              size: 19,
              color: AppColors.pineGreen,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Clima en zona',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              onPressed: isLoading ? null : onRetry,
              tooltip: 'Actualizar clima',
              icon: isLoading
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.pineGreen,
                      ),
                    )
                  : const Icon(
                      Icons.refresh_rounded,
                      size: 20,
                      color: AppColors.pineGreen,
                    ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildBody(context),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    if (hasError) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.redTint,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: AppColors.emergencyRed,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'No se pudo obtener el clima',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.emergencyRed,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: isLoading ? null : onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.surfacePure,
                foregroundColor: AppColors.emergencyRed,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                textStyle: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (isLoading && weather == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            const SizedBox(
              width: 17,
              height: 17,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: AppColors.pineGreen,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Consultando temperatura y viento...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.inkSecondary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (weather == null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              hasLocation
                  ? 'Clima pendiente de consulta.'
                  : 'Disponible al recibir ubicación del andinista.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.inkSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: isLoading ? null : onRetry,
            child: const Text('Reintentar'),
          ),
        ],
      );
    }

    final current = weather!;
    return IntrinsicHeight(
      child: Row(
        children: [
          Expanded(
            child: _CompactWeatherStat(
              icon: Icons.thermostat_rounded,
              label: 'Temperatura',
              value: '${current.temperature.toStringAsFixed(1)} °C',
            ),
          ),
          Container(
            width: 1,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            color: AppColors.dividerSubtle,
          ),
          Expanded(
            child: _CompactWeatherStat(
              icon: Icons.air_rounded,
              label: 'Viento',
              value: '${current.windSpeed.toStringAsFixed(1)} km/h',
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactWeatherStat extends StatelessWidget {
  const _CompactWeatherStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: AppColors.pineTint,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: AppColors.pineGreen),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 1),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: AppTheme.telemetryNumber(
                    fontSize: 22,
                    color: AppColors.graphite,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
