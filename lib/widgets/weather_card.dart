import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/session.dart';

/// Bloque compacto de clima integrado en el panel inferior del rescatista.
///
/// Muestra temperatura (°C) y viento (km/h). Si la API falla, muestra
/// exactamente "No se pudo obtener el clima" y el botón "Reintentar".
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
    if (hasError) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.redTint,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: AppColors.emergencyRed,
              size: 18,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'No se pudo obtener el clima',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.emergencyRed,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: isLoading ? null : onRetry,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.emergencyRed,
                backgroundColor: AppColors.surfacePure,
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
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
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            const SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.pineGreen,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Consultando clima en la zona...',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      );
    }

    if (weather == null) {
      return Row(
        children: [
          const Icon(
            Icons.wb_cloudy_outlined,
            size: 18,
            color: AppColors.inkMuted,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              hasLocation
                  ? 'Clima pendiente de consulta'
                  : 'Clima disponible al recibir ubicación',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
          ),
          TextButton(
            onPressed: isLoading ? null : onRetry,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Reintentar'),
          ),
        ],
      );
    }

    final current = weather!;
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: AppColors.pineTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.thermostat_rounded,
                  size: 18,
                  color: AppColors.pineGreen,
                ),
              ),
              const SizedBox(width: 9),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Temperatura',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: AppColors.inkMuted,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${current.temperature.toStringAsFixed(1)} °C',
                        style: AppTheme.telemetryMono(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 1,
          height: 28,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          color: AppColors.dividerSubtle,
        ),
        Expanded(
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: AppColors.sageTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.air_rounded,
                  size: 18,
                  color: AppColors.pineGreen,
                ),
              ),
              const SizedBox(width: 9),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Viento',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: AppColors.inkMuted,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${current.windSpeed.toStringAsFixed(1)} km/h',
                        style: AppTheme.telemetryMono(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: isLoading ? null : onRetry,
          tooltip: 'Actualizar clima',
          icon: isLoading
              ? const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.pineGreen,
                  ),
                )
              : const Icon(
                  Icons.refresh_rounded,
                  size: 18,
                  color: AppColors.inkSecondary,
                ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
